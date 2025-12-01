#!/bin/bash -xv
set -euo pipefail

echo "Iniciando configuración de MLflow"

# Esta variable viene interpolada desde Terraform
export MLFLOW_BUCKET="${mlflow_bucket}"

yum update -y
pip3 install scikit-learn pandas numpy
yum install -y python3 python3-pip awscli

pip3 install --upgrade pip
pip3 install mlflow boto3

mkdir -p /opt/mlflow
cd /opt/mlflow

export MLFLOW_ARTIFACT_ROOT="s3://${mlflow_bucket}/mlflow-artifacts"
export MLFLOW_BACKEND_STORE_URI="sqlite:///mlflow.db"

echo "Lanzando servidor MLflow en 0.0.0.0:5000"

nohup mlflow server \
  --backend-store-uri "$MLFLOW_BACKEND_STORE_URI" \
  --default-artifact-root "$MLFLOW_ARTIFACT_ROOT" \
  --host 0.0.0.0 \
  --port 5000 > /var/log/mlflow.log 2>&1 &

echo "Configuración de MLflow completada."