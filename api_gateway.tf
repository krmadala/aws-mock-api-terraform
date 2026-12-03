# -------------------------------------------------------
# REST API (defined by openapi.yaml)
# -------------------------------------------------------
resource "aws_api_gateway_rest_api" "mock" {
  name        = "${var.project_name}-${var.environment}"
  description = "Mock API with static responses via API Gateway"
  body        = local.openapi_body

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

# -------------------------------------------------------
# Deployment & Stage
# -------------------------------------------------------
resource "aws_api_gateway_deployment" "mock" {
  rest_api_id = aws_api_gateway_rest_api.mock.id

  triggers = {
    redeployment = sha1(local.openapi_body)
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [null_resource.enforce_api_key]
}

# Patch api_key_required = true on every method after OpenAPI import
# because the OpenAPI security scheme alone does not set the flag reliably
resource "null_resource" "enforce_api_key" {
  triggers = {
    api_id       = aws_api_gateway_rest_api.mock.id
    openapi_hash = sha1(local.openapi_body)
  }

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = <<-EOT
      $apiId = "${aws_api_gateway_rest_api.mock.id}"
      $region = "${var.aws_region}"

      $resources = aws apigateway get-resources `
        --rest-api-id $apiId `
        --region $region `
        --query 'items[*].{id:id,path:path,methods:keys(resourceMethods)}' `
        --output json | ConvertFrom-Json

      foreach ($res in $resources) {
        if ($null -eq $res.methods) { continue }
        foreach ($method in $res.methods) {
          if ($method -eq "OPTIONS") { continue }
          if ($res.path -eq "/health") { continue }
          Write-Host "Enforcing api_key_required on $method $($res.path)"
          aws apigateway update-method `
            --rest-api-id $apiId `
            --resource-id $res.id `
            --http-method $method `
            --patch-operations op=replace,path=/apiKeyRequired,value=true `
            --region $region | Out-Null
        }
      }
    EOT
  }
}

resource "aws_api_gateway_stage" "mock" {
  rest_api_id   = aws_api_gateway_rest_api.mock.id
  deployment_id = aws_api_gateway_deployment.mock.id
  stage_name    = var.api_stage_name

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      sourceIp       = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      resourcePath   = "$context.resourcePath"
      status         = "$context.status"
      responseLength = "$context.responseLength"
    })
  }

  xray_tracing_enabled = true

  depends_on = [aws_api_gateway_account.mock]
}

resource "aws_api_gateway_method_settings" "mock" {
  rest_api_id = aws_api_gateway_rest_api.mock.id
  stage_name  = aws_api_gateway_stage.mock.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled        = true
    logging_level          = "INFO"
    throttling_rate_limit  = var.throttle_rate_limit
    throttling_burst_limit = var.throttle_burst_limit
  }
}
