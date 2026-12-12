-- =====================================================================
-- PART 1 - EXPLORE        (roadmap Days 1-5)
-- tables, rows, columns, data types · SELECT / WHERE / ORDER BY
-- DISTINCT / LIMIT / aliases · COUNT SUM AVG MIN MAX · GROUP BY / HAVING
--
-- How to use: open fifa.db in DB Browser for SQLite -> "Execute SQL" tab.
-- Run ONE step at a time (select the query, press Ctrl/Cmd + Enter).
-- Read the comment, guess the answer, THEN run it.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1 · What is a table?   (Day 1)
-- A table = a squad sheet. Each ROW is one player. Each COLUMN is one
-- fact about that player (age, club, rating...).
-- ---------------------------------------------------------------------

-- 1a. Peek at 5 rows. Never SELECT * on a big table without a LIMIT.
SELECT * FROM raw_players LIMIT 5;

-- 1b. How many players (rows) do we have?
SELECT COUNT(*) AS total_rows FROM raw_players;

-- 1c. What columns exist, and what TYPE is each one?
--     Notice: every column is TEXT - even Age and the rating.
--     A CSV has no types; the database only knows what we tell it.
SELECT name, type FROM pragma_table_info('raw_players');


-- ---------------------------------------------------------------------
-- STEP 2 · Data types: build a friendlier working table   (Day 1)
-- We keep raw_players untouched (always keep the raw data!) and create
-- "players" with:
--   * snake_case column names (no spaces or symbols like "↓OVA" or "W/F")
--   * real INTEGER types for numbers we want to do maths on
-- Columns that still look messy (Value "€103.5M", Height "5'10\"") stay
-- TEXT for now - we fix those in Part 2.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS players;

CREATE TABLE players AS
SELECT
    CAST(ID AS INTEGER)       AS id,
    Name                      AS short_name,
    LongName                  AS full_name,
    playerUrl                 AS player_url,
    Nationality               AS nationality,
    CAST(Age AS INTEGER)      AS age,
    CAST("↓OVA" AS INTEGER)   AS ova,          -- overall rating right now
    CAST(POT AS INTEGER)      AS pot,          -- potential (best rating they could reach)
    Club                      AS club,
    Contract                  AS contract,
    Positions                 AS positions,
    "Best Position"           AS best_position,
    Height                    AS height,
    Weight                    AS weight,
    "Preferred Foot"          AS preferred_foot,
    Joined                    AS joined,
    "Loan Date End"           AS loan_date_end,
    Value                     AS value,
    Wage                      AS wage,
    "Release Clause"          AS release_clause,
    "W/F"                     AS weak_foot,
    SM                        AS skill_moves,
    IR                        AS international_rep,
    CAST(PAC AS INTEGER)      AS pace,
    CAST(SHO AS INTEGER)      AS shooting,
    CAST(PAS AS INTEGER)      AS passing,
    CAST(DRI AS INTEGER)      AS dribbling,
    CAST(DEF AS INTEGER)      AS defending,
    CAST(PHY AS INTEGER)      AS physical,
    Hits                      AS hits
FROM raw_players;

-- 2a. Check the new types. typeof() tells you what SQLite actually stored.
SELECT full_name, age, typeof(age) AS age_type, value, typeof(value) AS value_type
FROM players
LIMIT 3;


-- ---------------------------------------------------------------------
-- STEP 3 · SELECT, WHERE, ORDER BY   (Day 2)
-- SELECT = which columns · FROM = which table
-- WHERE  = which rows    · ORDER BY = in what order
-- ---------------------------------------------------------------------

-- 3a. The 10 best players in the game.
SELECT full_name, nationality, ova
FROM players
ORDER BY ova DESC
LIMIT 10;

-- 3b. Young talent: 21 or younger, sorted by potential.
SELECT full_name, age, ova, pot
FROM players
WHERE age <= 21
ORDER BY pot DESC, ova DESC
LIMIT 10;

-- 3c. Combine conditions with AND / OR / IN.
SELECT full_name, best_position, ova
FROM players
WHERE best_position IN ('ST', 'CF')
  AND ova >= 80
ORDER BY ova DESC;

-- 3d. Pattern matching with LIKE:  %  = "anything".
--     Everyone who can play somewhere on the wing (LW, RW, LWB, RWB...).
SELECT full_name, positions
FROM players
WHERE positions LIKE '%W%'
LIMIT 10;


-- ---------------------------------------------------------------------
-- STEP 4 · DISTINCT, LIMIT, aliases, expressions   (Day 3)
-- ---------------------------------------------------------------------

-- 4a. DISTINCT removes repeats: which nationalities are in the game?
SELECT DISTINCT nationality
FROM players
ORDER BY nationality
LIMIT 20;

-- 4b. Expressions + aliases (AS): how much can each player still grow?
SELECT full_name,
       ova,
       pot,
       pot - ova AS room_to_grow
FROM players
ORDER BY room_to_grow DESC
LIMIT 10;

-- 4c. A "face card" rating: average of the 6 headline stats.
SELECT full_name,
       ROUND((pace + shooting + passing + dribbling + defending + physical) / 6.0, 1) AS card_avg
FROM players
ORDER BY card_avg DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- STEP 5 · Aggregates: COUNT, SUM, AVG, MIN, MAX   (Day 4)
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
--     Keep this in mind: it's exactly why Part 2 (cleaning) exists.
SELECT SUM(value) AS total_value_attempt, MIN(value), MAX(value)
FROM players;


-- ---------------------------------------------------------------------
-- STEP 6 · GROUP BY and HAVING   (Day 5)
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
-- CLIFFHANGER -> Part 2
-- Look at these columns. Could you sort by height? Sum the wages?
-- Group by club? Not yet. That's what cleaning is for.
-- ---------------------------------------------------------------------
SELECT club, contract, height, weight, value, wage, weak_foot, hits
FROM players
LIMIT 8;
