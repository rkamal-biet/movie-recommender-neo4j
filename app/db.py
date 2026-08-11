"""Neo4j driver lifecycle — a single driver shared across the app."""
from neo4j import GraphDatabase, Driver

from app.config import NEO4J_URI, NEO4J_USER, NEO4J_PASSWORD

_driver: Driver | None = None


def get_driver() -> Driver:
    global _driver
    if _driver is None:
        _driver = GraphDatabase.driver(NEO4J_URI, auth=(NEO4J_USER, NEO4J_PASSWORD))
    return _driver


def close_driver() -> None:
    global _driver
    if _driver is not None:
        _driver.close()
        _driver = None


def run_query(query: str, **params) -> list[dict]:
    """Run a Cypher query and return records as list of dicts."""
    with get_driver().session() as session:
        result = session.run(query, **params)
        return [record.data() for record in result]
