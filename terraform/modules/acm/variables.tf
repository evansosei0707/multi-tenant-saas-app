variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "domain_name" {
  description = "Primary domain name for CloudFront (e.g., my-projects-aws.site)"
  type        = string
}

variable "subject_alternative_names" {
  description = "Additional domain names for CloudFront certificate (e.g., www.my-projects-aws.site)"
  type        = list(string)
  default     = []
}

variable "api_domain_name" {
  description = "API subdomain name (e.g., api.my-projects-aws.site)"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
