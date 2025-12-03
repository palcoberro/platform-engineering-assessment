# --------------------------
# WAF in front of CloudFront
# --------------------------
resource "aws_wafv2_web_acl" "cloudfront_web_acl" {
  provider    = aws.virginia
  name        = "cloudfront-waf-acl"
  description = "WAF Web ACL for CloudFront with crucial rules"
  scope       = "CLOUDFRONT"

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "cloudfront-waf-acl"
    sampled_requests_enabled   = true
  }

  default_action {
    allow {}
  }

  rule {
    name     = "AWS-Managed-CommonRuleSet"
    priority = 10

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-cloudfront-CommonRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-Managed-KnownBadInputsRuleSet"
    priority = 20

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-cloudfront-KnownBadInputsMetric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "RateBasedRule"
    priority = 30

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-cloudfront-RateBasedRuleMetric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-Managed-BotControlRuleSet"
    priority = 40

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesBotControlRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-cloudfront-BotControlRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

   rule {
     name     = "AWS-Managed-SQLiRuleSet"
     priority = 50
     override_action {
       none {}
     }
     statement {
       managed_rule_group_statement {
         name        = "AWSManagedRulesSQLiRuleSet"
         vendor_name = "AWS"
       }
     }
     visibility_config {
       cloudwatch_metrics_enabled = true
       metric_name                = "WAF-cloudfront-SQLiRuleSetMetric"
       sampled_requests_enabled   = true
     }
   }

  tags = {
    Name   = "${var.project_name}-CloudFront-waf"
    Region = var.region
  }
}


# --------------------
# WAF in front of ALB
# --------------------
resource "aws_wafv2_web_acl" "alb_web_acl" {
  name        = "alb-waf-acl"
  description = "WAF Web ACL for Application Load Balancer"
  scope       = "REGIONAL"
  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "alb-waf-acl"
    sampled_requests_enabled   = true
  }

  rule {
    name     = "AWS-Managed-CommonRuleSet"
    priority = 10

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-alb-CommonRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-Managed-KnownBadInputsRuleSet"
    priority = 20

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-alb-KnownBadInputsMetric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "RateBasedRule"
    priority = 30

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-alb-RateBasedRuleMetric"
      sampled_requests_enabled   = true
    }
  }

   rule {
     name     = "AWS-Managed-SQLiRuleSet"
     priority = 40
     override_action {
       none {}
     }
     statement {
       managed_rule_group_statement {
         name        = "AWSManagedRulesSQLiRuleSet"
         vendor_name = "AWS"
       }
     }
     visibility_config {
       cloudwatch_metrics_enabled = true
       metric_name                = "WAF-alb-SQLiRuleSetMetric"
       sampled_requests_enabled   = true
     }
   }

  rule {
    name     = "AWS-Managed-BotControlRuleSet"
    priority = 60

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesBotControlRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "WAF-alb-BotControlRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  tags = {
    Name        = "${var.project_name}-alb-waf"
    Region      = var.region
  }
}

resource "aws_wafv2_web_acl_association" "web_acl_alb_association" {
  resource_arn = aws_lb.app_alb.arn
  web_acl_arn  = aws_wafv2_web_acl.alb_web_acl.arn
}