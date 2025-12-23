output "zone_id" {
  description = "Route 53 hosted zone ID"
  value       = aws_route53_zone.main.zone_id
}

output "zone_arn" {
  description = "Route 53 hosted zone ARN"
  value       = aws_route53_zone.main.arn
}

output "name_servers" {
  description = "Route 53 name servers - ADD THESE TO NAMECHEAP"  
  value       = aws_route53_zone.main.name_servers
}

output "cloudfront_record_name" {
  description = "CloudFront DNS record name"
  value       = aws_route53_record.cloudfront.name
}

output "api_record_name" {
  description = "API Gateway DNS record name"
  value       = aws_route53_record.api_gateway.name
}
