# ⚽ Learn SQL with FIFA — from messy data to a scouting report

Part of my **90-day data + AI challenge** on Instagram ([@oorja.dorkar](https://instagram.com/oorja.dorkar)). The reels show the highlights; **this repo is where you actually learn**: every step is written out, commented and runnable.

You'll take the messiest FIFA 21 dataset on Kaggle (~19k players, 77 columns), clean it with SQL, and answer real scouting questions. No prior SQL needed.

---

## Start here
| Reel | What | Where |
|---|---|---|
| 2 | The 90-day roadmap | [`00_start_here/reel-02_roadmap`](00_start_here/reel-02_roadmap/) |
| 3 | Quick setup: VS Code, Python, virtual environment | [`00_start_here/reel-03_setup-guide`](00_start_here/reel-03_setup-guide/) |
| 4 | SQL explained with FIFA (the intro) | [Setup below](#setup-5-minutes) |

## What you'll learn

| Part | Reel | Roadmap days | You'll learn | Ends with |
|---|---|---|---|---|
| [1 · Explore](part1_explore/) | Reel 5 | Days 1–5 | tables & data types, `SELECT` `WHERE` `ORDER BY`, `DISTINCT` `LIMIT` aliases, `COUNT` `SUM` `AVG` `MIN` `MAX`, `GROUP BY` vs `HAVING` | Why `SUM(value)` = 0 😅 |
| [2 · Clean](part2_clean/) | Reel 6 | Days 8–10 | duplicates, NULL vs empty, `TRIM` `REPLACE` `SUBSTR` `INSTR`, `CASE WHEN`, `COALESCE`, unit conversion, text → dates, CTEs, data-quality checks | A clean, typed table |
| [3 · Analyse](part3_analyse/) | Reel 7 | Days 6–7, 10–14 | `INNER` / `LEFT` / `FULL` joins, subqueries vs CTEs, `ROW_NUMBER` `RANK` running totals, BigQuery | A 5-question scouting report |

Each part has:
- `lesson.sql` — step-by-step, every query explained in comments. **Start here.**
- `exercises.md` — practise on your own.
- `solutions.sql` — check yourself *after* trying.

---

## Setup (5 minutes)

**You need:** [Python 3](https://www.python.org/downloads/) and [DB Browser for SQLite](https://sqlitebrowser.org/dl/) (free, lets you run SQL with a click). Nothing else to install.

```bash
# 1. Get the repo (or click "Fork" first so you can push your own answers)
git clone https://github.com/OorjaD/fifa-sql-challenge.git
cd fifa-sql-challenge

# 2. Load the data into a local database (fifa.db)
python setup/load_data.py            # use python3 on Mac/Linux if python doesn't work
```

That loads the small practice sample so you can start straight away. For the **full 19k-player dataset**, follow [`data/README.md`](data/README.md) (free Kaggle download), then run `python setup/load_data.py` again.

**3. Open `fifa.db` in DB Browser → "Execute SQL" tab → open `part1_explore/lesson.sql`.**
Select one query at a time and run it (Ctrl/Cmd + Enter).

Prefer the terminal? Run a whole lesson and see every result:
```bash
python setup/run_sql.py part1_explore/lesson.sql
```

---

## How to study (the 60–90 min rule)
1. **15–25 min:** read the lesson comments. Before each query, *guess* the result.
2. **35–55 min:** run it, then change something (a filter, a column) and predict again. Then do the exercises **without** looking at the solutions.
3. **5–10 min:** write 2–3 notes in your own words and commit them.

Stuck? Give it 20 minutes, check the comments, make a tiny example, then peek at the solution — and rewrite it from memory.

## Show your work
Fork the repo, put your answers in `my_answers/`, and push. Finish the mini-project in [`part3_analyse/mini_project.md`](part3_analyse/mini_project.md) — it's a real portfolio piece.

---

## Repo map
```
00_start_here/   reel 2 roadmap (PDF) · reel 3 setup guide
data/            sample data, lookup table, how to get the full Kaggle file
setup/           load_data.py · run_sql.py · export_clean.py (for BigQuery)
part1_explore/   lesson.sql · exercises.md · solutions.sql
part2_clean/     lesson.sql · exercises.md · solutions.sql
part3_analyse/   lesson.sql · exercises.md · solutions.sql · mini_project.md · bigquery.md
```

Run the parts in order — each one builds the table the next one uses:
`raw_players` → **Part 1** → `players` → **Part 2** → `players_clean` / `players_final` → **Part 3**

## Credits
- Dataset: [FIFA 21 messy, raw dataset for cleaning/exploring](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring) by yagunnersya on Kaggle.
- The cleaning steps in Part 2 build on [FIFA 21 Dataset Cleaning using SQL](https://medium.com/@Splendor001/fifa-21-dataset-cleaning-using-sql-9134ba06eb5) (SQL Server), rewritten here for SQLite with read-before-write checks.
- Player stats belong to EA SPORTS FC / sofifa; this repo is for learning only and isn't affiliated with FIFA or EA.
