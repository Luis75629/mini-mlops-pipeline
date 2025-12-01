import os
import io
import json
import boto3
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score
import mlflow
import mlflow.sklearn


def load_csv_from_s3(bucket: str, key: str) -> pd.DataFrame:
    s3 = boto3.client("s3")
    obj = s3.get_object(Bucket=bucket, Key=key)
    return pd.read_csv(io.BytesIO(obj["Body"].read()))


def main():
    # Configuración desde variables de entorno
    s3_bucket = os.environ.get("TRAINING_DATA_BUCKET")
    s3_key = os.environ.get("TRAINING_DATA_KEY", "datasets/train.csv")
    tracking_uri = os.environ.get("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000")
    experiment_name = os.environ.get("MLFLOW_EXPERIMENT_NAME", "mini-mlops-pipeline")

    if not s3_bucket:
        raise ValueError("TRAINING_DATA_BUCKET no está definido en las variables de entorno")

    print(f"Usando S3 bucket={s3_bucket}, key={s3_key}")
    print(f"MLflow tracking URI: {tracking_uri}")

    #Configurar MLflow
    mlflow.set_tracking_uri(tracking_uri)
    mlflow.set_experiment(experiment_name)

    #Cargar datos
    df = load_csv_from_s3(s3_bucket, s3_key)

    if "target" not in df.columns:
        raise ValueError("El dataset debe contener una columna 'target' como variable objetivo.")

    X = df.drop(columns=["target"])
    y = df["target"]

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )

    #Definir modelo y parámetros
    n_estimators = int(os.environ.get("N_ESTIMATORS", "100"))
    max_depth = int(os.environ.get("MAX_DEPTH", "5"))

    model = RandomForestClassifier(
        n_estimators=n_estimators,
        max_depth=max_depth,
        random_state=42,
        n_jobs=-1,
    )

    #Entrenar y loggear con MLflow
    with mlflow.start_run():
        #Log de parámetros
        mlflow.log_param("model_type", "RandomForestClassifier")
        mlflow.log_param("n_estimators", n_estimators)
        mlflow.log_param("max_depth", max_depth)

        model.fit(X_train, y_train)
        y_pred = model.predict(X_test)

        acc = accuracy_score(y_test, y_pred)
        mlflow.log_metric("accuracy", acc)

        print(f"Accuracy: {acc:.4f}")

        #Log del modelo como artefacto y además en el registry
        mlflow.sklearn.log_model(
            sk_model=model,
            artifact_path="model",
            registered_model_name="mini-mlops-model",
        )

        print("Modelo registrado en MLflow.")

    print("Entrenamiento completado.")


if __name__ == "__main__":
    main()
