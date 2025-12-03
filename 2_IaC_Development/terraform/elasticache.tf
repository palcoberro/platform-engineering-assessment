resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  name       = "${var.project_name}-redis-subnet-group"
  subnet_ids = aws_subnet.isolated_private_subnet[*].id

  tags = {
    Name = "${var.project_name}-redis-subnet-group"
  }
}

resource "aws_elasticache_replication_group" "redis_cluster" {
  replication_group_id          = "${var.project_name}-redis-cluster"
  description                   = "High-availability Redis for ${var.project_name} app"
  engine                        = "redis"
  engine_version                = "7.2"
  node_type                     = "cache.t3.medium"
  num_node_groups               = 2
  replicas_per_node_group       = 1
  automatic_failover_enabled    = true
  multi_az_enabled              = true
  subnet_group_name             = aws_elasticache_subnet_group.redis_subnet_group.name
  security_group_ids            = [aws_security_group.elasticache_traffic_sg.id]
  port                          = var.redis_port
  at_rest_encryption_enabled    = true
  transit_encryption_enabled    = true
}
