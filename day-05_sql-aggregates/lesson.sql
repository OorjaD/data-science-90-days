-- =====================================================================
-- DAY 5 - AGGREGATES
-- COUNT SUM AVG MIN MAX · GROUP BY / HAVING
--
-- How to use: open fifa.db in DB Browser for SQLite -> "Execute SQL" tab.
-- Run ONE step at a time (select the query, press Ctrl/Cmd + Enter).
-- Read the comment, guess the answer, THEN run it.
-- Run Day 4 first (it creates the "players" table).
-- =====================================================================

-- ---------------------------------------------------------------------
-- STEP 5 · Aggregates: COUNT, SUM, AVG, MIN, MAX
-- An aggregate squashes many rows into ONE number.
-- ---------------------------------------------------------------------
SELECT COUNT(*)              AS players,
       COUNT(DISTINCT club)  AS clubs,
       ROUND(AVG(age), 1)    AS avg_age,
       MIN(ova)              AS lowest_ova,
       MAX(ova)              AS highest_ova,
       ROUND(AVG(ova), 1)    AS avg_ova
FROM players;

-- 5a. Try to add up every player's market value...
--     You get 0 - because "€103.5M" is TEXT, not a number.
--     Keep this in mind: it's exactly why Day 6 (cleaning) exists.
SELECT SUM(value) AS total_value_attempt, MIN(value), MAX(value)
FROM players;


-- ---------------------------------------------------------------------
-- STEP 6 · GROUP BY and HAVING
-- GROUP BY = one result row per group (per nation, per position...).
-- WHERE  filters ROWS  before grouping.
-- HAVING filters GROUPS after grouping (so it can use COUNT, AVG...).
-- ---------------------------------------------------------------------

-- 6a. How many players per position, and how good are they on average?
SELECT best_position,
       COUNT(*)           AS players,
       ROUND(AVG(ova), 1) AS avg_ova
FROM players
GROUP BY best_position
ORDER BY avg_ova DESC;

-- 6b. Strongest nations - but only nations with enough players to be fair.
--     Full dataset: try HAVING COUNT(*) >= 50.  Sample data: >= 1 is fine.
SELECT nationality,
       COUNT(*)           AS players,
       ROUND(AVG(ova), 1) AS avg_ova,
       MAX(ova)           AS best_ova
FROM players
GROUP BY nationality
HAVING COUNT(*) >= 1
ORDER BY avg_ova DESC
LIMIT 15;

-- 6c. WHERE + GROUP BY + HAVING together:
--     among players aged 23 or under (WHERE), which positions have
--     an average potential of 80+ (HAVING)?
SELECT best_position,
       COUNT(*)           AS young_players,
       ROUND(AVG(pot), 1) AS avg_potential
FROM players
WHERE age <= 23
GROUP BY best_position
HAVING AVG(pot) >= 80
ORDER BY avg_potential DESC;


-- ---------------------------------------------------------------------
-- CLIFFHANGER -> Day 6
-- Look at these columns. Could you sort by height? Sum the wages?
-- Group by club? Not yet. That's what cleaning is for.
-- ---------------------------------------------------------------------
SELECT club, contract, height, weight, value, wage, weak_foot, hits
FROM players
LIMIT 8;
