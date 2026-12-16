# Churn Prediction MLOps Project

## Бизнес-задача
Прогнозирование оттока клиентов телеком-компании (Telco Customer Churn).

## Целевые метрики
- Precision ≥ 0.70
- Recall ≥ 0.65
- Время инференса < 100ms

## Архитектура
![Architecture](docs/architecture.png)

Компоненты:
- **PostgreSQL** — слои данных (raw → cleaned → enriched → features)
- **ETL pipeline** (`src/etl_pipeline.py`)
- **ML-модели** (LogisticRegression, RandomForest, XGBoost, LightGBM)
- **FastAPI** (`api/main.py`) — сервис предсказаний
- **Docker Compose** — PostgreSQL + API

## Данные
Датасет: Telco Customer Churn (7043 строки, 21 колонка).
Скачать: [Kaggle](https://www.kaggle.com/datasets/blastchar/telco-customer-churn).

## Установка и запуск

### 1. ETL (загрузка данных в PostgreSQL)
```bash
docker compose up -d db
python3 src/etl_pipeline.py