# Part 2 · Exercises — Clean

Use `players_clean` / `players_final` (created in `lesson.sql`). Write first, peek later.

1. **Loan watch.** List every player currently on loan, with the date their loan ends (`loan_date_end`). Soonest first.
2. **Name detective.** `player_url` looks like `http://sofifa.com/player/158023/lionel-messi/210006/`.
   Use `SUBSTR` and `INSTR` to pull out just the slug (`lionel-messi`).
   *Hint: the slug sits between the 5th and 6th `/`. Do it in two steps with a CTE: first cut off everything up to the player id, then cut what's left.*
3. **Tall and heavy.** Using the new numeric columns, find the 10 tallest players and their weight in kg. Compare with Part 1, exercise 8 — is the order right now?
4. **Bargain hunt.** Players whose release clause is **less than 1.5×** their market value (ignore `release_clause_eur = 0`).
5. **CASE practice.** Create an `age_group` label: `'U21'` (≤ 21), `'Prime'` (22–29), `'Veteran'` (30+). Count players and average rating per group.
6. **Quality check.** Write one query that returns the number of rows where `contract_status = 'Loan'` but `loan_date_end IS NULL`. What should the answer be? Why is a query like this useful?

### Challenge
- The cleaning in `lesson.sql` uses many `UPDATE` statements. Rewrite **steps 5 and 6** (height, weight, money) as a *single* `SELECT` with a CTE that never modifies a table. When would you prefer this style?
