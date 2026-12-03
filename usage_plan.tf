# -------------------------------------------------------
# API Key  (attach to requests via x-api-key header)
# -------------------------------------------------------
resource "aws_api_gateway_api_key" "mock" {
  name    = "${var.project_name}-${var.environment}-key"
  enabled = true
}

# -------------------------------------------------------
# Usage Plan  (rate limit + quota enforced per API key)
# -------------------------------------------------------
resource "aws_api_gateway_usage_plan" "mock" {
  name        = "${var.project_name}-${var.environment}-plan"
  description = "Rate limiting and quota for the mock API"

  api_stages {
    api_id = aws_api_gateway_rest_api.mock.id
    stage  = aws_api_gateway_stage.mock.stage_name
  }

  # Requests per second (steady state) and burst
  throttle_settings {
    rate_limit  = var.throttle_rate_limit
    burst_limit = var.throttle_burst_limit
  }

  # Hard cap per day/week/month
  quota_settings {
    limit  = var.quota_limit
    period = var.quota_period
  }
}

# Bind the key to the plan
resource "aws_api_gateway_usage_plan_key" "mock" {
  key_id        = aws_api_gateway_api_key.mock.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.mock.id
}
