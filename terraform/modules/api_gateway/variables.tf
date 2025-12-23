variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN for authorizer"
  type        = string
}

variable "stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "prod"
}

variable "custom_domain_name" {
  description = "Custom domain name for API Gateway (e.g., api.my-projects-aws.site)"
  type        = string
  default     = ""
}

variable "regional_certificate_arn" {
  description = "Regional ACM certificate ARN for custom domain"
  type        = string
  default     = ""
}

# Lambda function names
variable "create_task_function_name" {
  description = "Create Task Lambda function name"
  type        = string
}

variable "get_tasks_function_name" {
  description = "Get Tasks Lambda function name"
  type        = string
}

variable "update_task_function_name" {
  description = "Update Task Lambda function name"
  type        = string
}

variable "delete_task_function_name" {
  description = "Delete Task Lambda function name"
  type        = string
}

# Lambda invoke ARNs
variable "create_task_invoke_arn" {
  description = "Create Task Lambda invoke ARN"
  type        = string
}

variable "get_tasks_invoke_arn" {
  description = "Get Tasks Lambda invoke ARN"
  type        = string
}

variable "update_task_invoke_arn" {
  description = "Update Task Lambda invoke ARN"
  type        = string
}

variable "delete_task_invoke_arn" {
  description = "Delete Task Lambda invoke ARN"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
