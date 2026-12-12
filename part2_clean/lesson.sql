-- =====================================================================
-- PART 2 - CLEAN          (roadmap Days 8-10)
-- duplicates · NULL vs empty · string functions · CASE WHEN · COALESCE
-- numeric conversions · date strings · CTEs · data-quality checks
--
-- Run Part 1 first (it creates the "players" table).
-- Golden rule of cleaning: LOOK before you CHANGE.
-- Every fix below is: (1) a SELECT that previews the change,
--                     (2) the UPDATE that applies it,
--                     (3) a check that it worked.
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 0 · Work on a copy
-- If you break something, just re-run this step and start over.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS players_clean;
CREATE TABLE players_clean AS SELECT * FROM players;

SELECT COUNT(*) AS rows_before_cleaning FROM players_clean;


-- ---------------------------------------------------------------------
-- STEP 1 · Duplicates
-- ---------------------------------------------------------------------

-- 1a. Is id unique? Any id that appears more than once is a duplicate row.
SELECT id, full_name, COUNT(*) AS copies
FROM players_clean
GROUP BY id
HAVING COUNT(*) > 1;

-- 1b. A looser check: same name + age + club + nationality.
--     This can flag two DIFFERENT records (e.g. a loan) - always eyeball
--     the flagged rows before you delete anything.
SELECT full_name, age, club, nationality, COUNT(*) AS copies
FROM players_clean
GROUP BY full_name, age, club, nationality
HAVING COUNT(*) > 1;

-- 1c. Delete exact duplicates: keep the first copy of each id.
--     rowid is SQLite's hidden row number.
DELETE FROM players_clean
WHERE rowid NOT IN (SELECT MIN(rowid) FROM players_clean GROUP BY id);

-- 1d. Check: should return nothing now.
SELECT id, COUNT(*) FROM players_clean GROUP BY id HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- STEP 2 · Empty text vs NULL   (Day 8)
-- When a CSV is imported, an empty cell becomes '' (empty text), NOT NULL.
-- NULL means "unknown". COUNT(column) skips NULLs but counts ''.
-- ---------------------------------------------------------------------

-- 2a. See the problem: COUNT(hits) counts the empty ones too.
SELECT COUNT(*)                                AS all_rows,
       COUNT(hits)                             AS hits_counted,
       SUM(CASE WHEN hits = '' THEN 1 ELSE 0 END) AS hits_empty_text
FROM players_clean;

-- 2b. NULLIF(x, '') returns NULL when x is '' - otherwise x.
UPDATE players_clean
SET hits          = NULLIF(TRIM(hits), ''),
    loan_date_end = NULLIF(TRIM(loan_date_end), ''),
    joined        = NULLIF(TRIM(joined), '');

-- 2c. Check: hits_counted is now lower than all_rows.
SELECT COUNT(*) AS all_rows, COUNT(hits) AS hits_counted FROM players_clean;

-- 2d. Count NULLs in the columns we care about most.
SELECT SUM(full_name IS NULL)   AS null_names,
       SUM(age IS NULL)         AS null_ages,
       SUM(nationality IS NULL) AS null_nations,
       SUM(club IS NULL)        AS null_clubs,
       SUM(hits IS NULL)        AS null_hits
FROM players_clean;


-- ---------------------------------------------------------------------
-- STEP 3 · Strings: the invisible characters in "club"   (Day 9)
-- The club names start with hidden line breaks: '\n\n\n\nFC Something'.
-- char(10) = new line, char(13) = carriage return, char(9) = tab.
-- ---------------------------------------------------------------------

-- 3a. Preview. LENGTH shows the hidden characters.
SELECT club,
       LENGTH(club)                                              AS len_before,
       TRIM(club, char(10) || char(13) || char(9) || ' ')        AS club_fixed,
       LENGTH(TRIM(club, char(10) || char(13) || char(9) || ' ')) AS len_after
FROM players_clean
LIMIT 5;

-- 3b. Apply it, and turn any double spaces inside the name into single ones.
UPDATE players_clean
SET club = REPLACE(TRIM(club, char(10) || char(13) || char(9) || ' '), '  ', ' ');

