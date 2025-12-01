import json
import urllib.parse
import boto3

s3_client = boto3.client("s3")


def handler(event, context):
    print("Event received:")
    print(json.dumps(event))

    # Los eventos de S3 vienen en event["Records"]
    try:
        record = event["Records"][0]
        bucket_name = record["s3"]["bucket"]["name"]
        object_key = record["s3"]["object"]["key"]

        # A veces la key viene URL-encoded
        object_key = urllib.parse.unquote_plus(object_key)

        print(f"New object in S3 -> bucket: {bucket_name}, key: {object_key}")

        # Descargamos el archivo (ej: CSV) en /tmp
        local_path = f"/tmp/{object_key.split('/')[-1]}"
        s3_client.download_file(bucket_name, object_key, local_path)

        print(f"File downloaded to {local_path}")

        # 👉 Aquí es donde más adelante meterás tu lógica:
        # - Leer el CSV
        # - Entrenar modelo (si es algo pequeño)
        # - Enviar métricas a MLflow
        # - Guardar artefactos, etc.
        #
        # Por ahora solo lo dejamos como placeholder:
        print("TODO: implement training / preprocessing logic here")

        return {
            "statusCode": 200,
            "body": json.dumps({
                "message": "Lambda executed successfully!",
                "bucket": bucket_name,
                "key": object_key,
            }),
        }

    except Exception as e:
        print(f"Error processing event: {e}")
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)}),
        }