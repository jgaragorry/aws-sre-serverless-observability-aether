terraform {
  required_version = ">= 1.5.0"

  # Configuración del Backend Remoto
  # NOTA: Terraform no permite variables en el bloque backend. 
  # Debes poner los nombres reales que generó tu script setup_backend.sh
  backend "s3" {
    bucket         = "tfstate-aether-sre-lab-533267117128"
    key            = "dev/aether-api/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tflock-aether-sre-lab"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # MEJOR PRÁCTICA SRE: Etiquetado Automático Global
  default_tags {
    tags = {
      Project   = var.project_name
      Env       = var.environment
      Owner     = var.owner
      ManagedBy = "Terraform"
    }
  }
}

# Recurso de prueba para validar conectividad
resource "aws_ssm_parameter" "heartbeat" {
  name  = "/${var.project_name}/${var.environment}/heartbeat"
  type  = "String"
  value = "System-Online"
}

module "lambda_api" {
  source       = "../../modules/lambda"
  project_name = var.project_name
  environment  = var.environment
}

module "api_gateway" {
  source               = "../../modules/api_gateway"
  project_name         = var.project_name
  environment          = var.environment
  lambda_function_arn  = module.lambda_api.lambda_arn # Output del módulo lambda
  lambda_function_name = module.lambda_api.lambda_function_name
}

# Nuevo Output para ver la URL en la terminal
output "api_url" {
  value = module.api_gateway.api_endpoint
}
