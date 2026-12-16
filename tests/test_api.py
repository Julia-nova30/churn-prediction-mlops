from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"

def test_predict():
    payload = {
        "tenure": 2,
        "MonthlyCharges": 70.35,
        "TotalCharges": 140.7,
        "AvgMonthlySpend": 70.35,
        "NumServices": 3,
        "is_male": 1,
        "SeniorCitizen": 0,
        "has_partner": 0,
        "has_dependents": 0,
        "has_phone": 1,
        "has_multiple_lines": 0,
        "internet_fiber": 1,
        "internet_dsl": 0,
        "has_online_security": 0,
        "has_online_backup": 0,
        "has_device_protection": 0,
        "has_tech_support": 0,
        "has_streaming_tv": 0,
        "has_streaming_movies": 0,
        "contract_one_year": 0,
        "contract_two_year": 0,
        "paperless_billing": 1,
        "pay_electronic_check": 1,
        "pay_credit_card": 0,
        "pay_bank_transfer": 0
    }
    r = client.post("/predict", json=payload)
    assert r.status_code == 200
    body = r.json()
    assert 0 <= body["churn_probability"] <= 1
    assert body["churn_prediction"] in [0, 1]

def test_predict_validation():
    payload = {"tenure": -1}
    r = client.post("/predict", json=payload)
    assert r.status_code == 422