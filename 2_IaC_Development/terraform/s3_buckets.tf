# ----------------------------------------------- #
# CloudFront origin S3 bucket.
# Contains the front-end code of the application.
# ----------------------------------------------- #
resource "aws_s3_bucket" "cloudfront_origin_bucket" {
  bucket = "allianz-cloudfront-origin-bucket"
  tags   = {
    Name = "allianz-cloudfront-origin-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "cloudfront_origin_bucket_access_block" {
  bucket                  = aws_s3_bucket.cloudfront_origin_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "cloudfront_origin_bucket_policy" {
  bucket = aws_s3_bucket.cloudfront_origin_bucket.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontAccess"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action    = "s3:GetObject"
        Resource  = [
          "${aws_s3_bucket.cloudfront_origin_bucket.arn}/*",
          aws_s3_bucket.cloudfront_origin_bucket.arn
          ]
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.frontend_app_distribution.arn
            }
        }
      }
    ]
  })
  depends_on = [
    aws_cloudfront_origin_access_control.frontend_app_oac,
    aws_cloudfront_distribution.frontend_app_distribution
  ]
}

# ------------------------------ #
# S3 bucket for cloudTrail logs
# ------------------------------ #
resource "aws_s3_bucket" "cloudtrail_bucket" {
  bucket = "${var.project_name}-cloudtrail-management-events-logs"
  tags = {
    Name    = "${var.project_name}-cloudtrail-management-events-logs"
    Project = var.project_name
  }
}

resource "aws_s3_bucket_policy" "cloudtrail_bucket_policy" {
  bucket = aws_s3_bucket.cloudtrail_bucket.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.cloudtrail_bucket.arn
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.cloudtrail_bucket.arn}/AWSLogs/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "AWS:SourceArn" = aws_cloudtrail.management_events_trail.arn
          }
        }
      }
    ]
  })
  depends_on = [aws_cloudtrail.management_events_trail]
}

# -------------------------------- #
# S3 bucket for Pipeline Artifacts
# -------------------------------- #
resource "aws_s3_bucket" "terraform_pipeline_artifacts_bucket" {
  bucket = "terraform-pipeline-artifacts-bucket"
  tags   = {
    Name = "pipeline-artifacts-bucket"
  }
}

resource "aws_s3_bucket" "frontend_deployment_pipeline_artifacts" {
  bucket = "frontend-deployment-pipeline-artifacts-bucket"
  tags   = {
    Name = "frontend-deployment-pipeline-artifacts-bucket"
  }
}

resource "aws_s3_bucket" "backend_deployment_pipeline_artifacts" {
  bucket = "backend-deployment-pipeline-artifacts-bucket"
  tags   = {
    Name = "backend-deployment-pipeline-artifacts-bucket"
  }
}