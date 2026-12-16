import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine
import psycopg2

PROJECT_ROOT = Path(__file__).resolve().parent.parent

def get_db_url():
    user = os.getenv("POSTGRES_USER", "postgres")
    password = os.getenv("POSTGRES_PASSWORD", "postgres")
    host = os.getenv("POSTGRES_HOST", "localhost")
    port = os.getenv("POSTGRES_PORT", "5433")
    db = os.getenv("POSTGRES_DB", "churn_db")
    return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db}"

def main():
    db_url = get_db_url()
    csv_path = PROJECT_ROOT / "data" / "raw" / "telco_churn.csv"
    df = pd.read_csv(csv_path)

    engine = create_engine(db_url)

    with engine.begin() as conn:
        conn.exec_driver_sql((PROJECT_ROOT / "sql" / "schema.sql").read_text())

    df.to_sql("raw_churn", engine, schema="raw", if_exists="append", index=False)

    with engine.begin() as conn:
        conn.exec_driver_sql((PROJECT_ROOT / "sql" / "layers.sql").read_text())

    queries_sql = (PROJECT_ROOT / "sql" / "queries.sql").read_text()
    statements = [s.strip() for s in queries_sql.split(";") if s.strip()]

    with engine.connect() as conn:
        for stmt in statements:
            res = conn.exec_driver_sql(stmt)
            print("\n--- RESULT ---")
            for row in res.fetchall():
                print(row)

if __name__ == "__main__":
    main()