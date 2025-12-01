# Bucket para guardar artefactos
resource "aws_s3_bucket" "mlops_data" {
  bucket = "${local.proyecto}-${local.environment}-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "mlops-data"
    Environment = local.environment
    Proyecto    = local.proyecto
  }

  force_destroy = true
}

#versioning
resource "aws_s3_bucket_versioning" "mlops_data_versioning" {
  bucket = aws_s3_bucket.mlops_data.id

  versioning_configuration {
    status = "Enabled"
  }
}

#encriptar bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "mlops_encryption" {
  bucket = aws_s3_bucket.mlops_data.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.mlops_key.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

#Notificación para cada vez que se suba un *csv al s3
resource "aws_s3_bucket_notification" "mlops_notifications" {
  bucket = aws_s3_bucket.mlops_data.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.lambda_function.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "datasets/" # solo archivos bajo esta carpeta
    filter_suffix       = ".csv"      # por tipo de archivo
  }

  depends_on = [
    aws_lambda_permission.allow_s3_invoke
  ]
}

#Dataset de entrenamiento
resource "aws_s3_object" "train_dataset" {
  bucket      = aws_s3_bucket.mlops_data.id
  key         = "datasets/train.csv" # ruta dentro del bucket
  source      = "${path.module}/data/train.csv"
  source_hash = filemd5("${path.module}/data/train.csv")

  server_side_encryption = "aws:kms"
  kms_key_id             = aws_kms_key.mlops_key.arn

  content_type = "text/csv"
}

#sufijo aleatorio
resource "random_id" "bucket_suffix" {
  byte_length = 3
}