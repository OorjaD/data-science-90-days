# Part 1 · Exercises — Explore

Write each query yourself first. Stuck for 20 minutes? Peek at `solutions.sql`, then close it and write it again from memory.

Use the `players` table (created in step 2 of `lesson.sql`).

1. **Squad sheet.** Show the full name, age and club of the 15 youngest players. Youngest first.
2. **Left-footers.** How many players are left-footed? (Column: `preferred_foot`.)
3. **Elite keepers.** List every goalkeeper (`best_position = 'GK'`) rated 80 or more, best first.
4. **Nation count.** How many *different* nationalities are in the game? (One number.)
5. **Speed vs power.** For each player show `pace`, `physical` and a new column `pace_minus_physical`. Who has the biggest gap?
6. **Age profile.** Average, youngest and oldest age per `best_position`. Order by average age, oldest first.
7. **WHERE or HAVING?** Show nationalities with at least 3 players whose *average* rating is 75 or more.
   *(Full dataset: change "3 players" to "100 players" — the answer gets more interesting.)*
8. **Spot the mess.** Write a query that proves you can't (yet) sort players by height correctly. Explain in one sentence why the order is wrong.

### Bonus
- What's the difference between `COUNT(*)` and `COUNT(hits)` on the `players` table? Run both. Why are they equal *right now*? (Part 2 will change that.)
