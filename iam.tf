resource "aws_iam_role" "api_gw_cloudwatch" {
  name = "${var.project_name}-${var.environment}-apigw-cw-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "apigateway.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "api_gw_cloudwatch" {
  role       = aws_iam_role.api_gw_cloudwatch.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
}

# Sets the CloudWatch role ARN at the account level — required before logging works
resource "aws_api_gateway_account" "mock" {
  cloudwatch_role_arn = aws_iam_role.api_gw_cloudwatch.arn
}
