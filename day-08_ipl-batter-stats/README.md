# 🏏 Day 8 · Turn IPL ball-by-ball data into one row per batter

Virat Kohli has the most runs in this IPL data: **9,346**. Today you build the table that lets you check that yourself, and every batter after him.

## What you'll learn
- Loop over hundreds of match files and add up totals per player.
- Why a wide doesn't count as a ball faced.
- How to save a clean table (`batters.csv`) for the next days.

## Steps
1. `batters.csv` is already here (186 batters with 300+ balls faced), so you can skip to Day 9. To rebuild it yourself, download `ipl_json.zip` from https://cricsheet.org/downloads/, unzip it into a new folder, then run:
   `python build_batter_stats.py <that folder>` (use `python3` on Mac/Linux)
2. Open `batters.csv`. Columns: `runs`, `balls` (faced), `fours_sixes` (balls hit for 4 or 6), `outs` (times dismissed).
3. Read `build_batter_stats.py`. It has three numbered steps.

## Try it yourself
- Who has the most fours and sixes? Sort by `fours_sixes`.
- Who has the highest runs per ball, among batters with 1,000+ balls?

## Credit
Data: [Cricsheet](https://cricsheet.org/), Open Data Commons Attribution License (ODC-By). `batters.csv` is a summary built from their ball-by-ball files.
