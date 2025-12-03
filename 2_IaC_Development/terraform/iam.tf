# -------------------------
# IAM Role for ECS services
# -------------------------
resource "aws_iam_role" "ecs_task_role" {
  name = "ecsTaskRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "ecs_task_role_policy" {
  name = "ecs-task-role-policy"
  role = aws_iam_role.ecs_task_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/ecs/*"
      },
      {
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds-db:connect"
        ]
        Resource = aws_docdb_cluster.docdb_cluster.arn
      },
      {
        Effect = "Allow"
        Action = [
          "elasticache:DescribeCacheClusters",
          "elasticache:ListTagsForResource"
        ]
        Resource = aws_elasticache_replication_group.redis_cluster.arn
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = [
          aws_sns_topic.policy_events.arn,
          aws_sns_topic.claim_events.arn,
          aws_sns_topic.notification_events.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = [
          aws_sqs_queue.policy_queue.arn,
          aws_sqs_queue.claim_queue.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role" "ecs_task_exec" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


# ------------------------
# IAM Role for CloudTrail
# ------------------------
resource "aws_iam_role" "cloudtrail_role" {
  name = "${var.project_name}-cloudtrail-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "cloudtrail_policy" {
  name = "${var.project_name}-cloudtrail-policy"
  role = aws_iam_role.cloudtrail_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.cloudtrail_log_group.arn}:*"
      }
    ]
  })
}

# ---------------------------------------------
# IAM Role for terraform CodePipeline execution
# ---------------------------------------------
resource "aws_iam_role" "terraform_codepipeline_role" {
  name               = "TerraformCodePipelineRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "codepipeline.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "terraform_codepipeline_policy" {
  name   = "TerraformCodePipelinePolicy"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:GetObjectVersion",
          "s3:GetBucketAcl",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.terraform_pipeline_artifacts_bucket.arn,
          "${aws_s3_bucket.terraform_pipeline_artifacts_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = [aws_codebuild_project.terraform_apply_project.arn,
                    aws_codebuild_project.terraform_init_plan_project.arn
        ]
      },
      {
        Effect = "Allow"
        Action = ["codestar-connections:UseConnection"]
        Resource = data.aws_codestarconnections_connection.git_connection.arn
      },
      {
        Effect   = "Allow"
        Action   = [
          "sns:Publish"
        ]
        Resource = [
          aws_sns_topic.alarm_sns_topic.arn,
          aws_sns_topic.sns_terraform_approval_topic.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "terraform_codepipeline_policy_attachment" {
  role       = aws_iam_role.terraform_codepipeline_role.name
  policy_arn = aws_iam_policy.terraform_codepipeline_policy.arn
}


# -------------------------------------------
# IAM Role for terraform CadeBuild execution
# -------------------------------------------
resource "aws_iam_role" "terraform_codebuild_role" {
  name               = "TerraformCodeBuildRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "terraform_codebuild_policy" {
  name   = "TerraformCodeBuildRolePolicy"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:GetBucketVersioning",
          "s3:ListBucket",
          "s3:GetBucketAcl",
          "s3:GetBucketLocation",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.terraform_pipeline_artifacts_bucket.arn,
          "${aws_s3_bucket.terraform_pipeline_artifacts_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*:*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*"
        ]
      },
      {
        Effect: "Allow",
        Action: "secretsmanager:GetSecretValue",
        Resource: [data.aws_secretsmanager_secret.terraform_user_credentials.arn]
      },
      {
          "Effect": "Allow",
          "Action": [
              "codestar-connections:GetConnectionToken",
              "codestar-connections:GetConnection",
              "codeconnections:GetConnectionToken",
              "codeconnections:GetConnection",
              "codeconnections:UseConnection"
          ],
        Resource = [
          data.aws_codestarconnections_connection.git_connection.arn,
          replace(data.aws_codestarconnections_connection.git_connection.arn, "codestar-connections", "codeconnections")
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "terraform_codebuild_policy_attachment" {
  role       = aws_iam_role.terraform_codebuild_role.name
  policy_arn = aws_iam_policy.terraform_codebuild_policy.arn
}

# ---------------------------------------------
# IAM Role for frontend CodePipeline execution
# ---------------------------------------------
resource "aws_iam_role" "frontend_codepipeline_role" {
  name = "FrontendCodePipelineRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "codebuild.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "codebuild_frontend_policy" {
  role = aws_iam_role.frontend_codepipeline_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.frontend_deployment_pipeline_artifacts.arn,
          "${aws_s3_bucket.frontend_deployment_pipeline_artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = "cloudfront:CreateInvalidation"
        Resource = aws_cloudfront_distribution.frontend_app_distribution.arn
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = [aws_codebuild_project.frontend_codebuild_project.arn]
      }
    ]
  })
}

# ---------------------------------------------
# IAM Role for frontend CodeBuild execution
# ---------------------------------------------
resource "aws_iam_role" "frontend_codebuild_role" {
  name = "FrontendCodeBuildRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "codebuild.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "frontend_codebuild_policy" {
  role = aws_iam_role.frontend_codebuild_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*:*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.cloudfront_origin_bucket.arn,
          "${aws_s3_bucket.cloudfront_origin_bucket.arn}/*",
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation"
        ]
        Resource = "*"
      }
    ]
  })
}

# ---------------------------------------------
# IAM Role for backend CodePipeline execution
# ---------------------------------------------
resource "aws_iam_role" "backend_codepipeline_role" {
  name = "BackendCodePipelineRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "codepipeline.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "codepipeline_policy" {
  name = "BackendCodePipelinePolicy"
  role = aws_iam_role.backend_codepipeline_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.backend_deployment_pipeline_artifacts.arn,
          "${aws_s3_bucket.backend_deployment_pipeline_artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = [aws_codebuild_project.backend_code_deployment_project.arn,
                    aws_codebuild_project.backend_service_deployment_project.arn
        ]
      }
    ]
  })
}


# ---------------------------------------------
# IAM Role for Backend CodeBuild execution
# ---------------------------------------------
resource "aws_iam_role" "backend_codebuild_role" {
  name               = "BackendCodeBuildRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "backend_codebuild_policy" {
  name   = "BackendCodeBuildPolicy"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*:*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/codebuild/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:ListImages",
          "ecr:StartLifecyclePolicyPreview",
          "ecr:StartImageScan"
        ]
        Resource = "*"
      },
      {
        Effect : "Allow",
        Action : "ecs:DescribeServices",
        Resource : "*"
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "backend_codebuild_policy_attachment" {
  role       = aws_iam_role.backend_codebuild_role.name
  policy_arn = aws_iam_policy.backend_codebuild_policy.arn
}