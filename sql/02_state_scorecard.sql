-- STEP 2: One row per state. This is the table the dashboard uses.
-- "Rival" = Farxiga + its own-company generic copy (Dapagliflozin).
-- If we forget the generic, Farxiga looks weaker than it really is.
DROP VIEW IF EXISTS state_scorecard;
CREATE VIEW state_scorecard AS
WITH state_sales AS (          -- put both years and both medicines side by side
  SELECT r.state_abbr, r.state_name, r.census_region AS region,
         SUM(CASE WHEN p.data_year = 2023 AND p.Brnd_Name =  'Jardiance' THEN p.Tot_Clms ELSE 0 END) AS jardiance_2023,
         SUM(CASE WHEN p.data_year = 2023 AND p.Brnd_Name <> 'Jardiance' THEN p.Tot_Clms ELSE 0 END) AS rival_2023,
         SUM(CASE WHEN p.data_year = 2024 AND p.Brnd_Name =  'Jardiance' THEN p.Tot_Clms ELSE 0 END) AS jardiance_2024,
         SUM(CASE WHEN p.data_year = 2024 AND p.Brnd_Name <> 'Jardiance' THEN p.Tot_Clms ELSE 0 END) AS rival_2024,
         SUM(CASE WHEN p.data_year = 2024 AND p.Brnd_Name =  'Jardiance' THEN p.Tot_Drug_Cst ELSE 0 END) AS jardiance_cost_2024,
         SUM(CASE WHEN p.data_year = 2024 AND p.Brnd_Name =  'Jardiance' THEN p.Tot_Prscrbrs ELSE 0 END) AS jardiance_doctors,
         SUM(CASE WHEN p.data_year = 2024 AND p.Brnd_Name =  'Farxiga'   THEN p.Tot_Prscrbrs ELSE 0 END) AS farxiga_doctors
  FROM part_d_sales p
  JOIN state_regions r ON r.state_name = p.Prscrbr_Geo_Desc   -- keeps 50 states + DC only
  GROUP BY r.state_abbr, r.state_name, r.census_region
),
country AS (                   -- the benchmark: Jardiance share of the whole country
  SELECT SUM(jardiance_2024) * 1.0 / SUM(jardiance_2024 + rival_2024) AS country_share
  FROM state_sales
),
gaps AS (
  SELECT s.*,
         jardiance_2024 + rival_2024                               AS market_2024,
         jardiance_2023 * 1.0 / (jardiance_2023 + rival_2023)      AS share_2023,
         jardiance_2024 * 1.0 / (jardiance_2024 + rival_2024)      AS share_2024,
         c.country_share * (jardiance_2024 + rival_2024)           AS expected_2024
  FROM state_sales s CROSS JOIN country c
)
SELECT state_abbr, state_name, region,
       jardiance_2023, rival_2023, jardiance_2024, rival_2024, market_2024,
       ROUND(share_2023, 4)                             AS share_2023,
       ROUND(share_2024, 4)                             AS share_2024,
       ROUND((share_2024 - share_2023) * 100, 2)        AS share_change_points,
       ROUND(expected_2024, 0)                          AS expected_2024,
       ROUND(expected_2024 - jardiance_2024, 0)         AS gap,            -- plus = behind benchmark
       CASE WHEN expected_2024 > jardiance_2024
            THEN ROUND(expected_2024 - jardiance_2024, 0) ELSE 0 END AS shortfall,
       ROUND(jardiance_cost_2024, 0)                    AS jardiance_cost_2024,
       jardiance_doctors, farxiga_doctors,
       CASE
         WHEN expected_2024 - jardiance_2024 >= 20000 AND share_2024 - share_2023 <= -0.015 THEN '1 Fix first'
         WHEN expected_2024 - jardiance_2024 >= 20000                                       THEN '2 Grow'
         WHEN expected_2024 <= jardiance_2024 AND share_2024 - share_2023 <= -0.015         THEN '3 Protect'
         ELSE '4 Watch' END                             AS action_group    -- cut-offs are our own choice
FROM gaps;

SELECT * FROM state_scorecard ORDER BY gap DESC;   -- export this result as output/state_scorecard.csv
