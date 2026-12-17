-- Scouting report · Solutions  (try exercises.md and mini_project.md yourself first!)

-- 1. Fix the lookup: after editing the CSV and reloading, this returns no rows.
SELECT p.nationality, COUNT(*) AS players
FROM players_final p
LEFT JOIN nation_confederation n ON p.nationality = n.nationality
WHERE n.confederation IS NULL
GROUP BY p.nationality
ORDER BY players DESC;

-- 2. Join + group
SELECT n.confederation,
       SUM(CASE WHEN p.preferred_foot = 'Left' THEN 1 ELSE 0 END) AS left_footed,
       ROUND(AVG(CASE WHEN p.preferred_foot = 'Left' THEN p.pace END), 1) AS left_footed_avg_pace
FROM players_final p
JOIN nation_confederation n ON p.nationality = n.nationality
GROUP BY n.confederation
ORDER BY left_footed DESC;

-- 3. Subquery ...
SELECT full_name, club, wage_eur
FROM players_final
WHERE wage_eur > (SELECT AVG(wage_eur) FROM players_final)
ORDER BY wage_eur DESC;

-- ... and as a CTE
WITH avg_wage AS (SELECT AVG(wage_eur) AS w FROM players_final)
SELECT p.full_name, p.club, p.wage_eur
FROM players_final p, avg_wage a
WHERE p.wage_eur > a.w
ORDER BY p.wage_eur DESC;

-- 4. Top 3 per position
WITH ranked AS (
    SELECT best_position, full_name, ova,
           ROW_NUMBER() OVER (PARTITION BY best_position ORDER BY ova DESC) AS rn
    FROM players_final
)
SELECT best_position, rn AS position_rank, full_name, ova
FROM ranked
WHERE rn <= 3
ORDER BY best_position, rn;

-- 5. Ties for 2nd-highest rating
WITH r AS (
    SELECT full_name, ova, DENSE_RANK() OVER (ORDER BY ova DESC) AS dr
    FROM players_final
)
SELECT full_name, ova FROM r WHERE dr = 2;

-- 6. Share of club wage bill
SELECT club, full_name, wage_eur,
       ROUND(100.0 * wage_eur / NULLIF(SUM(wage_eur) OVER (PARTITION BY club), 0), 1) AS pct_of_club_wages
FROM players_final
ORDER BY club, pct_of_club_wages DESC;


-- ===================== MINI-PROJECT =====================

-- Q2. Rating per million euros, strikers rated 75+
SELECT full_name, club, ova,
       printf('€%,d', value_eur) AS value,
       ROUND(ova / NULLIF(value_eur / 1000000.0, 0), 2) AS ova_per_million
FROM players_final
WHERE best_position IN ('ST', 'CF')
  AND ova >= 75
  AND value_eur > 0
ORDER BY ova_per_million DESC
LIMIT 10;

-- Q3. Wage bill vs squad quality
WITH clubs AS (
    SELECT club,
           SUM(wage_eur)      AS wage_bill,
           ROUND(AVG(ova), 1) AS avg_ova,
           COUNT(*)           AS squad_size
    FROM players_final
    GROUP BY club
)
SELECT club, squad_size,
       printf('€%,d', wage_bill)                AS weekly_wage_bill,
       RANK() OVER (ORDER BY wage_bill DESC)    AS wage_rank,
       avg_ova,
       RANK() OVER (ORDER BY avg_ova DESC)      AS quality_rank
FROM clubs
ORDER BY wage_rank
LIMIT 15;

-- Q4. 80+ players per confederation, and their share
SELECT n.confederation,
       COUNT(*) AS players,
       SUM(CASE WHEN p.ova >= 80 THEN 1 ELSE 0 END) AS players_80_plus,
       ROUND(100.0 * SUM(CASE WHEN p.ova >= 80 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_80_plus
FROM players_final p
JOIN nation_confederation n ON p.nationality = n.nationality
GROUP BY n.confederation
ORDER BY players_80_plus DESC;

-- Q5. Contracts ending in 2021, rated 80+
SELECT full_name, club, age, ova, contract_status, contract_end,
       printf('€%,d', value_eur) AS value
FROM players_final
WHERE contract_end = 2021
  AND ova >= 80
ORDER BY ova DESC, value_eur DESC;
