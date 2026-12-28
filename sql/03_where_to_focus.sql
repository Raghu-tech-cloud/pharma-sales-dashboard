-- STEP 3: How much of the total shortfall sits in the top states?
SELECT state_name, action_group, share_2024, share_change_points, shortfall,
       ROUND(100.0 * SUM(shortfall) OVER (ORDER BY shortfall DESC)
                   / SUM(shortfall) OVER (), 1) AS running_percent
FROM state_scorecard
WHERE shortfall > 0
ORDER BY shortfall DESC;
