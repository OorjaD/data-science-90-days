"""
Run a .sql file against fifa.db and print every result.

Usage (from the repo root):
    python setup/run_sql.py day-04_sql-basics/lesson.sql
    python setup/run_sql.py day-04_sql-basics/lesson.sql --max-rows 50

Each statement is printed with the comment above it, then its result as a small table.
Tip: you learn more by typing the queries yourself in DB Browser for SQLite -
use this script to check your work or to see the whole lesson run end to end.
"""
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "fifa.db"


def split_statements(sql_text):
    statements, buf = [], ""
    for line in sql_text.splitlines(keepends=True):
        buf += line
        if sqlite3.complete_statement(buf):
            if buf.strip():
                statements.append(buf.strip())
            buf = ""
    if buf.strip() and any(not l.strip().startswith("--") for l in buf.strip().splitlines() if l.strip()):
        statements.append(buf.strip())
    return statements


def show(cursor, max_rows):
    if cursor.description is None:
        print(f"   ok ({cursor.rowcount if cursor.rowcount >= 0 else 0} rows affected)\n")
        return
    headers = [d[0] for d in cursor.description]
    rows = cursor.fetchmany(max_rows + 1)
    more = len(rows) > max_rows
    rows = rows[:max_rows]
    cells = [[("NULL" if v is None else repr(v) if isinstance(v, str) and ("\n" in v or v == "") else str(v)) for v in r] for r in rows]
    widths = [min(30, max([len(h)] + [len(c[i]) for c in cells])) for i, h in enumerate(headers)]
    fmt = lambda vals: " | ".join(v[:30].ljust(w) for v, w in zip(vals, widths))
    print("   " + fmt(headers))
    print("   " + "-+-".join("-" * w for w in widths))
    for c in cells:
        print("   " + fmt(c))
    print(f"   ... (showing first {max_rows} rows)\n" if more else "")


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    max_rows = int(sys.argv[sys.argv.index("--max-rows") + 1]) if "--max-rows" in sys.argv else 15
    sql_file = Path(sys.argv[1])
    if not DB_PATH.exists():
        sys.exit("fifa.db not found - run: python setup/load_data.py")

    conn = sqlite3.connect(DB_PATH)
    for stmt in split_statements(sql_file.read_text(encoding="utf-8")):
        lines = stmt.splitlines()
        comments = [l for l in lines if l.strip().startswith("--")]
        code = "\n".join(l for l in lines if not l.strip().startswith("--")).strip()
        if not code:
            continue
        if comments:
            print("\n".join(comments[-3:]))
        print(">> " + code.replace("\n", "\n   "))
        try:
            show(conn.execute(code), max_rows)
        except sqlite3.Error as e:
            print(f"   ERROR: {e}\n")
    conn.commit()
    conn.close()


if __name__ == "__main__":
    main()
