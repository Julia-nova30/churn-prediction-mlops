SELECT 'raw' AS layer, COUNT(*) AS rows FROM raw.raw_churn
UNION ALL
SELECT 'cleaned', COUNT(*) FROM cleaned.cleaned_churn
UNION ALL
SELECT 'enriched', COUNT(*) FROM enriched.enriched_churn
UNION ALL
SELECT 'features', COUNT(*) FROM features.features_churn;

SELECT
    "Contract",
    COUNT(*) AS total,
    ROUND(AVG(CASE WHEN "Churn" = 'Yes' THEN 1 ELSE 0 END)::NUMERIC, 3) AS churn_rate
FROM cleaned.cleaned_churn
GROUP BY "Contract"
ORDER BY churn_rate DESC;