# Churn Prediction MLOps Project

Промежуточный проект: прогнозирование оттока клиентов (Customer Churn) для телеком-компании.

## Бизнес-задача
Телеком-оператор теряет клиентов. Нужно заранее выявлять клиентов с высокой вероятностью ухода, чтобы предлагать удерживающие меры (скидки, смена тарифа).

## Целевые метрики
- **Precision ≥ 0.70** — не беспокоить лояльных клиентов
- **Recall ≥ 0.65** — выявить большинство потенциальных оттоков
- **Время инференса < 100 мс** на одного клиента
- **Интерпретируемость** — модель объясняет предсказания (важность признаков)

Подробнее о требованиях, гипотезах и плане A/B-теста — в [`docs/requirements.md`](docs/requirements.md).

## Архитектура
![Architecture](docs/architecture.png)

Компоненты:
- **PostgreSQL** — слои данных: `raw` → `cleaned` → `enriched` → `features`
- **ETL pipeline** — `src/etl_pipeline.py` + SQL-скрипты в `sql/`
- **ML-эксперименты** — ноутбуки `notebooks/01–04`
- **Финальная модель** — `models/churn_rf_model.joblib`
- **FastAPI** — `api/main.py`, эндпоинты `/health`, `/predict`
- **Docker Compose** — `db` (PostgreSQL) + `api` (FastAPI)

## Данные
Датасет: [Telco Customer Churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) (7043 строки, 21 колонка).
CSV-файл кладётся в `data/raw/telco_churn.csv`.

## Запуск

### 1. Переменные окружения
bash
cp .env.example .env

### 2. ETL: загрузка данных в PostgreSQL
bash
docker compose up -d db
python3 src/etl_pipeline.py
Скрипт создаёт схемы raw, cleaned, enriched, features, загружает CSV в raw, применяет sql/schema.sql и sql/layers.sql, печатает проверочные запросы из sql/queries.sql.

### 3. Локальный запуск API
bash
uvicorn api.main:app --port 8000
Swagger UI: http://localhost:8000/docs
Проверка: http://localhost:8000/health

### 4. Docker Compose (полный запуск)
bash
docker compose build --no-cache api
docker compose up
### 5. Тесты и покрытие
bash
python -m pytest tests/ --cov=api --cov-report=term-missing
Покрытие api/main.py — 100%, 3 теста проходят.

Результаты моделей
Модель	Accuracy	Precision	Recall	F1	ROC-AUC
LogisticRegression	0.7551	0.5258	0.7914	0.6318	0.8490
RandomForest	0.7573	0.5287	0.7888	0.6330	0.8435
XGBoost	0.7445	0.5117	0.8182	0.6296	0.8437
LightGBM	0.7587	0.5312	0.7727	0.6296	0.8490
Финальная модель: RandomForest, порог классификации 0.489 (подобран по максимальному F1).
Метрики: Accuracy 0.7708, Precision 0.5477, Recall 0.7834, F1 0.6447, ROC-AUC 0.8449.

Топ-признаки (feature importance): tenure, TotalCharges, contract_two_year, MonthlyCharges, AvgMonthlySpend, internet_fiber.

Ограничение
На исходных признаках не удаётся одновременно достичь Precision ≥ 0.70 и Recall ≥ 0.65. При подъёме порога для Precision = 0.70 Recall падает до ~0.003. Это ограничение текущего набора признаков и требует обогащения (например, поведенческими данными из CRM) либо пересмотра бизнес-требований.

Структура проекта
text
churn-prediction-mlops/
├── api/main.py                 # FastAPI-сервис
├── data/
│   ├── raw/telco_churn.csv
│   └── processed/
├── docs/
│   ├── requirements.md         # Блок 1: требования, гипотезы, A/B-план
│   ├── architecture.png        # Архитектурная диаграмма
│   ├── report.pdf              # Итоговый отчет
│   └── presentation.pdf        # Презентация
├── models/
│   ├── churn_rf_model.joblib
│   └── model_versions.txt
├── notebooks/
│   ├── 01_data_preparation.ipynb
│   ├── 02_baseline_model.ipynb
│   ├── 03_model_experiments.ipynb
│   └── 04_final_model.ipynb
├── sql/
│   ├── schema.sql
│   ├── layers.sql
│   └── queries.sql
├── src/etl_pipeline.py
├── tests/test_api.py
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
└── README.md
Используемые технологии
Python 3.12, PyTorch не использовался (только классический ML)

pandas, numpy, scikit-learn 1.9.1, xgboost, lightgbm, joblib

SQLAlchemy, psycopg2, PostgreSQL 15

FastAPI, Pydantic, uvicorn

pytest, pytest-cov, httpx

Docker, Docker Compose

Отчет и презентация
docs/report.pdf — итоговый отчет (5–15 страниц)

docs/presentation.pdf — презентация (10–15 слайдов)