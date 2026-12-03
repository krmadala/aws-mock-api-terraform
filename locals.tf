locals {
  openapi_body = templatefile("${path.module}/openapi.yaml", {
    api_name = "${var.project_name}-${var.environment}"
  })
}
