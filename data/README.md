# Data

## Start right away: `sample_players.csv`
25 **made-up** players in the exact same messy format as the real FIFA 21 file (same 77 columns, same problems: hidden line breaks in club names, `5'10"` heights, `€103.5M` values, `4 ★` ratings, a duplicate row, empty cells). Use it to learn the steps in 2 minutes.

## The real thing: FIFA 21 messy raw dataset (~19k players)
1. Download it from Kaggle (free account): **FIFA 21 messy, raw dataset for cleaning/exploring** — https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring
2. Unzip and put **`fifa21 raw data v2.csv`** in this `data/` folder (keep the exact file name).
3. From the repo root, run `python setup/load_data.py` — it picks the full file automatically.

The full file isn't included in this repo: it's Kaggle's to distribute, so please download it from there.

## `nation_confederation.csv`
A small lookup table (nation → UEFA / CONMEBOL / CAF / AFC / CONCACAF / OFC) used for JOINs in the scouting report. It's **incomplete on purpose** — finding and fixing the gaps is an exercise.

## If a column name doesn't match
The lessons expect the Kaggle file's original headers (e.g. `↓OVA`, `W/F`, `Release Clause`). If your copy differs, run:
```sql
SELECT name FROM pragma_table_info('raw_players');
```
and update that one line in step 2 of `day-04_sql-basics/lesson.sql`.
