CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS cleaned;
CREATE SCHEMA IF NOT EXISTS features;
CREATE SCHEMA IF NOT EXISTS enriched;

DROP TABLE IF EXISTS raw.raw_churn;

CREATE TABLE raw.raw_churn (
    "customerID" TEXT,
    "gender" TEXT,
    "SeniorCitizen" INTEGER,
    "Partner" TEXT,
    "Dependents" TEXT,
    "tenure" INTEGER,
    "PhoneService" TEXT,
    "MultipleLines" TEXT,
    "InternetService" TEXT,
    "OnlineSecurity" TEXT,
    "OnlineBackup" TEXT,
    "DeviceProtection" TEXT,
    "TechSupport" TEXT,
    "StreamingTV" TEXT,
    "StreamingMovies" TEXT,
    "Contract" TEXT,
    "PaperlessBilling" TEXT,
    "PaymentMethod" TEXT,
    "MonthlyCharges" DOUBLE PRECISION,
    "TotalCharges" TEXT,
    "Churn" TEXT
);