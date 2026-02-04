# Automation Module Outputs

output "security_response_lambda_arn" {
  description = "Security response Lambda function ARN"
  value       = aws_lambda_function.security_response.arn
}

output "security_response_lambda_name" {
  description = "Security response Lambda function name"
  value       = aws_lambda_function.security_response.function_name
}

output "incident_response_document_name" {
  description = "SSM incident response document name"
  value       = aws_ssm_document.incident_response.name
}