-- Part 2 · Solutions  (try exercises.md yourself first!)

-- 1. Loan watch
SELECT full_name, club, contract, loan_date_end
FROM players_clean
WHERE contract_status = 'Loan'
ORDER BY loan_date_end;

-- 2. Name detective
WITH after_id AS (
    -- 'http://sofifa.com/player/' is 25 characters long -> start at 26
    -- then skip past the next '/' (after the numeric id)
    SELECT full_name,
           SUBSTR(player_url, 26)                                          AS rest,      -- '158023/lionel-messi/210006/'
           SUBSTR(SUBSTR(player_url, 26), INSTR(SUBSTR(player_url, 26), '/') + 1) AS from_slug -- 'lionel-messi/210006/'
    FROM players_clean
)
SELECT full_name,
       SUBSTR(from_slug, 1, INSTR(from_slug, '/') - 1) AS slug
FROM after_id
LIMIT 10;

-- 3. Tall and heavy (now sorted correctly, because height_cm is a number)
SELECT full_name, height_cm, weight_kg
FROM players_final
ORDER BY height_cm DESC
LIMIT 10;

-- 4. Bargain hunt
SELECT full_name, club,
       printf('€%,d', value_eur)          AS value,
       printf('€%,d', release_clause_eur) AS release_clause,
       ROUND(1.0 * release_clause_eur / value_eur, 2) AS clause_to_value
FROM players_final
WHERE release_clause_eur > 0
  AND value_eur > 0
  AND release_clause_eur < 1.5 * value_eur
ORDER BY clause_to_value;

-- 5. CASE practice
SELECT CASE
           WHEN age <= 21 THEN 'U21'
           WHEN age <= 29 THEN 'Prime'
           ELSE 'Veteran'
       END AS age_group,
       COUNT(*)           AS players,
       ROUND(AVG(ova), 1) AS avg_ova
FROM players_final
GROUP BY age_group
ORDER BY avg_ova DESC;

-- 6. Quality check -> should be 0. Checks like this catch broken data
--    automatically, every time new data arrives (you'll reuse this idea in pipelines).
SELECT COUNT(*) AS loans_missing_end_date
FROM players_clean
WHERE contract_status = 'Loan'
  AND loan_date_end IS NULL;

-- Challenge: the same cleaning as a read-only CTE (raw data never changes,
-- easy to re-run, easy to turn into a VIEW). UPDATEs are handy for exploring
-- step by step; a single SELECT is better for repeatable pipelines.
WITH base AS (
    SELECT full_name, height, weight,
           REPLACE(value, '€', '') AS v,
           REPLACE(wage,  '€', '') AS w
    FROM players
)
SELECT full_name,
       CASE
           WHEN height LIKE '%cm' THEN CAST(REPLACE(height, 'cm', '') AS REAL)
           ELSE ROUND(CAST(SUBSTR(height, 1, INSTR(height, '''') - 1) AS REAL) * 30.48
                    + CAST(REPLACE(SUBSTR(height, INSTR(height, '''') + 1), '"', '') AS REAL) * 2.54, 0)
       END AS height_cm,
       CASE
           WHEN weight LIKE '%kg' THEN CAST(REPLACE(weight, 'kg', '') AS REAL)
           ELSE ROUND(CAST(REPLACE(weight, 'lbs', '') AS REAL) / 2.20462, 0)
       END AS weight_kg,
       CAST(CASE WHEN v LIKE '%M' THEN CAST(REPLACE(v, 'M', '') AS REAL) * 1000000
                 WHEN v LIKE '%K' THEN CAST(REPLACE(v, 'K', '') AS REAL) * 1000
                 ELSE CAST(v AS REAL) END AS INTEGER) AS value_eur,
       CAST(CASE WHEN w LIKE '%M' THEN CAST(REPLACE(w, 'M', '') AS REAL) * 1000000
                 WHEN w LIKE '%K' THEN CAST(REPLACE(w, 'K', '') AS REAL) * 1000
                 ELSE CAST(w AS REAL) END AS INTEGER) AS wage_eur
FROM base
LIMIT 10;
