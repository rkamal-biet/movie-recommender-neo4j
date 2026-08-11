"""Load seed.cypher into Neo4j.

Usage:  python -m seed.load_data   (from project root, after `docker compose up -d`)
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from app.db import get_driver, close_driver  # noqa: E402

SEED_FILE = Path(__file__).parent / "seed.cypher"


def main() -> None:
    statements = [s.strip() for s in SEED_FILE.read_text(encoding="utf-8").split(";") if s.strip()]
    driver = get_driver()
    with driver.session() as session:
        for i, stmt in enumerate(statements, 1):
            session.run(stmt).consume()
            print(f"[{i}/{len(statements)}] ok")
    counts = driver.session().run(
        "MATCH (n) RETURN labels(n)[0] AS label, count(*) AS count ORDER BY label"
    ).data()
    print("\nNode counts:")
    for row in counts:
        print(f"  {row['label']}: {row['count']}")
    close_driver()
    print("\nSeed complete.")


if __name__ == "__main__":
    main()
