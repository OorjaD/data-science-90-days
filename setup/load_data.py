"""
Load the FIFA 21 CSV into a local SQLite database (fifa.db).

Usage (run from the repo root):
    python setup/load_data.py            # uses the full Kaggle file if it's in data/, otherwise the sample
    python setup/load_data.py --sample   # always use the small practice sample

Creates two tables:
    raw_players          every column from the CSV, stored as TEXT, exactly as it is in the file (messy on purpose)
    nation_confederation a small lookup table we JOIN to in the scouting report

Only uses the Python standard library - nothing to install.
"""
import csv
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
DB_PATH = ROOT / "fifa.db"

FULL_FILE = DATA / "fifa21 raw data v2.csv"   # name of the file inside the Kaggle download
SAMPLE_FILE = DATA / "sample_players.csv"
LOOKUP_FILE = DATA / "nation_confederation.csv"


def load_csv(conn, csv_path, table):
    with open(csv_path, newline="", encoding="utf-8-sig") as f:
        reader = csv.reader(f)
        header = next(reader)
        cols = ", ".join(f'"{h}" TEXT' for h in header)
        conn.execute(f'DROP TABLE IF EXISTS "{table}"')
        conn.execute(f'CREATE TABLE "{table}" ({cols})')
        placeholders = ", ".join("?" for _ in header)
        rows = [r for r in reader if r]
        conn.executemany(f'INSERT INTO "{table}" VALUES ({placeholders})', rows)
    return len(header), len(rows)


def main():
    use_sample = "--sample" in sys.argv
    players_csv = SAMPLE_FILE if (use_sample or not FULL_FILE.exists()) else FULL_FILE

    if players_csv == SAMPLE_FILE and not use_sample:
        print(f"Full dataset not found at: {FULL_FILE.relative_to(ROOT)}")
        print("Using the small practice sample instead (see data/README.md to get the full file).\n")

    conn = sqlite3.connect(DB_PATH)
    n_cols, n_rows = load_csv(conn, players_csv, "raw_players")
    _, n_lookup = load_csv(conn, LOOKUP_FILE, "nation_confederation")
    conn.commit()
    conn.close()

    print(f"Loaded {players_csv.name}: {n_rows:,} rows x {n_cols} columns -> table raw_players")
    print(f"Loaded {LOOKUP_FILE.name}: {n_lookup} rows -> table nation_confederation")
    print(f"Database: {DB_PATH.name}  (open it in DB Browser for SQLite, or run: python setup/run_sql.py day-04_sql-basics/lesson.sql)")


if __name__ == "__main__":
    main()
