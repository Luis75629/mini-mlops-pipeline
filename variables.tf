variable "aws_region" {
  description = "La región donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "AMI ID para la instancia EC2. Usualmente Amazon Linux 2 o Ubuntu para MLflow"
  type        = string
  default     = "ami-0c02fb55956c7d316" # Amazon Linux 2 
}

variable "instance_type" {
  description = "Tipo de instancia EC2 para el servidor MLflow"
  type        = string
  default     = "t3.micro"
}


locals {
  environment = "dev"
  proyecto    = "aws-pipeline"
  ips         = "7.xxx.xx.xx/32"
}