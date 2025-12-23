variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "multi-tenant-saas"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "cognito_domain_prefix" {
  description = "Cognito domain prefix for Hosted UI (must be globally unique)"
  type        = string
  default     = "multi-tenant-saas-app"
}

variable "custom_domain" {
  description = " Custom domain name (e.g., my-projects-aws.site). Leave empty to use CloudFront default domain."
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Project     = "Multi-Tenant-SaaS"
    ManagedBy   = "Terraform"
    Environment = "dev"
  }
}
