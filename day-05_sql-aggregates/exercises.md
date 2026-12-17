# Day 5 · Exercises — Aggregates

Write each query yourself first. Stuck for 20 minutes? Peek at `solutions.sql`, then close it and write it again from memory.

Use the `players` table (created in step 2 of Day 4's `lesson.sql`).

1. **Age profile.** Average, youngest and oldest age per `best_position`. Order by average age, oldest first.
2. **WHERE or HAVING?** Show nationalities with at least 3 players whose *average* rating is 75 or more.
   *(Full dataset: change "3 players" to "100 players" — the answer gets more interesting.)*
3. **Spot the mess.** Write a query that proves you can't (yet) sort players by height correctly. Explain in one sentence why the order is wrong.

### Bonus
- What's the difference between `COUNT(*)` and `COUNT(hits)` on the `players` table? Run both. Why are they equal *right now*? (Day 6 will change that.)
