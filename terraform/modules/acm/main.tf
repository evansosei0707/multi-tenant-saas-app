# ACM Certificate for CloudFront (must be in us-east-1)
resource "aws_acm_certificate" "cloudfront" {
  provider          = aws.us_east_1
  domain_name       = var.domain_name
  validation_method = "DNS"

  subject_alternative_names = var.subject_alternative_names

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-cloudfront-cert"
    }
  )
}

# ACM Certificate for API Gateway (regional)
resource "aws_acm_certificate" "api_gateway" {
  domain_name       = var.api_domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-api-cert"
    }
  )
}

# Certificate Validation - CloudFront
resource "aws_acm_certificate_validation" "cloudfront" {
  provider        = aws.us_east_1
  certificate_arn = aws_acm_certificate.cloudfront.arn
  
  # Wait for Route 53 validation records to be created
  # This will be populated by Route 53 module
  validation_record_fqdns = [
    for dvo in aws_acm_certificate.cloudfront.domain_validation_options : dvo.resource_record_name
  ]
  
  timeouts {
    create = "10m"
  }
}

# Certificate Validation - API Gateway
resource "aws_acm_certificate_validation" "api_gateway" {
  certificate_arn = aws_acm_certificate.api_gateway.arn
  
  # Wait for Route 53 validation records to be created
  validation_record_fqdns = [
    for dvo in aws_acm_certificate.api_gateway.domain_validation_options : dvo.resource_record_name
  ]
  
  timeouts {
    create = "10m"
  }
}

# Domain Validation Options for Route 53
output "cloudfront_certificate_validation_options" {
  description = "CloudFront certificate domain validation options for Route 53"
  value       = aws_acm_certificate.cloudfront.domain_validation_options
}

output "api_gateway_certificate_validation_options" {
  description = "API Gateway certificate domain validation options for Route 53"
  value       = aws_acm_certificate.api_gateway.domain_validation_options
}