-- 3c. Check: GROUP BY club finally works.
SELECT club, COUNT(*) AS players
FROM players_clean
GROUP BY club
ORDER BY players DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- STEP 4 · CASE WHEN: split "contract" into useful columns   (Day 8)
-- The contract column mixes 3 formats:
--   '2017 ~ 2025'            -> normal contract (start ~ end)
--   'Jun 30, 2021 On Loan'   -> on loan, returns on that date
--   'Free'                   -> no club contract
-- CASE WHEN is SQL's if / else-if / else.
-- ---------------------------------------------------------------------

-- 4a. What formats exist? (Always check before writing the CASE.)
SELECT CASE
           WHEN contract LIKE '% ~ %'     THEN 'start ~ end'
           WHEN contract LIKE '%On Loan%' THEN 'loan'
           WHEN contract = 'Free'         THEN 'free'
           ELSE 'OTHER - investigate!'
       END AS contract_format,
       COUNT(*) AS players,
       MIN(contract) AS example
FROM players_clean
GROUP BY contract_format;

-- 4b. Add the new columns...
ALTER TABLE players_clean ADD COLUMN contract_status TEXT;
ALTER TABLE players_clean ADD COLUMN contract_start  INTEGER;
ALTER TABLE players_clean ADD COLUMN contract_end    INTEGER;

-- 4c. ...and fill them. SUBSTR(text, start, length); a negative start
--     counts from the end, so SUBSTR(x, -4) = the last 4 characters.
UPDATE players_clean
SET contract_status = CASE
                          WHEN contract LIKE '%On Loan%' THEN 'Loan'
                          WHEN contract = 'Free'         THEN 'Free'
                          ELSE 'Contract'
                      END,
    contract_start  = CASE
                          WHEN contract LIKE '% ~ %' THEN CAST(SUBSTR(contract, 1, 4) AS INTEGER)
                      END,
    contract_end    = CASE
                          WHEN contract LIKE '% ~ %'     THEN CAST(SUBSTR(contract, -4) AS INTEGER)
                          WHEN contract LIKE '%On Loan%' THEN CAST(SUBSTR(REPLACE(contract, ' On Loan', ''), -4) AS INTEGER)
                      END;
-- Note: CASE with no ELSE gives NULL - exactly right for "no start year".

-- 4d. Check.
SELECT contract, contract_status, contract_start, contract_end
FROM players_clean
ORDER BY contract_status
LIMIT 10;


-- ---------------------------------------------------------------------
-- STEP 5 · Numbers hiding in text: height and weight   (Day 9)
-- Height comes as '183cm' OR feet'inches like 5'10"
-- Weight comes as '78kg'  OR '159lbs'
-- 1 ft = 30.48 cm · 1 in = 2.54 cm · 1 kg = 2.20462 lbs
-- INSTR(text, x) = position of x inside text (0 if not found).
-- ---------------------------------------------------------------------

