# Scouting report · Exercises — Analyse

Use `players_final` and `nation_confederation`.

1. **Fix the lookup.** Step 3 of the lesson showed nations with no confederation. Add the missing ones to `data/nation_confederation.csv`, re-run `python setup/load_data.py`, then Parts 1–2, and check the LEFT JOIN returns nothing.
   *(Full dataset: there will be dozens. Sort by player count and do the biggest first — that's real-world prioritising.)*
2. **Join + group.** For each confederation: number of left-footed players and their average `pace`.
3. **Subquery.** Players whose wage is above the overall average wage. Then rewrite it as a CTE.
4. **Top 3 per position.** Use `ROW_NUMBER()` to list the 3 best players for every `best_position`.
5. **Ties.** Using `DENSE_RANK()`, find every player tied for the 2nd-highest rating.
6. **Share of wage bill.** For each player: their wage as a % of their club's total wage bill. *(Hint: `SUM(wage_eur) OVER (PARTITION BY club)`.)*

Then do the **mini-project** in `mini_project.md`.
