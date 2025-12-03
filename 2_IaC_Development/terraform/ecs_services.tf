# --------------------------
# ECS Service: policies-svc
#---------------------------
resource "aws_ecs_service" "policies_service" {
  name            = "policies-svc"
  cluster         = aws_ecs_cluster.app_cluster.id
  task_definition = aws_ecs_task_definition.policies_td.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private_subnet[*].id
    security_groups = [aws_security_group.ecs_traffic_sg.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.policies-ds.arn
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.policies_tg.arn
    container_name   = "policies"
    container_port   = 8080
  }
}

resource "aws_service_discovery_private_dns_namespace" "policies-ns" {
  name  = "policies-ns"
  vpc   = aws_vpc.app_vpc.id
}

resource "aws_service_discovery_service" "policies-ds" {
  name  = "policies"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.policies-ns.id
    dns_records {
      ttl  = 15
      type = "A"
    }
  }
}

resource "aws_appautoscaling_target" "policies_service_scaling" {
  max_capacity       = 6
  min_capacity       = 2
  resource_id        = "service/${aws_ecs_cluster.app_cluster.name}/${aws_ecs_service.policies_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "policies_cpu_policy" {
  name               = "policies-cpu-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.policies_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.policies_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.policies_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_policy" "policies_memory_policy" {
  name               = "policies-memory-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.policies_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.policies_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.policies_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}


# -------------------------
# ECS Service: claims-svc
#--------------------------
resource "aws_ecs_service" "claims_service" {
  name            = "claims-svc"
  cluster         = aws_ecs_cluster.app_cluster.id
  task_definition = aws_ecs_task_definition.claims_td.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private_subnet[*].id
    security_groups = [aws_security_group.ecs_traffic_sg.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.claims-ds.arn
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.claims_tg.arn
    container_name   = "claims"
    container_port   = 8080
  }
}

resource "aws_service_discovery_private_dns_namespace" "claims-ns" {
  name  = "claims-ns"
  vpc   = aws_vpc.app_vpc.id
}

resource "aws_service_discovery_service" "claims-ds" {
  name  = "claims"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.claims-ns.id
    dns_records {
      ttl  = 15
      type = "A"
    }
  }
}

resource "aws_appautoscaling_target" "claims_service_scaling" {
  max_capacity       = 8
  min_capacity       = 2
  resource_id        = "service/${aws_ecs_cluster.app_cluster.name}/${aws_ecs_service.claims_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "claims_cpu_policy" {
  name               = "claims-cpu-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.claims_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.claims_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.claims_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_policy" "claims_memory_policy" {
  name               = "claims-memory-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.claims_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.claims_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.claims_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}


# -------------------------------
# ECS Service: notifications-svc
#-------------------------------
resource "aws_ecs_service" "notifications_service" {
  name            = "notifications-svc"
  cluster         = aws_ecs_cluster.app_cluster.id
  task_definition = aws_ecs_task_definition.notifications_td.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private_subnet[*].id
    security_groups = [aws_security_group.ecs_traffic_sg.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.notifications-ds.arn
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.notifications_tg.arn
    container_name   = "claims"
    container_port   = 8080
  }
}

resource "aws_service_discovery_private_dns_namespace" "notifications-ns" {
  name  = "notifications-ns"
  vpc   = aws_vpc.app_vpc.id
}

resource "aws_service_discovery_service" "notifications-ds" {
  name  = "notifications"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.notifications-ns.id
    dns_records {
      ttl  = 15
      type = "A"
    }
  }
}

resource "aws_appautoscaling_target" "notifications_service_scaling" {
  max_capacity       = 3
  min_capacity       = 1
  resource_id        = "service/${aws_ecs_cluster.app_cluster.name}/${aws_ecs_service.notifications_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "notifications_cpu_policy" {
  name               = "notifications-cpu-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.notifications_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.notifications_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.notifications_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_policy" "notifications_memory_policy" {
  name               = "notifications-memory-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.notifications_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.notifications_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.notifications_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

# -------------------------------
# ECS Service: authentication-svc
#-------------------------------
resource "aws_ecs_service" "authentication_service" {
  name            = "authentication-svc"
  cluster         = aws_ecs_cluster.app_cluster.id
  task_definition = aws_ecs_task_definition.notifications_td.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private_subnet[*].id
    security_groups = [aws_security_group.ecs_traffic_sg.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.authentication-ds.arn
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.authentication_tg.arn
    container_name   = "authentication"
    container_port   = 8080
  }
}

resource "aws_service_discovery_private_dns_namespace" "authentication-ns" {
  name  = "authentication-ns"
  vpc   = aws_vpc.app_vpc.id
}

resource "aws_service_discovery_service" "authentication-ds" {
  name  = "authentication"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.authentication-ns.id
    dns_records {
      ttl  = 15
      type = "A"
    }
  }
}

resource "aws_appautoscaling_target" "authentication_service_scaling" {
  max_capacity       = 6
  min_capacity       = 2
  resource_id        = "service/${aws_ecs_cluster.app_cluster.name}/${aws_ecs_service.authentication_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "authentication_cpu_policy" {
  name               = "authentication-cpu-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.authentication_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.authentication_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.authentication_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_policy" "authentication_memory_policy" {
  name               = "authentication-memory-scale"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.authentication_service_scaling.resource_id
  scalable_dimension = aws_appautoscaling_target.authentication_service_scaling.scalable_dimension
  service_namespace  = aws_appautoscaling_target.authentication_service_scaling.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 80.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}