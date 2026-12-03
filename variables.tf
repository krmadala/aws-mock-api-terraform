variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "mock-api"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "aws_profile" {
  description = "AWS CLI profile name (SSO or static)"
  type        = string
  default     = "default"
}

variable "api_stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "v1"
}

variable "throttle_rate_limit" {
  description = "Steady-state requests per second allowed"
  type        = number
  default     = 10
}

variable "throttle_burst_limit" {
  description = "Maximum concurrent requests (burst)"
  type        = number
  default     = 20
}

variable "quota_limit" {
  description = "Maximum requests per quota period"
  type        = number
  default     = 10
}

variable "quota_period" {
  description = "Quota period: DAY, WEEK, or MONTH"
  type        = string
  default     = "DAY"
}
