"""Recommendation engine — all graph logic lives here as Cypher queries."""
from app.db import run_query


# ------------------------------------------------------------------
# 1. Recommend movies (collaborative filtering + content signals)
# ------------------------------------------------------------------
def recommend_movies(user: str, limit: int = 5) -> list[dict]:
    """Movies liked by users with overlapping taste, plus movies sharing
    actors/directors with the user's liked movies. Excludes already-liked."""
    query = """
    // Collaborative: users who like what I like also like...
    MATCH (me:User {name: $user})-[:LIKES]->(m:Movie)<-[:LIKES]-(other:User)-[:LIKES]->(rec:Movie)
    WHERE NOT (me)-[:LIKES]->(rec)
    WITH me, rec, count(DISTINCT other) * 2 AS collab_score

    // Content: shared actor or director with my liked movies
    OPTIONAL MATCH (me)-[:LIKES]->(:Movie)<-[:ACTED_IN]-(a:Actor)-[:ACTED_IN]->(rec)
    WITH me, rec, collab_score, count(DISTINCT a) AS actor_score
    OPTIONAL MATCH (me)-[:LIKES]->(:Movie)-[:DIRECTED_BY]->(d:Director)<-[:DIRECTED_BY]-(rec)
    WITH rec, collab_score, actor_score, count(DISTINCT d) AS director_score
    WITH rec, collab_score + actor_score + director_score AS score

    RETURN rec.title AS title, rec.year AS year, rec.genre AS genre, score
    ORDER BY score DESC, title
    LIMIT $limit
    """
    return run_query(query, user=user, limit=limit)


# ------------------------------------------------------------------
# 2. Find similar users (Jaccard similarity on liked movies)
# ------------------------------------------------------------------
def similar_users(user: str, limit: int = 5) -> list[dict]:
    query = """
    MATCH (me:User {name: $user})-[:LIKES]->(m:Movie)<-[:LIKES]-(other:User)
    WITH me, other, count(m) AS shared
    MATCH (me)-[:LIKES]->(mine:Movie)
    WITH me, other, shared, count(DISTINCT mine) AS my_count
    MATCH (other)-[:LIKES]->(theirs:Movie)
    WITH other, shared, my_count, count(DISTINCT theirs) AS their_count
    WITH other, shared,
         toFloat(shared) / (my_count + their_count - shared) AS jaccard
    RETURN other.name AS user, shared AS shared_movies,
           round(jaccard, 3) AS similarity
    ORDER BY similarity DESC, user
    LIMIT $limit
    """
    return run_query(query, user=user, limit=limit)


# ------------------------------------------------------------------
# 3. Shortest relationship path between any two named nodes
# ------------------------------------------------------------------
def shortest_path(from_name: str, to_name: str) -> dict:
    query = """
    MATCH (a) WHERE a.name = $from_name OR a.title = $from_name
    MATCH (b) WHERE b.name = $to_name OR b.title = $to_name
    MATCH p = shortestPath((a)-[*..10]-(b))
    RETURN [n IN nodes(p) | coalesce(n.name, n.title)] AS nodes,
           [r IN relationships(p) | type(r)] AS relationships,
           length(p) AS hops
    """
    rows = run_query(query, from_name=from_name, to_name=to_name)
    return rows[0] if rows else {"nodes": [], "relationships": [], "hops": None}


# ------------------------------------------------------------------
# 4. Common interests between two users
# ------------------------------------------------------------------
def common_interests(user_a: str, user_b: str) -> dict:
    movies = run_query(
        """
        MATCH (a:User {name: $a})-[:LIKES]->(m:Movie)<-[:LIKES]-(b:User {name: $b})
        RETURN m.title AS title, m.genre AS genre ORDER BY title
        """,
        a=user_a, b=user_b,
    )
    actors = run_query(
        """
        MATCH (a:User {name: $a})-[:LIKES]->(:Movie)<-[:ACTED_IN]-(act:Actor)
              -[:ACTED_IN]->(:Movie)<-[:LIKES]-(b:User {name: $b})
        RETURN DISTINCT act.name AS name ORDER BY name
        """,
        a=user_a, b=user_b,
    )
    directors = run_query(
        """
        MATCH (a:User {name: $a})-[:LIKES]->(:Movie)-[:DIRECTED_BY]->(d:Director)
              <-[:DIRECTED_BY]-(:Movie)<-[:LIKES]-(b:User {name: $b})
        RETURN DISTINCT d.name AS name ORDER BY name
        """,
        a=user_a, b=user_b,
    )
    genres = run_query(
        """
        MATCH (a:User {name: $a})-[:LIKES]->(ma:Movie)
        MATCH (b:User {name: $b})-[:LIKES]->(mb:Movie)
        WHERE ma.genre = mb.genre
        RETURN DISTINCT ma.genre AS genre ORDER BY genre
        """,
        a=user_a, b=user_b,
    )
    return {
        "common_movies": movies,
        "common_actors": [r["name"] for r in actors],
        "common_directors": [r["name"] for r in directors],
        "common_genres": [r["genre"] for r in genres],
    }


# ------------------------------------------------------------------
# Utility lookups
# ------------------------------------------------------------------
def list_users() -> list[dict]:
    return run_query("MATCH (u:User) RETURN u.name AS name, u.age AS age ORDER BY name")


def list_movies() -> list[dict]:
    return run_query(
        """
        MATCH (m:Movie)
        OPTIONAL MATCH (m)-[:DIRECTED_BY]->(d:Director)
        OPTIONAL MATCH (a:Actor)-[:ACTED_IN]->(m)
        RETURN m.title AS title, m.year AS year, m.genre AS genre,
               d.name AS director, collect(DISTINCT a.name) AS actors
        ORDER BY title
        """
    )


def user_likes(user: str) -> list[dict]:
    return run_query(
        """
        MATCH (u:User {name: $user})-[l:LIKES]->(m:Movie)
        RETURN m.title AS title, m.genre AS genre, l.rating AS rating
        ORDER BY title
        """,
        user=user,
    )
