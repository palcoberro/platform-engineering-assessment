# ---------------------------------------
# Security Group for ALB
#
# - Ingress:
#   * Port 443 for HTTPS traffic
#   * Port 80 for HTTP redirect to HTTPS
# - Egress: allow all outbound traffic
# ----------------------------------------

resource "aws_security_group" "alb_traffic_sg" {
  name        = "ALB-traffic-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.app_vpc.id

  ingress {
    description = "Allow HTTPS traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP for redirect to HTTPS"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ALB-traffic-sg"
  }
}


# ----------------------------------------
# Security Group for ECS Services
#
# - Ingress:
#   * Allow traffic from ALB at port 8080
# - Egress: allow all outbound traffic
# -----------------------------------------
resource "aws_security_group" "ecs_traffic_sg" {
  name   = "ECS-traffic-sg"
  vpc_id = aws_vpc.app_vpc.id
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_traffic_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ECS-traffic-sg"
  }
}


# --------------------------------------------------
# Security Group for Database
#
# - Ingress:
#   * Allow traffic from ECS Services at port 27017
# - Egress: allow all outbound traffic
# --------------------------------------------------
resource "aws_security_group" "docdb_traffic_sg" {
  name        = "Docdb-traffic-sg"
  description = "Allow traffic from ECS containers towards DocumentDB"
  vpc_id      = aws_vpc.app_vpc.id

  ingress {
    description     = "Allow access from ECS services"
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_traffic_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Docdb-traffic-sg"
  }
}

# --------------------------------------------------
# Security Group for ElastiCache
#
# - Ingress:
#   * Allow traffic from ECS Services at port 6379
# - Egress: allow all outbound traffic
# --------------------------------------------------
resource "aws_security_group" "elasticache_traffic_sg" {
  name        = "ElastiCache-traffic-sg"
  description = "Allow traffic from ECS containers towards ElastiCache"
  vpc_id      = aws_vpc.app_vpc.id

  ingress {
    description     = "Allow access from ECS services"
    from_port       = var.redis_port
    to_port         = var.redis_port
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_traffic_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ElastiCache-traffic-sg"
  }
}