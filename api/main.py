from fastapi import FastAPI
from pydantic import BaseModel
from typing import Any, Dict
import os
import mlflow
import mlflow.pyfunc
import pandas as pd

# Config desde variables de entorno o defaults
MLFLOW_TRACKING_URI = os.environ.get("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000")
MODEL_URI = os.environ.get("MODEL_URI", "models:/mini-mlops-model/Production")

# Configurar MLflow y cargar modelo
mlflow.set_tracking_uri(MLFLOW_TRACKING_URI)
model = mlflow.pyfunc.load_model(MODEL_URI)

app = FastAPI(title="Mini MLOps - FastAPI serving")

# Features que espera el modelo (feature1, feature2)
class Features(BaseModel):
    feature1: float
    feature2: float

@app.get("/health")
def health() -> Dict[str, str]:
    return {"status": "ok"}

@app.post("/predict")
def predict(payload: Features) -> Dict[str, Any]:
    # Convertimos el payload en DataFrame de una fila
    df = pd.DataFrame([payload.dict()])

    # Predicción
    pred = model.predict(df)
    pred_value = pred[0]
    # Si es numpy scalar, lo convertimos a tipo nativo
    if hasattr(pred_value, "item"):
        pred_value = pred_value.item()

    return {
        "input": payload.dict(),
        "prediction": pred_value,
    }