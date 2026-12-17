"""
Export the cleaned table (players_final, created on Day 6) to data/players_clean.csv
so you can upload it to BigQuery (see bonus_sql-scouting-report/bigquery.md).

Usage (from the repo root):
    python setup/export_clean.py
"""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
conn = sqlite3.connect(ROOT / "fifa.db")
try:
    cur = conn.execute("SELECT * FROM players_final")
except sqlite3.OperationalError:
    raise SystemExit("players_final not found - run the Day 4, 5 and 6 lessons first.")

out = ROOT / "data" / "players_clean.csv"
with open(out, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow([d[0] for d in cur.description])
    n = 0
    for row in cur:
        w.writerow(row)
        n += 1
print(f"Wrote {n:,} rows to {out.relative_to(ROOT)}")
