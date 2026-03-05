variable "aws_region" {
  description = "Región de AWS para el despliegue"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto para nomenclatura"
  type        = string
}

variable "environment" {
  description = "Entorno de ejecución (dev/prod/stg)"
  type        = string
}

variable "owner" {
  description = "Responsable técnico del recurso"
  type        = string
}
