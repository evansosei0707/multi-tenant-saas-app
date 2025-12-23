output "api_id" {
  description = "API Gateway REST API ID"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_arn" {
  description = "API Gateway REST API ARN"
  value       = aws_api_gateway_rest_api.main.arn
}

output "api_url" {
  description = "API Gateway invoke URL"
  value       = var.custom_domain_name != "" ? "https://${var.custom_domain_name}" : "${aws_api_gateway_stage.main.invoke_url}"
}

output "stage_name" {
  description = "API Gateway stage name"
  value       = aws_api_gateway_stage.main.stage_name
}

output "custom_domain_target" {
  description = "Regional domain name for DNS CNAME record"
  value       = var.custom_domain_name != "" ? aws_api_gateway_domain_name.custom[0].regional_domain_name : null
}

output "custom_domain_hosted_zone_id" {
  description = "Hosted zone ID for DNS alias record"
  value       = var.custom_domain_name != "" ? aws_api_gateway_domain_name.custom[0].regional_zone_id : null
}
