-- Part 1 · Solutions  (try exercises.md yourself first!)

-- 1. Squad sheet
SELECT full_name, age, club
FROM players
ORDER BY age ASC
LIMIT 15;

-- 2. Left-footers
SELECT COUNT(*) AS left_footed
FROM players
WHERE preferred_foot = 'Left';

-- 3. Elite keepers
SELECT full_name, club, ova
FROM players
WHERE best_position = 'GK'
  AND ova >= 80
ORDER BY ova DESC;

-- 4. Nation count
SELECT COUNT(DISTINCT nationality) AS nations
FROM players;

-- 5. Speed vs power
SELECT full_name, pace, physical, pace - physical AS pace_minus_physical
FROM players
ORDER BY ABS(pace - physical) DESC
LIMIT 10;

-- 6. Age profile
SELECT best_position,
       ROUND(AVG(age), 1) AS avg_age,
       MIN(age)           AS youngest,
       MAX(age)           AS oldest
FROM players
GROUP BY best_position
ORDER BY avg_age DESC;

-- 7. WHERE or HAVING? -> HAVING, because both conditions are about the GROUP.
SELECT nationality, COUNT(*) AS players, ROUND(AVG(ova), 1) AS avg_ova
FROM players
GROUP BY nationality
HAVING COUNT(*) >= 3          -- full dataset: >= 100
   AND AVG(ova) >= 75
ORDER BY avg_ova DESC;

-- 8. Spot the mess: height is TEXT with two formats ('183cm' and 5'10"),
--    so it sorts alphabetically - every feet-and-inches value lands after the cm ones.
SELECT full_name, height
FROM players
ORDER BY height DESC
LIMIT 10;

-- Bonus: equal right now because empty cells were imported as '' (text), not NULL.
SELECT COUNT(*) AS all_rows, COUNT(hits) AS hits_not_null FROM players;
