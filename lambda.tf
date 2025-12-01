#Rol de lambda
resource "aws_iam_role" "lambda_role" {
  name               = "${local.proyecto}-${local.environment}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Name        = "Lambda Role"
    Environment = local.environment
  }
}

# Política de confianza
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Policy personalizada desde template
resource "aws_iam_policy" "lambda_policy" {
  name = "${local.proyecto}-${local.environment}-lambda-policy"
  policy = templatefile("${path.module}/policies/lambda_policy.json", {
    s3_bucket_arn = aws_s3_bucket.mlops_data.arn
    kms_key_arn   = aws_kms_key.mlops_key.arn
  })
}

# Attach policy al role
resource "aws_iam_role_policy_attachment" "lambda_attach_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}


data "archive_file" "lambda_package" {
  type        = "zip"
  source_file = "${path.module}/scripts/lambda_handler.py"
  output_path = "${path.module}/scripts/lambda_function.zip"
}

#Función Lambda
resource "aws_lambda_function" "lambda_function" {
  function_name    = "${local.proyecto}-${local.environment}-trainer"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda_handler.handler"
  filename         = data.archive_file.lambda_package.output_path
  source_code_hash = data.archive_file.lambda_package.output_base64sha256

  runtime     = "python3.10"
  timeout     = 30
  memory_size = 256

  environment {
    variables = {
      ENVIRONMENT = local.environment
    }
  }

  tags = {
    Name        = "mlops-lambda"
    Environment = local.environment
    Proyecto    = local.proyecto
  }
}

#Invocación de la función lambda por notificación desde s3
resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_function.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.mlops_data.arn
}