-- 5a. Preview the height conversion.
SELECT height,
       CASE
           WHEN height LIKE '%cm' THEN CAST(REPLACE(height, 'cm', '') AS REAL)
           WHEN INSTR(height, '''') > 0 THEN ROUND(
                 CAST(SUBSTR(height, 1, INSTR(height, '''') - 1) AS REAL) * 30.48            -- feet
               + CAST(REPLACE(SUBSTR(height, INSTR(height, '''') + 1), '"', '') AS REAL) * 2.54 -- inches
             , 0)
       END AS height_cm
FROM players_clean
LIMIT 8;
-- ('''' is how you write ONE single-quote character inside a SQL string.)

-- 5b. Apply both conversions into new numeric columns.
ALTER TABLE players_clean ADD COLUMN height_cm REAL;
ALTER TABLE players_clean ADD COLUMN weight_kg REAL;

UPDATE players_clean
SET height_cm = CASE
                    WHEN height LIKE '%cm' THEN CAST(REPLACE(height, 'cm', '') AS REAL)
                    WHEN INSTR(height, '''') > 0 THEN ROUND(
                          CAST(SUBSTR(height, 1, INSTR(height, '''') - 1) AS REAL) * 30.48
                        + CAST(REPLACE(SUBSTR(height, INSTR(height, '''') + 1), '"', '') AS REAL) * 2.54
                      , 0)
                END,
    weight_kg = CASE
                    WHEN weight LIKE '%kg'  THEN CAST(REPLACE(weight, 'kg', '') AS REAL)
                    WHEN weight LIKE '%lbs' THEN ROUND(CAST(REPLACE(weight, 'lbs', '') AS REAL) / 2.20462, 0)
                END;

-- 5c. Check: any rows we failed to convert? (Should be 0.)
SELECT SUM(height_cm IS NULL) AS height_not_converted,
       SUM(weight_kg IS NULL) AS weight_not_converted,
       MIN(height_cm), MAX(height_cm), MIN(weight_kg), MAX(weight_kg)
FROM players_clean;


-- ---------------------------------------------------------------------
-- STEP 6 · Money: '€103.5M', '€560K', '€0'  ->  real numbers in euros
-- Plan: remove '€' -> look at the last letter -> multiply.
--   M = million (x 1,000,000) · K = thousand (x 1,000)
-- ---------------------------------------------------------------------

-- 6a. Preview on value.
SELECT value,
       CASE
           WHEN value LIKE '%M' THEN CAST(REPLACE(REPLACE(value, '€', ''), 'M', '') AS REAL) * 1000000
           WHEN value LIKE '%K' THEN CAST(REPLACE(REPLACE(value, '€', ''), 'K', '') AS REAL) * 1000
           ELSE CAST(REPLACE(value, '€', '') AS REAL)
       END AS value_eur
FROM players_clean
LIMIT 8;

-- 6b. Apply to value, wage AND release_clause.
--     Classic copy-paste bug: when you duplicate the CASE for wage,
--     make sure EVERY reference says wage (not value). Same for release_clause.
ALTER TABLE players_clean ADD COLUMN value_eur          INTEGER;
ALTER TABLE players_clean ADD COLUMN wage_eur           INTEGER;
ALTER TABLE players_clean ADD COLUMN release_clause_eur INTEGER;

UPDATE players_clean
SET value_eur = CAST(CASE
        WHEN value LIKE '%M' THEN CAST(REPLACE(REPLACE(value, '€', ''), 'M', '') AS REAL) * 1000000
        WHEN value LIKE '%K' THEN CAST(REPLACE(REPLACE(value, '€', ''), 'K', '') AS REAL) * 1000
        ELSE CAST(REPLACE(value, '€', '') AS REAL)
    END AS INTEGER),
    wage_eur = CAST(CASE
        WHEN wage LIKE '%M' THEN CAST(REPLACE(REPLACE(wage, '€', ''), 'M', '') AS REAL) * 1000000
        WHEN wage LIKE '%K' THEN CAST(REPLACE(REPLACE(wage, '€', ''), 'K', '') AS REAL) * 1000
        ELSE CAST(REPLACE(wage, '€', '') AS REAL)
    END AS INTEGER),
    release_clause_eur = CAST(CASE
        WHEN release_clause LIKE '%M' THEN CAST(REPLACE(REPLACE(release_clause, '€', ''), 'M', '') AS REAL) * 1000000
        WHEN release_clause LIKE '%K' THEN CAST(REPLACE(REPLACE(release_clause, '€', ''), 'K', '') AS REAL) * 1000
        ELSE CAST(REPLACE(release_clause, '€', '') AS REAL)
    END AS INTEGER);

-- 6c. Remember SUM(value) = 0 in Part 1? Try again.
SELECT SUM(value_eur)                AS total_market_value_eur,
       printf('€%,d', SUM(value_eur)) AS pretty,
       MAX(wage_eur)                 AS top_weekly_wage_eur
FROM players_clean;


-- ---------------------------------------------------------------------
-- STEP 7 · Star ratings and "hits"
-- weak_foot '4 ★', skill_moves '5★', international_rep '1 ★'  -> 4, 5, 1
-- hits '1.6K' -> 1600 ; '540' -> 540 ; NULL stays NULL
-- ---------------------------------------------------------------------
UPDATE players_clean
SET weak_foot         = CAST(SUBSTR(TRIM(weak_foot), 1, 1) AS INTEGER),
    skill_moves       = CAST(SUBSTR(TRIM(skill_moves), 1, 1) AS INTEGER),
    international_rep = CAST(SUBSTR(TRIM(international_rep), 1, 1) AS INTEGER),
    hits = CASE
               WHEN hits LIKE '%K' THEN CAST(CAST(REPLACE(hits, 'K', '') AS REAL) * 1000 AS INTEGER)
               ELSE CAST(hits AS INTEGER)
           END;

SELECT full_name, weak_foot, skill_moves, international_rep, hits, typeof(hits)
FROM players_clean
LIMIT 6;

-- 7a. COALESCE(a, b) = "use a, but if a is NULL use b".
--     Handy for display: show 0 hits instead of NULL.
SELECT full_name, hits, COALESCE(hits, 0) AS hits_or_zero
FROM players_clean
WHERE hits IS NULL;


-- ---------------------------------------------------------------------
-- STEP 8 · Date text -> real dates   (Day 9)
-- 'Jul 1, 2017' isn't a date SQL understands. ISO format is: '2017-07-01'.
-- We pull out month, day and year with string functions, then glue them
-- back together with printf().
-- ---------------------------------------------------------------------
ALTER TABLE players_clean ADD COLUMN joined_date TEXT;

UPDATE players_clean
SET joined_date = printf('%s-%02d-%02d',
        SUBSTR(joined, -4),                                                  -- year
        (INSTR('JanFebMarAprMayJunJulAugSepOctNovDec', SUBSTR(joined, 1, 3)) + 2) / 3, -- month number
        CAST(SUBSTR(joined, 5, INSTR(joined, ',') - 5) AS INTEGER))          -- day
WHERE joined IS NOT NULL;

-- 8a. Now real date maths works. FIFA 21 data was collected in 2020,
--     so measure "years at club" up to the end of 2020.
SELECT full_name, joined, joined_date,
       ROUND((julianday('2020-12-31') - julianday(joined_date)) / 365.25, 1) AS years_at_club
FROM players_clean
ORDER BY years_at_club DESC
LIMIT 8;


-- ---------------------------------------------------------------------
-- STEP 9 · A CTE to build the final tidy table   (Day 10)
-- WITH name AS (query) lets you name a step and use it like a table.
-- Here: keep only clean, typed columns - this is what Part 3 uses.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS players_final;

CREATE TABLE players_final AS
WITH tidy AS (
    SELECT id, full_name, nationality, age, ova, pot, club, best_position, positions,
           preferred_foot, contract_status, contract_start, contract_end, joined_date,
           height_cm, weight_kg, value_eur, wage_eur, release_clause_eur,
           CAST(weak_foot AS INTEGER)         AS weak_foot,
           CAST(skill_moves AS INTEGER)       AS skill_moves,
           CAST(international_rep AS INTEGER) AS international_rep,
           pace, shooting, passing, dribbling, defending, physical,
           hits
    FROM players_clean
)
SELECT * FROM tidy;


-- ---------------------------------------------------------------------
-- STEP 10 · Data-quality checks (you'll meet these again in the
-- pipelines phase - this is the same idea).
-- Each row should come back as 0 problems.
-- ---------------------------------------------------------------------
SELECT 'duplicate ids'        AS check_name, COUNT(*) - COUNT(DISTINCT id) AS problems FROM players_final
UNION ALL
SELECT 'missing height',       SUM(height_cm IS NULL) FROM players_final
UNION ALL
SELECT 'missing value',        SUM(value_eur IS NULL) FROM players_final
UNION ALL
SELECT 'ova outside 1-99',     SUM(ova NOT BETWEEN 1 AND 99) FROM players_final
UNION ALL
SELECT 'club still has \n',    SUM(INSTR(club, char(10)) > 0) FROM players_final
UNION ALL
SELECT 'contract not parsed',  SUM(contract_status = 'Contract' AND contract_end IS NULL) FROM players_final;

-- Done! players_final is clean. On to Part 3.
SELECT COUNT(*) AS clean_rows FROM players_final;
