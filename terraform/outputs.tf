# Cognito Outputs
output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN"
  value       = module.cognito.user_pool_arn
}

output "cognito_client_id" {
  description = "Cognito App Client ID"
  value       = module.cognito.client_id
  sensitive   = true
}

output "cognito_domain" {
  description = "Cognito Hosted UI Domain"
  value       = module.cognito.domain
}

# DynamoDB Outputs
output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = module.dynamodb.table_name
}

# API Gateway Outputs
output "api_gateway_url" {
  description = "API Gateway endpoint URL"
  value       = module.api_gateway.api_url
}

output "api_gateway_id" {
  description = "API Gateway REST API ID"
  value       = module.api_gateway.api_id
}

output "api_custom_domain_target" {
  description = "API Gateway custom domain regional endpoint (for CNAME)"
  value       = module.api_gateway.custom_domain_target
}

# S3 Frontend Outputs
output "s3_bucket_name" {
  description = "S3 bucket name for frontend"
  value       = module.s3_frontend.bucket_name
}

# CloudFront Outputs
output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.cloudfront.distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.cloudfront.domain_name
}

# Application URL
output "application_url" {
  description = "Main application URL"
  value       = module.cloudfront.website_url
}

# Route 53 Outputs (only if custom domain is used)
output "route53_name_servers" {
  description = "Route 53 nameservers - UPDATE THESE IN NAMECHEAP"
  value       = local.use_custom_domain ? module.route53[0].name_servers : []
}

output "route53_zone_id" {
  description = "Route 53 hosted zone ID"
  value       = local.use_custom_domain ? module.route53[0].zone_id : ""
}

# Post-Deployment Instructions
output "next_steps" {
  description = "Post-deployment configuration steps"
  value       = <<-EOT
  
  ========================================
  🎉 Infrastructure Deployed Successfully!
  ========================================
  
  ${local.use_custom_domain ? "⚠️  CRITICAL: Update Nameservers in Namecheap" : ""}
  
  ${local.use_custom_domain ? "📋 Step 1: Delegate DNS to AWS Route 53\n\n  In Namecheap:\n  1. Go to Domain List → Manage → ${var.custom_domain}\n  2. Find 'Nameservers' section\n  3. Select 'Custom DNS'\n  4. Add these 4 nameservers:\n     ${join("\n     ", module.route53[0].name_servers)}\n  5. Save changes\n\n  ⏱️  DNS propagation: 24-48 hours (usually faster)\n  ✅ ACM certificates will auto-validate via Route 53\n  ✅ All DNS records managed in AWS Route 53\n" : ""}
  📋 Step ${local.use_custom_domain ? "2" : "1"}: Create Test Users
  
  aws cognito-idp admin-create-user \
    --user-pool-id ${module.cognito.user_pool_id} \
    --username tenantA@example.com \
    --user-attributes Name=email,Value=tenantA@example.com \
                       Name=custom:tenant_id,Value=company_A \
                       Name=custom:role,Value=admin \
    --temporary-password TempPassword123!
  
  📋 Step ${local.use_custom_domain ? "3" : "2"}: Deploy Frontend
  
  cd frontend
  npm run build
  aws s3 sync dist/ s3://${module.s3_frontend.bucket_name}/
  aws cloudfront create-invalidation --distribution-id ${module.cloudfront.distribution_id} --paths "/*"
  
  🌐 Application URL: ${module.cloudfront.website_url}
  ${local.use_custom_domain ? "   API URL: https://api.${var.custom_domain}" : "   API URL: ${module.api_gateway.api_url}"}
  
  ========================================
  EOT
}
