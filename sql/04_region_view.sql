-- STEP 4: Is it a whole-region problem, or only some states?
SELECT region,
       ROUND(100.0 * SUM(jardiance_2024) / SUM(market_2024), 1) AS share_2024,
       SUM(shortfall)                                           AS shortfall,
       SUM(CASE WHEN shortfall > 0 THEN 1 ELSE 0 END)           AS states_behind,
       COUNT(*)                                                 AS states
FROM state_scorecard
GROUP BY region
ORDER BY shortfall DESC;
