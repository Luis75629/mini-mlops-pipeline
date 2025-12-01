
data "aws_caller_identity" "current" {}

resource "aws_kms_key" "mlops_key" {
  description             = "KMS key para MLOps pipeline"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy = templatefile("${path.module}/policies/kms_policy.json", {
    account_id      = data.aws_caller_identity.current.account_id
    region          = var.aws_region
    ec2_role_arn    = aws_iam_role.ec2_role.arn
    lambda_role_arn = aws_iam_role.lambda_role.arn
  })

  tags = {
    Name        = "mlops-key"
    Environment = local.environment
    Proyecto    = local.proyecto
  }
}

resource "aws_kms_alias" "mlops_key_alias" {
  name          = "alias/${local.proyecto}-${local.environment}-key"
  target_key_id = aws_kms_key.mlops_key.key_id
}