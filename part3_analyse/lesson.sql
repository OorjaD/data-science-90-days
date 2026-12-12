-- =====================================================================
-- PART 3 - ANALYSE        (roadmap Days 6-7, 10-11, 14)
-- INNER / LEFT / FULL JOIN · subqueries vs CTEs
-- window functions: ROW_NUMBER, RANK, running totals · mini-project
--
-- Run Part 1 and Part 2 first (they create players_final).
-- BigQuery (Days 12-13) lives in bigquery.md in this folder.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1 · Meet the second table   (Day 6)
-- nation_confederation maps a country to its football confederation
-- (UEFA = Europe, CONMEBOL = South America, CAF = Africa, AFC = Asia,
--  CONCACAF = North/Central America, OFC = Oceania).
-- It's INCOMPLETE on purpose - you'll see why in step 3.
-- ---------------------------------------------------------------------
SELECT * FROM nation_confederation LIMIT 10;

SELECT confederation, COUNT(*) AS nations
FROM nation_confederation
GROUP BY confederation;


-- ---------------------------------------------------------------------
-- STEP 2 · INNER JOIN = only rows that match in BOTH tables
-- "ON" says how the tables connect: players.nationality = lookup.nationality
-- p and n are short table aliases so we type less.
-- ---------------------------------------------------------------------
SELECT p.full_name, p.nationality, n.confederation, p.ova
FROM players_final AS p
INNER JOIN nation_confederation AS n
        ON p.nationality = n.nationality
ORDER BY p.ova DESC
LIMIT 10;

-- 2a. Which confederation has the best players on average?
SELECT n.confederation,
       COUNT(*)                         AS players,
       ROUND(AVG(p.ova), 1)             AS avg_ova,
       SUM(CASE WHEN p.ova >= 80 THEN 1 ELSE 0 END) AS players_80_plus
FROM players_final AS p
INNER JOIN nation_confederation AS n ON p.nationality = n.nationality
GROUP BY n.confederation
ORDER BY avg_ova DESC;


-- ---------------------------------------------------------------------
-- STEP 3 · LEFT JOIN = ALL rows from the left table, matched or not
-- Unmatched rows get NULL for the right table's columns.
-- Superpower: finding what's MISSING.
-- ---------------------------------------------------------------------

-- 3a. Compare: INNER JOIN silently dropped some players!
SELECT (SELECT COUNT(*) FROM players_final)                     AS all_players,
       (SELECT COUNT(*) FROM players_final p
          JOIN nation_confederation n ON p.nationality = n.nationality) AS after_inner_join;

-- 3b. Who got dropped? LEFT JOIN + WHERE right side IS NULL.
SELECT p.nationality, COUNT(*) AS players_without_confederation
FROM players_final AS p
LEFT JOIN nation_confederation AS n ON p.nationality = n.nationality
WHERE n.confederation IS NULL
GROUP BY p.nationality
ORDER BY players_without_confederation DESC;
-- Exercise in exercises.md: add the missing nations to the CSV and reload.


-- ---------------------------------------------------------------------
-- STEP 4 · FULL OUTER JOIN = everything from both sides
-- (needs SQLite 3.39+; DB Browser and recent Python have it)
-- Shows players with no confederation AND confederations' nations
-- with no players in our data.
-- ---------------------------------------------------------------------
SELECT COALESCE(p.nationality, n.nationality) AS nation,
       COUNT(p.id)                            AS players,
       n.confederation
FROM players_final AS p
FULL OUTER JOIN nation_confederation AS n ON p.nationality = n.nationality
GROUP BY nation, n.confederation
ORDER BY players ASC, nation
LIMIT 15;


-- ---------------------------------------------------------------------
-- STEP 5 · Subqueries vs CTEs   (Day 10)
-- Question: which players are better than their own club's average?
-- ---------------------------------------------------------------------

-- 5a. Subquery version: a query inside a query.
SELECT full_name, club, ova
FROM players_final AS p
WHERE ova > (SELECT AVG(ova) FROM players_final WHERE club = p.club)
ORDER BY club, ova DESC;

-- 5b. CTE version: same answer, but you can read it top to bottom.
WITH club_avg AS (
    SELECT club, AVG(ova) AS avg_ova
    FROM players_final
    GROUP BY club
)
SELECT p.full_name, p.club, p.ova, ROUND(c.avg_ova, 1) AS club_avg_ova,
       ROUND(p.ova - c.avg_ova, 1) AS above_avg_by
FROM players_final AS p
JOIN club_avg AS c ON p.club = c.club
WHERE p.ova > c.avg_ova
ORDER BY above_avg_by DESC;


-- ---------------------------------------------------------------------
-- STEP 6 · Window functions   (Day 11)
-- A window function calculates across related rows WITHOUT squashing
-- them into one row (unlike GROUP BY).
--   OVER (PARTITION BY x ORDER BY y)  =  "within each x, ordered by y"
-- ---------------------------------------------------------------------

-- 6a. ROW_NUMBER: rank players inside each club.
SELECT club, full_name, ova,
       ROW_NUMBER() OVER (PARTITION BY club ORDER BY ova DESC) AS rank_in_club
FROM players_final
ORDER BY club, rank_in_club;

-- 6b. The best player at every club = keep rank_in_club = 1.
--     (You can't filter a window function in WHERE, so wrap it in a CTE.)
WITH ranked AS (
    SELECT club, full_name, ova,
           ROW_NUMBER() OVER (PARTITION BY club ORDER BY ova DESC) AS rank_in_club
    FROM players_final
)
SELECT club, full_name AS star_player, ova
FROM ranked
WHERE rank_in_club = 1
ORDER BY ova DESC;

-- 6c. ROW_NUMBER vs RANK vs DENSE_RANK - what happens with ties?
SELECT full_name, ova,
       ROW_NUMBER() OVER (ORDER BY ova DESC) AS row_number,
       RANK()       OVER (ORDER BY ova DESC) AS rank,
       DENSE_RANK() OVER (ORDER BY ova DESC) AS dense_rank
FROM players_final
LIMIT 12;

-- 6d. Running total: each club's wage bill, adding players from
--     highest paid to lowest. The last row per club = full wage bill.
SELECT club, full_name, wage_eur,
       SUM(wage_eur) OVER (PARTITION BY club ORDER BY wage_eur DESC
                           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_wage_bill
FROM players_final
ORDER BY club, wage_eur DESC;

-- 6e. Compare each player to the club average on the SAME row.
SELECT club, full_name, ova,
       ROUND(AVG(ova) OVER (PARTITION BY club), 1) AS club_avg,
       ova - ROUND(AVG(ova) OVER (PARTITION BY club), 1) AS diff
FROM players_final
ORDER BY club, ova DESC;


-- ---------------------------------------------------------------------
-- STEP 7 · Mini-project   (Day 14)
-- You're a scout. Answer the 5 questions in mini_project.md yourself
-- first - solutions are in solutions.sql. Here's question 1 as a
-- worked example:
--
-- Q1. Top 10 "wonderkids": age 21 or under, potential 80+,
--     ranked by how much they can still grow.
-- ---------------------------------------------------------------------
SELECT full_name, age, club, ova, pot,
       pot - ova AS room_to_grow,
       printf('€%,d', value_eur) AS value
FROM players_final
WHERE age <= 21
  AND pot >= 80
ORDER BY room_to_grow DESC, pot DESC
LIMIT 10;
