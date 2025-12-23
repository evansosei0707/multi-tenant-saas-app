variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "domain_name" {
  description = "Primary domain name (e.g., my-projects-aws.site)"
  type        = string
}

variable "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  type        = string
}

variable "cloudfront_hosted_zone_id" {
  description = "CloudFront hosted zone ID (always Z2FDTNDATAQYW2)"
  type        = string
  default     = "Z2FDTNDATAQYW2"
}

variable "api_domain_name" {
  description = "API Gateway custom domain name (e.g., api.my-projects-aws.site)"
  type        = string
  default     = ""
}

variable "api_regional_domain_name" {
  description = "API Gateway regional domain name"
  type        = string
  default     = ""
}

variable "api_regional_zone_id" {
  description = "API Gateway regional hosted zone ID"
  type        = string
  default     = ""
}

variable "cloudfront_certificate_validation_options" {
  description = "CloudFront ACM certificate domain validation options"
  type = set(object({
    domain_name           = string
    resource_record_name  = string
    resource_record_type  = string
    resource_record_value = string
  }))
  default = null
}

variable "api_certificate_validation_options" {
  description = "API Gateway ACM certificate domain validation options"
  type = set(object({
    domain_name           = string
    resource_record_name  = string
    resource_record_type  = string
    resource_record_value = string
  }))
  default = null
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
