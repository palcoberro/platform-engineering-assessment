locals {
  ecr_repo_map = { for repo in aws_ecr_repository.ecr_repositories : repo.name => repo.repository_url }
}

resource "aws_ecs_task_definition" "policies_td" {
  family                   = "policies-td"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn
  cpu                      = 512
  memory                   = 1024

  container_definitions = jsonencode([
    {
      name      = "policies"
      image     = local.ecr_repo_map["policies"]
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
        protocol      = "tcp"
        appProtocol   = "http"
      }]
      environment = [
        {
          name  = "DOMAIN",
          value = var.domain_name
        },
        {
          name  = "API_DOMAIN",
          value = var.api_domain_name
        },
        {
          name  = "AUTH_DOMAIN",
          value = var.auth_domain_name
        },
        {
          name  = "PROJECT_NAME",
          value = var.project_name
        },
        {
          name  = "REDIS_ENDPOINT"
          value = aws_elasticache_replication_group.redis_cluster.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name  = "DOCDB_HOST"
          value = aws_docdb_cluster.docdb_cluster.endpoint
        },
        {
          name  = "DOCDB_PASSWORD"
          value = random_password.master_password.result
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-create-group"  = "true"
          "awslogs-group"         = "/ecs/policies-td"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
        secretOptions = []
      }
      runtimePlatform = {
        cpu_architecture         = "X86_64"
        operating_system_family  = "LINUX"
      }
    }
  ])
}

resource "aws_ecs_task_definition" "claims_td" {
  family                   = "claims-td"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn
  cpu                      = 1024
  memory                   = 2048

  container_definitions = jsonencode([
    {
      name      = "claims"
      image     = local.ecr_repo_map["claims"]
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
        protocol      = "tcp"
        appProtocol   = "http"
      }]
      environment = [
        {
          name  = "DOMAIN",
          value = var.domain_name
        },
        {
          name  = "API_DOMAIN",
          value = var.api_domain_name
        },
        {
          name  = "AUTH_DOMAIN",
          value = var.auth_domain_name
        },
        {
          name  = "PROJECT_NAME",
          value = var.project_name
        },
        {
          name  = "REDIS_ENDPOINT"
          value = aws_elasticache_replication_group.redis_cluster.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name  = "DOCDB_HOST"
          value = aws_docdb_cluster.docdb_cluster.endpoint
        },
        {
          name  = "DOCDB_PASSWORD"
          value = random_password.master_password.result
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-create-group"  = "true"
          "awslogs-group"         = "/ecs/claims-td"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
        secretOptions = []
      }
      runtimePlatform = {
        cpu_architecture         = "X86_64"
        operating_system_family  = "LINUX"
      }
    }
  ])
}

resource "aws_ecs_task_definition" "notifications_td" {
  family                   = "notifications-td"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn
  cpu                      = 256
  memory                   = 512

  container_definitions = jsonencode([
    {
      name      = "notifications"
      image     = local.ecr_repo_map["notifications"]
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
        protocol      = "tcp"
        appProtocol   = "http"
      }]
      environment = [
        {
          name  = "DOMAIN",
          value = var.domain_name
        },
        {
          name  = "API_DOMAIN",
          value = var.api_domain_name
        },
        {
          name  = "AUTH_DOMAIN",
          value = var.auth_domain_name
        },
        {
          name  = "PROJECT_NAME",
          value = var.project_name
        },
        {
          name  = "REDIS_ENDPOINT"
          value = aws_elasticache_replication_group.redis_cluster.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name  = "DOCDB_HOST"
          value = aws_docdb_cluster.docdb_cluster.endpoint
        },
        {
          name  = "DOCDB_PASSWORD"
          value = random_password.master_password.result
        },
        {
          name  = "POLICY_EVENTS_QUEUE_URL"
          value = aws_sqs_queue.policy_queue.id
        },
        {
          name  = "CLAIM_EVENTS_QUEUE_URL"
          value = aws_sqs_queue.claim_queue.id
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-create-group"  = "true"
          "awslogs-group"         = "/ecs/notifications-td"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
        secretOptions = []
      }
      runtimePlatform = {
        cpu_architecture         = "X86_64"
        operating_system_family  = "LINUX"
      }
    }
  ])
}

resource "aws_ecs_task_definition" "authentication_td" {
  family                   = "authentication-td"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn
  cpu                      = 512
  memory                   = 1024

  container_definitions = jsonencode([
    {
      name      = "authentication"
      image     = local.ecr_repo_map["authentication"]
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
        protocol      = "tcp"
        appProtocol   = "http"
      }]
      environment = [
        {
          name  = "DOMAIN",
          value = var.domain_name
        },
        {
          name  = "API_DOMAIN",
          value = var.api_domain_name
        },
        {
          name  = "AUTH_DOMAIN",
          value = var.auth_domain_name
        },
        {
          name  = "PROJECT_NAME",
          value = var.project_name
        },
        {
          name  = "REDIS_ENDPOINT"
          value = aws_elasticache_replication_group.redis_cluster.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name  = "DOCDB_HOST"
          value = aws_docdb_cluster.docdb_cluster.endpoint
        },
        {
          name  = "DOCDB_PASSWORD"
          value = random_password.master_password.result
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-create-group"  = "true"
          "awslogs-group"         = "/ecs/authentication-td"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
        secretOptions = []
      }
      runtimePlatform = {
        cpu_architecture         = "X86_64"
        operating_system_family  = "LINUX"
      }
    }
  ])
}