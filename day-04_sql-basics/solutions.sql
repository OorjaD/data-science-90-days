-- Day 4 · Solutions  (try exercises.md yourself first!)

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
