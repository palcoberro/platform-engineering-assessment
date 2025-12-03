# ----------------------------------
# Terraform CodeBuild Projects
# ----------------------------------
resource "aws_codebuild_project" "terraform_init_plan_project" {
  name          = "terraform-init-plan-project"
  service_role  = aws_iam_role.terraform_codebuild_role.arn
  description   = "CodeBuild project for executing Terraform init & plan"

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable {
      name  = "TFSTATE_BUCKET"
      value = var.tfstate_bucket
    }

    environment_variable {
      name  = "TFSTATE_KEY"
      value = var.tfstate_key
    }

    environment_variable {
      name  = "STAGE"
      value = var.stage
    }

  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/terraform-init-plan-project"
      stream_name = "log-stream"
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec_init_plan.yaml"
  }
}

resource "aws_codebuild_project" "terraform_apply_project" {
  name          = "terraform-apply-project"
  service_role  = aws_iam_role.terraform_codebuild_role.arn
  description   = "CodeBuild project for executing Terraform apply"

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable {
      name  = "TFSTATE_BUCKET"
      value = var.tfstate_bucket
    }

    environment_variable {
      name  = "TFSTATE_KEY"
      value = var.tfstate_key
    }

    environment_variable {
      name  = "STAGE"
      value = var.stage
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/terraform-apply-project"
      stream_name = "log-stream"
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec_apply.yaml"
  }
}

# -------------------------------
# Frontend CodeBuild Project
# -------------------------------
resource "aws_codebuild_project" "frontend_codebuild_project" {
  name        = "${var.project_name}-frontend-build-project"
  service_role = aws_iam_role.frontend_codebuild_role.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable{
      name  = "S3_BUCKET_NAME"
      value = aws_s3_bucket.cloudfront_origin_bucket.bucket
    }

    environment_variable{
      name  = "CLOUDFRONT_DISTRIBUTION_ID"
      value = aws_cloudfront_distribution.frontend_app_distribution.id
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/${var.project_name}-frontend-build-project"
      stream_name = "log-stream"
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "app-frontend-buildspec.yaml"
  }
}


# -------------------------------
# Backend CodeBuild Projects
# -------------------------------
resource "aws_codebuild_project" "backend_code_deployment_project" {
  name        = "${var.project_name}-backend-code-deployment-project"
  service_role = aws_iam_role.backend_codebuild_role.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable{
      name  = "REGION"
      value = var.region
    }

    environment_variable{
      name  = "AWS_ACCOUNT_ID"
      value = var.account_id
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/${var.project_name}-backend-code-deployment-project"
      stream_name = "log-stream"
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "app-backend-buildspec.yaml"
  }
}

resource "aws_codebuild_project" "backend_service_deployment_project" {
  name        = "${var.project_name}-backend-service-deployment-project"
  service_role = aws_iam_role.backend_codebuild_role.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable{
      name  = "REGION"
      value = var.region
    }

    environment_variable{
      name  = "AWS_ACCOUNT_ID"
      value = var.account_id
    }

    environment_variable{
      name  = "CLUSTER_NAME"
      value = aws_ecs_cluster.app_cluster.name
    }

  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/${var.project_name}-backend-service-deployment-project"
      stream_name = "log-stream"
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "app-backend-services-buildspec.yaml"
  }
}