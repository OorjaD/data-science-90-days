# ⚽ Days 4–6 · Learn SQL with FIFA: from messy data to a clean table

You'll take the messiest FIFA 21 dataset on Kaggle (~19k players, 77 columns), clean it with SQL, and answer real scouting questions. No prior SQL needed.

---

## The FIFA SQL days

| Day | Folder | You'll learn | Ends with |
|---|---|---|---|
| 4 | [`day-04_sql-basics`](../day-04_sql-basics/) | tables & data types, `SELECT` `WHERE` `ORDER BY`, `DISTINCT` `LIMIT`, aliases | A friendlier working table |
| 5 | [`day-05_sql-aggregates`](../day-05_sql-aggregates/) | `COUNT` `SUM` `AVG` `MIN` `MAX`, `GROUP BY` vs `HAVING` | Why `SUM(value)` = 0 😅 |
| 6 | [`day-06_clean-data`](../day-06_clean-data/) | duplicates, NULL vs empty, `TRIM` `REPLACE` `SUBSTR`, `CASE WHEN`, unit conversion, CTEs | A clean, typed table |
| Bonus | [`bonus_sql-scouting-report`](../bonus_sql-scouting-report/) | joins, subqueries vs CTEs, window functions, BigQuery | A 5-question scouting report |

Each day has `lesson.sql` (step by step, every query explained: **start here**), `exercises.md` (practise on your own) and `solutions.sql` (check yourself *after* trying).

---

## Setup (5 minutes)

**You need:** [Python 3](https://www.python.org/downloads/) and [DB Browser for SQLite](https://sqlitebrowser.org/dl/) (free, lets you run SQL with a click).

```bash
git clone https://github.com/OorjaD/data-science-90-days.git
cd data-science-90-days
python setup/load_data.py            # python3 on Mac/Linux. Creates fifa.db
```

That loads the small practice sample. For the **full 19k-player dataset**, follow [`data/README.md`](../data/README.md), then run `python setup/load_data.py` again.

**Open `fifa.db` in DB Browser → "Execute SQL" → open `day-04_sql-basics/lesson.sql`.** Run one query at a time (Ctrl/Cmd + Enter). Or run a whole lesson in the terminal, from the repo root:
```bash
python setup/run_sql.py day-04_sql-basics/lesson.sql
```

Run the days in order, because each one builds the table the next one uses:
`raw_players` → **Day 4** → `players` → **Day 6** → `players_clean` / `players_final` → **scouting report**

## How to study (the 60–90 min rule)
1. **15–25 min:** read the lesson comments. Before each query, *guess* the result.
2. **35–55 min:** run it, then change something and predict again. Then do the exercises **without** looking at the solutions.
3. **5–10 min:** write 2–3 notes in your own words and commit them.

Stuck? Give it 20 minutes, check the comments, make a tiny example, then peek at the solution and rewrite it from memory.

## Credits
- Dataset: [FIFA 21 messy, raw dataset for cleaning/exploring](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring) by yagunnersya on Kaggle.
- The cleaning steps in Day 6 build on [FIFA 21 Dataset Cleaning using SQL](https://medium.com/@Splendor001/fifa-21-dataset-cleaning-using-sql-9134ba06eb5) (SQL Server), rewritten here for SQLite with read-before-write checks.
- Player stats belong to EA SPORTS FC / sofifa; this repo is for learning only and isn't affiliated with FIFA or EA.
