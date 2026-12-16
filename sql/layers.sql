DROP TABLE IF EXISTS cleaned.cleaned_churn;

CREATE TABLE cleaned.cleaned_churn AS
SELECT DISTINCT
    "customerID",
    "gender",
    "SeniorCitizen",
    "Partner",
    "Dependents",
    "tenure",
    "PhoneService",
    "MultipleLines",
    "InternetService",
    "OnlineSecurity",
    "OnlineBackup",
    "DeviceProtection",
    "TechSupport",
    "StreamingTV",
    "StreamingMovies",
    "Contract",
    "PaperlessBilling",
    "PaymentMethod",
    "MonthlyCharges",
    COALESCE(NULLIF(TRIM("TotalCharges"), '')::DOUBLE PRECISION, 0.0) AS "TotalCharges",
    "Churn"
FROM raw.raw_churn;

DROP TABLE IF EXISTS enriched.enriched_churn;

CREATE TABLE enriched.enriched_churn AS
SELECT
    *,
    ROUND(("TotalCharges" / GREATEST("tenure", 1))::NUMERIC, 2) AS "AvgMonthlySpend",
    (
        "SeniorCitizen" +
        CASE WHEN "Partner" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "Dependents" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "PhoneService" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "MultipleLines" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "OnlineSecurity" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "OnlineBackup" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "DeviceProtection" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "TechSupport" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "StreamingTV" = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN "StreamingMovies" = 'Yes' THEN 1 ELSE 0 END
    ) AS "NumServices"
FROM cleaned.cleaned_churn;

DROP TABLE IF EXISTS features.features_churn;

CREATE TABLE features.features_churn AS
SELECT
    "tenure",
    "MonthlyCharges",
    "TotalCharges",
    "AvgMonthlySpend",
    "NumServices",
    CASE WHEN "gender" = 'Male' THEN 1 ELSE 0 END AS "is_male",
    "SeniorCitizen",
    CASE WHEN "Partner" = 'Yes' THEN 1 ELSE 0 END AS "has_partner",
    CASE WHEN "Dependents" = 'Yes' THEN 1 ELSE 0 END AS "has_dependents",
    CASE WHEN "PhoneService" = 'Yes' THEN 1 ELSE 0 END AS "has_phone",
    CASE WHEN "MultipleLines" = 'Yes' THEN 1 ELSE 0 END AS "has_multiple_lines",
    CASE WHEN "InternetService" = 'Fiber optic' THEN 1 ELSE 0 END AS "internet_fiber",
    CASE WHEN "InternetService" = 'DSL' THEN 1 ELSE 0 END AS "internet_dsl",
    CASE WHEN "OnlineSecurity" = 'Yes' THEN 1 ELSE 0 END AS "has_online_security",
    CASE WHEN "OnlineBackup" = 'Yes' THEN 1 ELSE 0 END AS "has_online_backup",
    CASE WHEN "DeviceProtection" = 'Yes' THEN 1 ELSE 0 END AS "has_device_protection",
    CASE WHEN "TechSupport" = 'Yes' THEN 1 ELSE 0 END AS "has_tech_support",
    CASE WHEN "StreamingTV" = 'Yes' THEN 1 ELSE 0 END AS "has_streaming_tv",
    CASE WHEN "StreamingMovies" = 'Yes' THEN 1 ELSE 0 END AS "has_streaming_movies",
    CASE WHEN "Contract" = 'One year' THEN 1 ELSE 0 END AS "contract_one_year",
    CASE WHEN "Contract" = 'Two year' THEN 1 ELSE 0 END AS "contract_two_year",
    CASE WHEN "PaperlessBilling" = 'Yes' THEN 1 ELSE 0 END AS "paperless_billing",
    CASE WHEN "PaymentMethod" = 'Electronic check' THEN 1 ELSE 0 END AS "pay_electronic_check",
    CASE WHEN "PaymentMethod" = 'Credit card (automatic)' THEN 1 ELSE 0 END AS "pay_credit_card",
    CASE WHEN "PaymentMethod" = 'Bank transfer (automatic)' THEN 1 ELSE 0 END AS "pay_bank_transfer",
    CASE WHEN "Churn" = 'Yes' THEN 1 ELSE 0 END AS "target"
FROM enriched.enriched_churn;