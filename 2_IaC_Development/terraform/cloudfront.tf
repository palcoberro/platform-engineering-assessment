resource "aws_cloudfront_distribution" "frontend_app_distribution" {
  origin {
    domain_name              = aws_s3_bucket.cloudfront_origin_bucket.bucket_regional_domain_name
    origin_id                = "S3-allianz-frontend-code"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend_app_oac.id
  }

  enabled             = true
  is_ipv6_enabled     = true
  aliases             = [var.domain_name]
  default_root_object = "index.html"
  comment             = "CloudFront distribution for ${var.domain_name}"
  web_acl_id          = aws_wafv2_web_acl.cloudfront_web_acl.arn

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-allianz-frontend-code"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl               = 0
    default_ttl           = 86400
    max_ttl               = 31536000
  }

   custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = false
    acm_certificate_arn            = aws_acm_certificate.domain_cert.arn
    ssl_support_method             = "sni-only"
  }

tags = {
    Name = "ESC-public-service-distribution"
  }

}

resource "aws_cloudfront_origin_access_control" "frontend_app_oac" {
  name                              = "oac-for-S3-allianz-frontend-code"
  description                       = "OAC for S3 bucket allianz-cloudfront-origin-bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "no-override"
  signing_protocol                  = "sigv4"
}