-- STEP 1: Can we trust the data?
-- Rule: add up all states and compare with the official National row.
-- A small difference is normal. A big one means rows are missing.
SELECT data_year,
       Brnd_Name,
       SUM(CASE WHEN Prscrbr_Geo_Lvl = 'State'    THEN Tot_Clms ELSE 0 END) AS all_states_total,
       SUM(CASE WHEN Prscrbr_Geo_Lvl = 'National' THEN Tot_Clms ELSE 0 END) AS national_row,
       SUM(CASE WHEN Prscrbr_Geo_Lvl = 'State'    THEN Tot_Clms ELSE 0 END)
     - SUM(CASE WHEN Prscrbr_Geo_Lvl = 'National' THEN Tot_Clms ELSE 0 END) AS difference
FROM part_d_sales
GROUP BY data_year, Brnd_Name
ORDER BY data_year, Brnd_Name;
