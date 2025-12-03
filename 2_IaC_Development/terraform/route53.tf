# ------------------------------------------------------------------------------
# Route 53 Hosted Zone
#
# These hosted zones are created for the domain name:
# - allianz-assignment.com
# - api.allianz-assignment.com
# - allianz-assignment.com
#
# ------------------------------------------------------------------------------
resource "aws_route53_zone" "domain_hosted_zone" {
  name  = var.domain_name
}

resource "aws_route53_record" "api_record" {
  zone_id = aws_route53_zone.domain_hosted_zone.zone_id
  name    = var.api_domain_name
  type    = "A"

  alias {
    name                   = aws_lb.app_alb.dns_name
    zone_id                = aws_lb.app_alb.zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "auth_record" {
  zone_id = aws_route53_zone.domain_hosted_zone.zone_id
  name    = var.auth_domain_name
  type    = "A"

  alias {
    name                   = aws_lb.app_alb.dns_name
    zone_id                = aws_lb.app_alb.zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "frontend_record" {
  zone_id = aws_route53_zone.domain_hosted_zone.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.frontend_app_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.frontend_app_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}


# ------------------------------------------------------------------------------
# Route 53 Record - ACM Certificate Validation
#
# Creates the DNS validation record required by AWS Certificate Manager (ACM)
# to prove domain ownership for the issued SSL/TLS certificate.
# ------------------------------------------------------------------------------
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.domain_cert.domain_validation_options :
    dvo.domain_name => {
      name    = dvo.resource_record_name
      type    = dvo.resource_record_type
      record  = dvo.resource_record_value
    }
  }

  zone_id = aws_route53_zone.domain_hosted_zone.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60

  records = [each.value.record]
}

resource "aws_route53_record" "caa_amazon" {
  zone_id = aws_route53_zone.domain_hosted_zone.zone_id
  name    = var.domain_name
  type    = "CAA"
  ttl     = 300

  records = [
    "0 issue \"amazon.com\""
  ]
}
