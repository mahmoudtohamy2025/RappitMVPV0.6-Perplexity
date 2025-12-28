variable "hosted_zone_name" {
  description = "Name of the Route 53 Hosted Zone (e.g., rappit.com)"
  type        = string
  default     = "rappit.com"
}

# Look up the Hosted Zone
data "aws_route53_zone" "main" {
  name         = var.hosted_zone_name
  private_zone = false
}

# Create Alias Record for ALB
resource "aws_route53_record" "staging" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name # staging.rappit.com (defined in variables.tf)
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = true
  }
}
