#Instancia para alojar ML flow y versional modelos
resource "aws_instance" "mlflow_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  iam_instance_profile   = aws_iam_instance_profile.ec2_instance_profile.name
  vpc_security_group_ids = [aws_security_group.mlflow_sg.id]

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
    kms_key_id  = aws_kms_key.mlops_key.arn
  }

  user_data = templatefile("${path.module}/scripts/install_pipeline.sh", {
    mlflow_bucket = aws_s3_bucket.mlops_data.bucket
  })

  tags = {
    Name        = "${local.proyecto}-${local.environment}-mlflow"
    Environment = local.environment
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "${local.proyecto}-${local.environment}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name        = "EC2 Role for MLOps"
    Environment = local.environment
  }
}

# Política de confianza (para que EC2 asuma el rol)
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

#politica de del rol ec2
resource "aws_iam_policy" "ec2_custom_policy" {
  name = "${local.proyecto}-ec2-policy"
  policy = templatefile("${path.module}/policies/ec2_policy.json", {
    s3_bucket_arn = aws_s3_bucket.mlops_data.arn
    kms_key_arn   = aws_kms_key.mlops_key.arn
  })
}

# Adjuntar la policy al rol EC2
resource "aws_iam_role_policy_attachment" "attach_ec2_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_custom_policy.arn
}

# Adjuntar permisos de Session Manager al rol de EC2
resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Security Group para MLflow
resource "aws_security_group" "mlflow_sg" {
  name        = "${local.proyecto}-${local.environment}-mlflow-sg"
  description = "Security group para servidor MLflow"

  ingress {
    description = "MLflow UI desde local"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = [local.ips]
  }

  ingress {
    description = "FastAPI desde local"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = [local.ips]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "mlflow-sg"
    Environment = local.environment
    Proyecto    = local.proyecto
  }
}


# Instance Profile para usar el Role
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${local.proyecto}-${local.environment}-ec2-instance-profile"
  role = aws_iam_role.ec2_role.name
}