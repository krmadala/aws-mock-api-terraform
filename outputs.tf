output "api_id" {
  description = "API Gateway REST API ID"
  value       = aws_api_gateway_rest_api.mock.id
}

output "api_base_url" {
  description = "Base URL for the mock API"
  value       = aws_api_gateway_stage.mock.invoke_url
}

output "endpoint_health" {
  description = "Health check endpoint"
  value       = "${aws_api_gateway_stage.mock.invoke_url}/health"
}

output "endpoint_users" {
  description = "Users list endpoint"
  value       = "${aws_api_gateway_stage.mock.invoke_url}/users"
}

output "endpoint_user_by_id" {
  description = "Single user endpoint (replace {userId} with a number)"
  value       = "${aws_api_gateway_stage.mock.invoke_url}/users/{userId}"
}

output "api_key_id" {
  description = "API key ID — retrieve the value with: aws apigateway get-api-key --api-key <id> --include-value"
  value       = aws_api_gateway_api_key.mock.id
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for API access logs"
  value       = aws_cloudwatch_log_group.api_gw.name
}

