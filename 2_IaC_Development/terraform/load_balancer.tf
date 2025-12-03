resource "aws_lb" "app_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_traffic_sg.id]
  subnets            = aws_subnet.public_subnet[*].id
}

# -----------------------------------------------
# HTTP Listener (Port 80)
# Redirects all HTTP requests to HTTPS (port 443)
# ------------------------------------------------
resource "aws_lb_listener" "http_redirect_listener" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type = "redirect"
    redirect {
      protocol    = "HTTPS"
      port        = "443"
      status_code = "HTTP_301"
    }
  }
}

# ------------------------------------------------------------------------------
# HTTPS Listener (Port 443)
# Uses ACM certificate to terminate SSL and forwards traffic to target group
# ------------------------------------------------------------------------------
resource "aws_lb_listener" "https_listener" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1.0-2023"
  certificate_arn   = aws_acm_certificate.domain_cert.arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}

# ---------------------------------
# ALB Target Group for ECS Fargate
#----------------------------------

# -------------------------------------------------------------------------
# This target group receives traffic from the ALB (HTTPS listener)
# and forwards it to ECS Fargate Service Policies-svc
# --------------------------------------------------------------------------
resource "aws_lb_target_group" "policies_tg" {
  name        = "policies-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.app_vpc.id
  target_type = "ip"
  health_check {
    path = "/policies/health"
  }
}

# -------------------------------------------------------------------------
# This target group receives traffic from the ALB (HTTPS listener)
# and forwards it to ECS Fargate Service Claims-svc
# --------------------------------------------------------------------------
resource "aws_lb_target_group" "claims_tg" {
  name     = "tg-claims"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.app_vpc.id
  health_check {
    path = "/claims/health"
  }
}

# -------------------------------------------------------------------------
# This target group receives traffic from the ALB (HTTPS listener)
# and forwards it to ECS Fargate Service Notifications-svc
# --------------------------------------------------------------------------
resource "aws_lb_target_group" "notifications_tg" {
  name     = "tg-notifications"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.app_vpc.id
  health_check {
    path = "/notifications/health"
  }
}

# -------------------------------------------------------------------------
# This target group receives traffic from the ALB (HTTPS listener)
# and forwards it to ECS Fargate Service Authentication-svc
# --------------------------------------------------------------------------
resource "aws_lb_target_group" "authentication_tg" {
  name     = "tg-auth"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.app_vpc.id
  health_check {
    path = "/"
  }
}

# ---------------------
# ALB Listener's Rules
#----------------------

resource "aws_lb_listener_rule" "policies_rule" {
  listener_arn = aws_lb_listener.https_listener.arn
  priority     = 10

  condition {
    host_header { values = [var.api_domain_name] }
  }

  condition {
    path_pattern { values = ["/policies/*"] }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.policies_tg.arn
  }
}

resource "aws_lb_listener_rule" "claims_rule" {
  listener_arn = aws_lb_listener.https_listener.arn
  priority     = 20

  condition {
    host_header { values = [var.api_domain_name] }
  }

  condition {
    path_pattern { values = ["/claims/*"] }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.claims_tg.arn
  }
}

resource "aws_lb_listener_rule" "notifications_rule" {
  listener_arn = aws_lb_listener.https_listener.arn
  priority     = 30

  condition {
    host_header { values = [var.api_domain_name] }
  }

  condition {
    path_pattern { values = ["/notifications/*"] }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.notifications_tg.arn
  }
}

resource "aws_lb_listener_rule" "auth_rule" {
  listener_arn = aws_lb_listener.https_listener.arn
  priority     = 40
  condition {
    host_header { values = [var.auth_domain_name] }
  }
  condition {
    path_pattern { values = ["/*"] }
  }
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.authentication_tg.arn
  }
}
