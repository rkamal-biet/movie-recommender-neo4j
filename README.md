# Movie Recommendation System — Neo4j + FastAPI

Graph-based recommendation engine using Neo4j, exposed through a FastAPI REST API.

## Graph model

```
(User)-[:LIKES {rating}]->(Movie)
(Actor)-[:ACTED_IN]->(Movie)
(Movie)-[:DIRECTED_BY]->(Director)
```

Seed data: 24 movies, 16 actors, 8 directors, 8 users.

## Project structure

```
movie-recommender-neo4j/
├── docker-compose.yml      # Neo4j 5 (browser :7474, bolt :7687)
├── requirements.txt
├── .env.example
├── app/
│   ├── config.py           # env config
│   ├── db.py               # Neo4j driver + query helper
│   ├── recommender.py      # all Cypher / recommendation logic
│   └── main.py             # FastAPI endpoints
└── seed/
    ├── seed.cypher         # dataset + constraints
    └── load_data.py        # loads seed.cypher into Neo4j
```

## Setup

```bash
# 1. Start Neo4j
docker compose up -d
# Wait ~20s. Browser UI: http://localhost:7474 (neo4j / password123)

# 2. Install dependencies
pip install -r requirements.txt

# 3. Load seed data
python -m seed.load_data

# 4. Run the API
uvicorn app.main:app --reload
# Swagger docs: http://localhost:8000/docs
```

## API endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Neo4j connectivity check |
| GET | `/users` | List users |
| GET | `/movies` | List movies with actors/director |
| GET | `/users/{name}/likes` | Movies a user likes |
| GET | `/recommendations/{name}?limit=5` | **Recommend movies** (collaborative + content) |
| GET | `/users/{name}/similar?limit=5` | **Similar users** (Jaccard similarity) |
| GET | `/path?from=X&to=Y` | **Shortest relationship path** between any two entities |
| GET | `/common-interests?user_a=X&user_b=Y` | **Common interests** (movies, actors, directors, genres) |
| POST | `/likes` | Add a LIKES relationship `{"user","movie","rating"}` |

## Examples

```bash
curl "http://localhost:8000/recommendations/Raj"
curl "http://localhost:8000/users/Raj/similar"
curl "http://localhost:8000/path?from=Raj&to=Leonardo%20DiCaprio"
curl "http://localhost:8000/common-interests?user_a=Raj&user_b=Meera"
curl -X POST http://localhost:8000/likes \
  -H "Content-Type: application/json" \
  -d '{"user": "Raj", "movie": "Oppenheimer", "rating": 5}'
```

## How recommendations work

1. **Collaborative filtering** — users who liked your movies also liked X (weighted ×2).
2. **Content signals** — movies sharing actors or directors with your liked movies.
3. Scores are summed; already-liked movies are excluded.

Similar users use Jaccard similarity: `|shared| / |union of liked movies|`.

Shortest path uses Cypher `shortestPath()` across all relationship types (up to 10 hops), so you can connect a user to an actor, a movie to a director, etc.

## Useful Cypher (Neo4j Browser)

```cypher
// Visualize the whole graph
MATCH (n) RETURN n;

// Who likes Nolan movies?
MATCH (u:User)-[:LIKES]->(m:Movie)-[:DIRECTED_BY]->(d:Director {name:'Christopher Nolan'})
RETURN u.name, collect(m.title);
```
