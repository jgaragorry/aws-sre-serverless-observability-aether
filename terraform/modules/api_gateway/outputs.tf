output "api_endpoint" {
  description = "URL base para invocar nuestra API"
  value       = aws_apigatewayv2_api.this.api_endpoint
}
