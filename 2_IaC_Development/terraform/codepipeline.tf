# ---------------------------------
# Pipeline for Terraform execution
# ---------------------------------
resource "aws_codepipeline" "esc_terraform_deployment_pipeline" {
  name     = "esc-terraform-deployment-pipeline"
  role_arn = aws_iam_role.terraform_codepipeline_role.arn

  artifact_store {
    location = aws_s3_bucket.terraform_pipeline_artifacts_bucket.bucket
    type     = "S3"
  }

  stage {
    name = "Source"

    action {
      name             = "GitHubSource"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["SourceArtifact"]

      configuration = {
        ConnectionArn    = data.aws_codestarconnections_connection.git_connection.arn
        FullRepositoryId = "Allianz_code_repository/terraform"
        BranchName       = var.source_branch
      }
    }
  }

  stage {
    name = "Terraform-Init-Plan"

    action {
      name             = "Terraform-Init-Plan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = ["TerraformPlanArtifact"]
      configuration    = {
        ProjectName = aws_codebuild_project.terraform_init_plan_project.name
      }
    }
  }

  stage {
    name = "Review-Approve"

    action {
      name               = "ManualApproval"
      category           = "Approval"
      owner              = "AWS"
      provider           = "Manual"
      version            = "1"
      timeout_in_minutes = 30
      configuration      = {
        NotificationArn = aws_sns_topic.sns_terraform_approval_topic.arn
        CustomData      = "Please review Terraform plan before applying."
      }
    }
  }

  stage {
    name = "Terraform-Apply"

    action {
      name             = "Terraform-Apply"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["TerraformPlanArtifact"]
      output_artifacts = []
      configuration    = {
        ProjectName = aws_codebuild_project.terraform_apply_project.name
      }
    }
  }
}


# ----------------------------------
# Frontend code deployment pipeline
# ----------------------------------
resource "aws_codepipeline" "frontend_deployment_pipeline" {
  name     = "${var.project_name}-frontend-deployment-pipeline"
  role_arn = aws_iam_role.frontend_codepipeline_role.arn

  artifact_store {
    type     = "S3"
    location = aws_s3_bucket.frontend_deployment_pipeline_artifacts.bucket
  }

  stage {
    name = "Source"

    action {
      name             = "GitHubSource"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["SourceArtifact"]

      configuration = {
        ConnectionArn    = data.aws_codestarconnections_connection.git_connection_frontend.arn
        FullRepositoryId = "Allianz_code_repository/app-frontend"
        BranchName       = var.source_branch
      }
    }
  }

  stage {
    name = "Frontend-code-build-deploy"

    action {
      name             = "Frontend-code-build-deploy"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = []
      configuration    = {
        ProjectName = aws_codebuild_project.frontend_codebuild_project.name
      }
    }
  }
}

# ----------------------------------
# Backend code deployment pipeline
# ----------------------------------
resource "aws_codepipeline" "backend_deployment_pipeline" {
  name     = "${var.project_name}-backend-deployment-pipeline"
  role_arn = aws_iam_role.backend_codepipeline_role.arn

  artifact_store {
    type     = "S3"
    location = aws_s3_bucket.backend_deployment_pipeline_artifacts.bucket
  }

  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["SourceArtifact"]

      configuration = {
        ConnectionArn    = data.aws_codestarconnections_connection.git_connection_backend.arn
        FullRepositoryId = "Allianz_code_repository/app-backend"
        BranchName       = var.source_branch
      }
    }
  }

  stage {
    name = "Build-Backend-Code"

    action {
      name             = "Build-Backend-Code"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = []

      configuration = {
        ProjectName = aws_codebuild_project.backend_code_deployment_project.name
      }
    }
  }

  stage {
    name = "Build-Update-ECS-Services"

    action {
      name             = "Build-Update-ECS-Services"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = []

      configuration = {
        ProjectName = aws_codebuild_project.backend_service_deployment_project.name
      }
    }
  }
}