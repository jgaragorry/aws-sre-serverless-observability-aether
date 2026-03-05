output "lambda_arn" {
  description = "ARN de la Lambda"
  value       = aws_lambda_function.this.arn
}

output "lambda_function_name" {
  description = "Nombre de la función para el API Gateway"
  value       = aws_lambda_function.this.function_name
}
