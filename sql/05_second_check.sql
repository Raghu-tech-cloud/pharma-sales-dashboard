-- STEP 5: Does the answer change if we count patients or 30-day supplies
-- instead of prescriptions? If the same states stay on top, trust it more.
WITH m AS (
  SELECT r.state_name,
         SUM(CASE WHEN Brnd_Name = 'Jardiance' THEN Tot_30day_Fills ELSE 0 END) AS j_fills, SUM(Tot_30day_Fills) AS all_fills,
         SUM(CASE WHEN Brnd_Name = 'Jardiance' THEN Tot_Benes ELSE 0 END)       AS j_pat,   SUM(Tot_Benes)       AS all_pat
  FROM part_d_sales p JOIN state_regions r ON r.state_name = p.Prscrbr_Geo_Desc
  WHERE data_year = 2024 GROUP BY r.state_name
),
c AS (SELECT SUM(j_fills)*1.0/SUM(all_fills) AS f, SUM(j_pat)*1.0/SUM(all_pat) AS p FROM m)
SELECT m.state_name,
       s.gap                                    AS gap_prescriptions,
       ROUND(c.f * all_fills - j_fills, 0)      AS gap_30day_supplies,
       ROUND(c.p * all_pat   - j_pat, 0)        AS gap_patients,
       RANK() OVER (ORDER BY s.gap DESC)                       AS rank_prescriptions,
       RANK() OVER (ORDER BY c.f * all_fills - j_fills DESC)   AS rank_supplies,
       RANK() OVER (ORDER BY c.p * all_pat   - j_pat DESC)     AS rank_patients
FROM m JOIN state_scorecard s ON s.state_name = m.state_name CROSS JOIN c
ORDER BY rank_prescriptions LIMIT 10;
