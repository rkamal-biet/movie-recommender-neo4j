"""FastAPI layer for the Movie Recommendation System.

Run:  uvicorn app.main:app --reload
Docs: http://localhost:8000/docs
"""
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Query
from pydantic import BaseModel

from app import recommender
from app.db import close_driver, run_query


@asynccontextmanager
async def lifespan(app: FastAPI):
    yield
    close_driver()


app = FastAPI(
    title="Movie Recommendation System",
    description="Graph-based recommendation engine powered by Neo4j",
    version="1.0.0",
    lifespan=lifespan,
)


# ---------- Models ----------
class MovieRec(BaseModel):
    title: str
    year: int | None = None
    genre: str | None = None
    score: int


class SimilarUser(BaseModel):
    user: str
    shared_movies: int
    similarity: float


class PathResult(BaseModel):
    nodes: list[str]
    relationships: list[str]
    hops: int | None


class LikeRequest(BaseModel):
    user: str
    movie: str
    rating: int = 5


# ---------- Helpers ----------
def _ensure_user(name: str) -> None:
    if not run_query("MATCH (u:User {name: $n}) RETURN u", n=name):
        raise HTTPException(404, f"User '{name}' not found")


# ---------- Endpoints ----------
@app.get("/")
def root():
    return {"service": "Movie Recommendation System", "docs": "/docs"}


@app.get("/health")
def health():
    try:
        run_query("RETURN 1")
        return {"status": "ok", "neo4j": "connected"}
    except Exception as e:
        raise HTTPException(503, f"Neo4j unavailable: {e}")


@app.get("/users")
def users():
    return recommender.list_users()


@app.get("/movies")
def movies():
    return recommender.list_movies()


@app.get("/users/{name}/likes")
def likes(name: str):
    _ensure_user(name)
    return recommender.user_likes(name)


@app.get("/recommendations/{name}", response_model=list[MovieRec])
def recommendations(name: str, limit: int = Query(5, ge=1, le=20)):
    """Recommend movies via collaborative + content-based graph signals."""
    _ensure_user(name)
    return recommender.recommend_movies(name, limit)


@app.get("/users/{name}/similar", response_model=list[SimilarUser])
def similar(name: str, limit: int = Query(5, ge=1, le=20)):
    """Find similar users by Jaccard similarity of liked movies."""
    _ensure_user(name)
    return recommender.similar_users(name, limit)


@app.get("/path", response_model=PathResult)
def path(
    from_: str = Query(..., alias="from", description="User/Actor/Director name or Movie title"),
    to: str = Query(..., description="User/Actor/Director name or Movie title"),
):
    """Shortest relationship path between any two entities in the graph."""
    result = recommender.shortest_path(from_, to)
    if result["hops"] is None:
        raise HTTPException(404, f"No path found between '{from_}' and '{to}'")
    return result


@app.get("/common-interests")
def common(user_a: str, user_b: str):
    """Common movies, actors, directors, and genres between two users."""
    _ensure_user(user_a)
    _ensure_user(user_b)
    return recommender.common_interests(user_a, user_b)


@app.post("/likes", status_code=201)
def add_like(body: LikeRequest):
    """Record that a user likes a movie."""
    _ensure_user(body.user)
    if not run_query("MATCH (m:Movie {title: $t}) RETURN m", t=body.movie):
        raise HTTPException(404, f"Movie '{body.movie}' not found")
    run_query(
        """
        MATCH (u:User {name: $u}), (m:Movie {title: $m})
        MERGE (u)-[l:LIKES]->(m)
        SET l.rating = $r
        """,
        u=body.user, m=body.movie, r=body.rating,
    )
    return {"message": f"{body.user} likes {body.movie} (rating {body.rating})"}
