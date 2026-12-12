# Mini-project · The Scouting Report  (roadmap Day 14)

You're a data analyst at a club. The sporting director wants answers by Friday. Answer each question with **one SQL query**, then write **one sentence** about what it means.

| # | Business question | SQL you'll need |
|---|---|---|
| 1 | Who are the top 10 wonderkids (≤ 21, potential 80+) with the most room to grow? | WHERE, ORDER BY, expressions — *worked example in `lesson.sql`* |
| 2 | Which strikers (`ST`/`CF`) give the most rating per million euros? Only count players rated 75+. | expressions, WHERE, NULLIF to avoid ÷ 0 |
| 3 | Which club has the biggest wage bill — and is it the best squad? Show wage bill and average rating side by side, plus each club's rank on both. | GROUP BY, CTE, RANK() |
| 4 | Which confederation produces the most 80+ players, and what share of each confederation's players is that? | JOIN, CASE WHEN, GROUP BY |
| 5 | Whose contract ends in 2021 while they're rated 80+? These are next summer's bargains. | WHERE on cleaned columns, ORDER BY |

## Deliverable (what to push to GitHub)
1. `my_scouting_report.sql` — your 5 queries, each with a comment explaining it.
2. `INSIGHTS.md` — one page: the 5 answers as short bullet points + one chart or table screenshot if you like.
3. A short README line: *"Built during Day 14 of my 90-day data challenge."*

Solutions: `solutions.sql` (questions 2–5). Compare *after* you've tried.
