-- =====================================================================
-- DAY 4 - SQL BASICS
-- tables, rows, columns, data types · SELECT / WHERE / ORDER BY · DISTINCT / LIMIT / aliases
--
-- How to use: open fifa.db in DB Browser for SQLite -> "Execute SQL" tab.
-- Run ONE step at a time (select the query, press Ctrl/Cmd + Enter).
-- Read the comment, guess the answer, THEN run it.
-- =====================================================================

-- ---------------------------------------------------------------------
-- STEP 1 · What is a table?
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
-- STEP 2 · Data types: build a friendlier working table
-- We keep raw_players untouched (always keep the raw data!) and create
-- "players" with:
--   * snake_case column names (no spaces or symbols like "↓OVA" or "W/F")
--   * real INTEGER types for numbers we want to do maths on
-- Columns that still look messy (Value "€103.5M", Height "5'10\"") stay
-- TEXT for now - we fix those on Day 6.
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
-- STEP 3 · SELECT, WHERE, ORDER BY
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
-- STEP 4 · DISTINCT, LIMIT, aliases, expressions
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
