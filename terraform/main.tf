terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Optional: Configure S3 backend for state management
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "multi-tenant-saas/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-state-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

# Additional provider for ACM certificates (CloudFront requires us-east-1)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = var.common_tags
  }
}

# Local variables for resource naming
locals {
  resource_prefix = "${var.project_name}-${var.environment}"
  
  # Domain configuration
  use_custom_domain = var.custom_domain != ""
  cloudfront_domain = local.use_custom_domain ? var.custom_domain : ""
  api_domain       = local.use_custom_domain ? "api.${var.custom_domain}" : ""
  
  # Cognito callback URLs
  cognito_callback_urls = local.use_custom_domain ? [
    "https://${var.custom_domain}",
    "https://${var.custom_domain}/callback"
  ] : [
    "http://localhost:5173",
    "http://localhost:5173/callback"
  ]
  
  cognito_logout_urls = local.use_custom_domain ? [
    "https://${var.custom_domain}"
  ] : [
    "http://localhost:5173"
  ]
}

# ACM Module - SSL Certificates (conditional)
module "acm" {
  count = local.use_custom_domain ? 1 : 0
  source = "./modules/acm"
  
  providers = {
    aws.us_east_1 = aws.us_east_1
  }
  
  project_name              = var.project_name
  environment               = var.environment
  domain_name               = var.custom_domain
  subject_alternative_names = ["www.${var.custom_domain}"]
  api_domain_name          = local.api_domain
  
  tags = var.common_tags
}

# Route 53 Module - DNS Management (conditional)
module "route53" {
  count  = local.use_custom_domain ? 1 : 0
  source = "./modules/route53"
  
  project_name  = var.project_name
  environment   = var.environment
  domain_name   = var.custom_domain
  
  # CloudFront configuration
  cloudfront_domain_name     = module.cloudfront.domain_name
  cloudfront_hosted_zone_id  = "Z2FDTNDATAQYW2" # Global CloudFront hosted zone
  
  # API Gateway configuration
  api_domain_name           = local.api_domain
  api_regional_domain_name  = module.api_gateway.custom_domain_target
  api_regional_zone_id      = module.api_gateway.custom_domain_hosted_zone_id
  
  # ACM certificate validation
  cloudfront_certificate_validation_options = module.acm[0].cloudfront_certificate_validation_options
  api_certificate_validation_options        = module.acm[0].api_gateway_certificate_validation_options
  
  tags = var.common_tags
  
  depends_on = [module.acm]
}

# Cognito Module - Authentication
module "cognito" {
  source = "./modules/cognito"
  
  project_name  = var.project_name
  environment   = var.environment
  domain_prefix = var.cognito_domain_prefix
  callback_urls = local.cognito_callback_urls
  logout_urls   = local.cognito_logout_urls
  
  tags = var.common_tags
}

# DynamoDB Module - Tenant-Isolated Storage
module "dynamodb" {
  source = "./modules/dynamodb"
  
  project_name = var.project_name
  environment  = var.environment
  
  tags = var.common_tags
}

# Lambda Module - Business Logic
module "lambda" {
  source = "./modules/lambda"
  
  project_name       = var.project_name
  environment        = var.environment
  dynamodb_table_name = module.dynamodb.table_name
  dynamodb_table_arn  = module.dynamodb.table_arn
  
  tags = var.common_tags
}

# CloudFront Module - CDN (depends on S3 for circular dependency resolution)
module "cloudfront" {
  source = "./modules/cloudfront"
  
  project_name    = var.project_name
  environment     = var.environment
  s3_bucket_id    = module.s3_frontend.bucket_id
  s3_bucket_arn   = module.s3_frontend.bucket_arn
  s3_bucket_domain = module.s3_frontend.bucket_regional_domain_name
  
  # Custom domain configuration
  domain_name         = local.cloudfront_domain
  acm_certificate_arn = local.use_custom_domain ? module.acm[0].cloudfront_certificate_arn : ""
  
  tags = var.common_tags
}

# S3 Frontend Module - Static Website Hosting (depends on CloudFront for OAC)
module "s3_frontend" {
  source = "./modules/s3_frontend"
  
  project_name               = var.project_name
  environment                = var.environment
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
  
  tags = var.common_tags
}

# API Gateway Module - Secure API Layer
module "api_gateway" {
  source = "./modules/api_gateway"
  
  project_name          = var.project_name
  environment           = var.environment
  cognito_user_pool_arn = module.cognito.user_pool_arn
  
  # Custom domain configuration
  custom_domain_name       = local.api_domain
  regional_certificate_arn = local.use_custom_domain ? module.acm[0].api_gateway_certificate_arn : ""
  
  # Lambda function configurations
  create_task_function_name     = module.lambda.create_task_function_name
  create_task_invoke_arn        = module.lambda.create_task_invoke_arn
  get_tasks_function_name       = module.lambda.get_tasks_function_name
  get_tasks_invoke_arn          = module.lambda.get_tasks_invoke_arn
  update_task_function_name     = module.lambda.update_task_function_name
  update_task_invoke_arn        = module.lambda.update_task_invoke_arn
  delete_task_function_name     = module.lambda.delete_task_function_name
  delete_task_invoke_arn        = module.lambda.delete_task_invoke_arn
  
  tags = var.common_tags
}
