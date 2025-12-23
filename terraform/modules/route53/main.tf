# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = var.domain_name
  
  comment = "Managed by Terraform for ${var.project_name}"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-hosted-zone"
    }
  )
}

# ACM Certificate Validation Records (CloudFront)
resource "aws_route53_record" "cloudfront_cert_validation" {
  for_each = var.cloudfront_certificate_validation_options != null ? {
    for dvo in var.cloudfront_certificate_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.main.zone_id
}

# ACM Certificate Validation Records (API Gateway)
resource "aws_route53_record" "api_cert_validation" {
  for_each = var.api_certificate_validation_options != null ? {
    for dvo in var.api_certificate_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.main.zone_id
}

# CloudFront Distribution - ALIAS Record (Apex Domain)
resource "aws_route53_record" "cloudfront" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = var.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}

# API Gateway Custom Domain - ALIAS Record (Subdomain)
resource "aws_route53_record" "api_gateway" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.api_domain_name
  type    = "A"

  alias {
    name                   = var.api_regional_domain_name
    zone_id                = var.api_regional_zone_id
    evaluate_target_health = true
  }
}
