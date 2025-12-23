output "cloudfront_certificate_arn" {
  description = "ARN of the validated CloudFront ACM certificate"
  value       = aws_acm_certificate_validation.cloudfront.certificate_arn
}

output "api_gateway_certificate_arn" {
  description = "ARN of the validated API Gateway ACM certificate"
  value       = aws_acm_certificate_validation.api_gateway.certificate_arn
}

output "cloudfront_certificate_status" {
  description = "Status of the CloudFront certificate"
  value       = aws_acm_certificate.cloudfront.status
}

output "api_gateway_certificate_status" {
  description = "Status of the API Gateway certificate"
  value       = aws_acm_certificate.api_gateway.status
}
