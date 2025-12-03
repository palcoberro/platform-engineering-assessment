resource "aws_cloudwatch_log_group" "cloudtrail_log_group" {
  name              = "/aws/cloudtrail/${var.project_name}-management-events-logs"
  retention_in_days = 30
  tags = {
    Name    = "${var.project_name}-management-events-logs"
    Project = var.project_name
  }
}

resource "aws_cloudtrail" "management_events_trail" {
  name                          = "${var.project_name}-management-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail_bucket.bucket
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.cloudtrail_log_group.arn}:*"
  cloud_watch_logs_role_arn     = aws_iam_role.cloudtrail_role.arn
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  include_global_service_events = true
  enable_logging                = true

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = {
    Name    = "${var.project_name}-management-trail"
    Project = var.project_name
  }
}