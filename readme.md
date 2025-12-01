 Mini MLOps Pipeline en AWS (Terraform + MLflow + FastAPI)

> PoC de arquitectura MLOps end-to-end en AWS: datos en S3, tracking y registry con MLflow en EC2, modelo sklearn entrenado y expuesto vía FastAPI como API REST. Toda la infraestructura se despliega con Terraform.

este repositorio implementa un pipeline MLOps completo en AWS::

- La infraestructura se define con Terraform.
- Los datos y artefactos se almacenan en S3, cifrados con KMS.
- Un servidor de MLflow corre en una instancia EC2 para:
  - tracking de experimentos,
  - registro y versionado de modelos.
- El entrenamiento de un modelo de clasificación (sklearn) se ejecuta en la propia EC2, leyendo el dataset desde S3.
- El modelo registrado se sirve a través de una API FastAPI, expuesta en un endpoint.

El objetivo es mostrar cómo diseñar y desplegar una solución MLOps ligera, segura y de bajo coste, similar a lo que se podría montar en un entorno real, pero optimizada.

## Funcionalidades 

Principales capacidades implementadas:

- Infraestructura como código (Terraform)
  - S3 (datasets + artefactos de MLflow) con cifrado SSE-KMS.
  - KMS Key + alias dedicados al pipeline.
  - EC2 con EBS cifrado, IAM Instance Profile, acceso por Session Manager.
  - Security Group restringido a la IP del desarrollador para puertos 5000 (MLflow) y 8000 (FastAPI).
  - Lambda + trigger s3 como ejemplo de procesamiento event-driven.

- Tracking y registro de modelos (MLflow)
  - Experimento "mini-mlops-pipeline".
  - Logging de parámetros, métricas y artefactos.
  - Registro del modelo "mini-mlops-model" y promoción de versiones a "Production".

## Prerrequisitos

- Terraform ≥ 1.5
- Cuenta de AWS (probado en "us-east-1")
- Credenciales ("aws configure")