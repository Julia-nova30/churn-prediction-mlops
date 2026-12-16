from pathlib import Path
import joblib
import pandas as pd
from fastapi import FastAPI
from pydantic import BaseModel, Field

PROJECT_ROOT = Path(__file__).resolve().parent.parent
MODEL_PATH = PROJECT_ROOT / "models" / "churn_rf_model.joblib"

model = joblib.load(MODEL_PATH)
app = FastAPI(title="Churn Prediction API", version="1.0.0")


class CustomerFeatures(BaseModel):
    tenure: int = Field(..., ge=0)
    MonthlyCharges: float = Field(..., ge=0)
    TotalCharges: float = Field(..., ge=0)
    AvgMonthlySpend: float = Field(..., ge=0)
    NumServices: int = Field(..., ge=0, le=20)
    is_male: int = Field(..., ge=0, le=1)
    SeniorCitizen: int = Field(..., ge=0, le=1)
    has_partner: int = Field(..., ge=0, le=1)
    has_dependents: int = Field(..., ge=0, le=1)
    has_phone: int = Field(..., ge=0, le=1)
    has_multiple_lines: int = Field(..., ge=0, le=1)
    internet_fiber: int = Field(..., ge=0, le=1)
    internet_dsl: int = Field(..., ge=0, le=1)
    has_online_security: int = Field(..., ge=0, le=1)
    has_online_backup: int = Field(..., ge=0, le=1)
    has_device_protection: int = Field(..., ge=0, le=1)
    has_tech_support: int = Field(..., ge=0, le=1)
    has_streaming_tv: int = Field(..., ge=0, le=1)
    has_streaming_movies: int = Field(..., ge=0, le=1)
    contract_one_year: int = Field(..., ge=0, le=1)
    contract_two_year: int = Field(..., ge=0, le=1)
    paperless_billing: int = Field(..., ge=0, le=1)
    pay_electronic_check: int = Field(..., ge=0, le=1)
    pay_credit_card: int = Field(..., ge=0, le=1)
    pay_bank_transfer: int = Field(..., ge=0, le=1)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/predict")
def predict(features: CustomerFeatures):
    df = pd.DataFrame([features.model_dump()])
    prob = float(model.predict_proba(df)[0][1])
    prediction = int(prob >= 0.489)
    return {"churn_probability": round(prob, 4), "churn_prediction": prediction}