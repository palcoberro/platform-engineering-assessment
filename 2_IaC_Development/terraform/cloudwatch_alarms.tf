#----------------------#
# ---- ALB Alarms ---- #
#----------------------#

locals {
  target_groups = {
    policies      = aws_lb_target_group.policies_tg
    claims        = aws_lb_target_group.claims_tg
    notifications = aws_lb_target_group.notifications_tg
    auth          = aws_lb_target_group.authentication_tg
  }
}

#------------------------------------------------------------------------------
# Alarm for detecting high number of 5XX errors from ALB targets.
# Metric: HTTPCode_Target_5XX_Count (Sum)
# Triggers when backend (ECS tasks) return 10+ 5xx errors in a 5-minute window.
#------------------------------------------------------------------------------
resource "aws_cloudwatch_metric_alarm" "alb_high_target_5xx_error_rate" {
  for_each = local.target_groups

  alarm_name          = "ALB-HighTarget5XXErrorRate-${each.key}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = <<EOF
  Alarm:        ALB-HighTarget5XXErrorRate
  Metric:       HTTPCode_Target_5XX_Count
  Threshold:    Triggers when ALB target 5xx errors exceed 10 per 5-minute period for 10 minutes..
  ALB:          ${aws_lb.app_alb.name}
  Target group: ${each.value.name}
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions = {
    LoadBalancer = aws_lb.app_alb.arn_suffix
    TargetGroup  = each.value.arn_suffix
  }
  treat_missing_data = "notBreaching"
  tags = {
    Monitoring  = "ALB"
  }
}

#------------------------------------------------------------------------------
# Alarm for detecting unhealthy targets in the ALB target group.
# Metric: UnHealthyHostCount (Average)
# Triggers when any backend ECS task fails ALB health checks.
#-----------------------------------------------------------------------------
resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_host_count" {
  alarm_name          = "ALB-UnHealthyHostCountHigh"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Average"
  threshold           = 0
  alarm_description   = <<EOF
  Alarm:       ALB-UnHealthyHostCountHigh
  Metric:      UnHealthyHostCount
  Threshold:   Greater than 1 second for more than 3 consecutive periods of 5 minutes each.
  Region:      ${var.region}
  ALB:         ${aws_lb.app_alb.name}
  Target Group ${each.value.name}
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions          = {
    TargetGroup  = each.value.arn_suffix
    LoadBalancer = aws_lb.app_alb.arn_suffix
  }
  tags = {
    Region      = var.region
    Monitoring  = "ALB"
  }
}

#------------------------------------------------------------------------------
# Alarm for detecting high response times from ALB targets.
# Metric: TargetResponseTime (Average)
# Triggers when average response time exceeds 2 second over 10 minutes.
#------------------------------------------------------------------------------
resource "aws_cloudwatch_metric_alarm" "alb_high_target_response_time" {
  alarm_name          = "ALB-HighTargetResponseTime"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Average"
  threshold           = 2
  alarm_description   = <<EOF
  Alarm:       ALB-HighTargetResponseTime
  Metric:      TargetResponseTime
  Threshold:   Triggers when ALB target response time exceeds 1 second (average) per 5-minute period for 10 minutes.
  Region:      ${var.region}
  ALB:         ${aws_lb.app_alb.name}
  TargetGroup: ${each.value.name}
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions          = {
    TargetGroup  = each.value.arn_suffix
    LoadBalancer = aws_lb.app_alb.arn_suffix
  }
  treat_missing_data = "notBreaching"
  tags = {
    Region      = var.region
    Monitoring  = "ALB"
  }
}

#------------------------------------------------------------------------------
# Alarm for detecting high number of 4XX errors from ALB targets.
# Metric: HTTPCode_Target_4XX_Count (Sum)
# Triggers when client-side errors (bad requests, unauthorized, etc.)
#------------------------------------------------------------------------------
resource "aws_cloudwatch_metric_alarm" "alb_HTTPCode_Target_4XX_Count" {
  alarm_name          = "ALB-HTTPCode_Target_4XX_Count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  datapoints_to_alarm = 3
  metric_name         = "HTTPCode_Target_4XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 120
  statistic           = "Sum"
  threshold           = 1000
  alarm_description   = <<EOF
  Alarm:        ALB-HTTPCode_Target_4XX_Count
  Metric:       HTTPCode_Target_4XX_Count
  Threshold:    Alarm when the number of HTTP 4xx errors exceed 100 per 5-minute period for 10 minutes
  Region:       ${var.region}
  ALB:          ${aws_lb.app_alb.name}
  Target group: ${each.value.name}
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions          = {
    TargetGroup  = each.value.arn_suffix
    LoadBalancer = aws_lb.app_alb.arn_suffix
  }
  treat_missing_data = "notBreaching"
  tags = {
    Region      = var.region
    Monitoring  = "ALB"
  }
}


#--------------------------------#
# ---- ECS container Alarms ---- #
#--------------------------------#
locals {
  filtered_services = var.ecs_services
}

resource "aws_cloudwatch_metric_alarm" "ecs_high_memory_utilization" {
  for_each = { for service in local.filtered_services : service => service }

  alarm_name          = "ECS-MemoryUtilized-${each.key}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 75
  alarm_description   = <<EOF
    Alarm:       ECS-HighMemoryUtilization-${each.key}
    Metric:      MemoryUtilization
    Threshold:   75%
    ECS Cluster: ${aws_ecs_cluster.app_cluster.name}
    ECS Service: ${each.key}
    EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions          = {
    ClusterName = aws_ecs_cluster.app_cluster.name
    ServiceName = each.key
  }
  tags = {
    Region      = var.region
    Monitoring  = "ECS"
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_cputilization" {
  for_each = { for service in local.filtered_services : service => service }

  alarm_name                = "ECS-CPUUtilization-${each.key}"
  comparison_operator       = "GreaterThanThreshold"
  evaluation_periods        = 2
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/ECS"
  period                    = 60
  statistic                 = "Average"
  threshold                 = 75
  alarm_description         = <<EOF
    Alarm:       ECS-CPUUtilization-${each.key}
    Metric:      CPUUtilization
    Threshold:   CPU over 75%
    ECS Cluster: ${aws_ecs_cluster.app_cluster.name}
    ECS Service: ${each.key}
    EOF
  alarm_actions             = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions                = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions = {
    ClusterName = aws_ecs_cluster.app_cluster.name
    ServiceName = each.key
  }
  tags = {
    Monitoring  = "ECS"
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_running_task_count" {
  for_each = { for service in local.filtered_services : service => service }

  alarm_name          = "ECS-RunningTaskCount-${each.key}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  alarm_description   = <<EOF
    Alarm:       ECS-RunningTaskCount-${each.key}
    Metric:      RunningTaskCount
    Threshold:   Less than 1 running task
    Period:      1 minute
    Evaluation:  2 periods
    ECS Cluster: ${aws_ecs_cluster.app_cluster.name}
    ECS Service: ${each.key}
    EOF
  alarm_actions        = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions           = [aws_sns_topic.alarm_sns_topic.arn]
  dimensions = {
    ClusterName = aws_ecs_cluster.app_cluster.name
    ServiceName = each.key
  }
  tags = {
    Monitoring  = "ECS"
  }
}

#------------------------#
# ---- DocDB Alarms ---- #
#------------------------#
resource "aws_cloudwatch_metric_alarm" "docdb_cluster_cpu_high" {
  alarm_name          = "docdb-cluster-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "DocDB cluster CPU > 80% for 10 minutes"
  dimensions = {
    DBClusterIdentifier = aws_docdb_cluster.docdb_cluster.cluster_identifier
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "docdb_cluster_connections_high" {
  alarm_name          = "docdb-cluster-high-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "DocDB cluster connections > 80"
  dimensions = {
    DBClusterIdentifier = aws_docdb_cluster.docdb_cluster.cluster_identifier
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "docdb_cluster_memory_low" {
  alarm_name          = "docdb-cluster-low-memory"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeableMemory"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 500000000
  alarm_description   = "DocDB cluster freeable memory < 500 MB"
  dimensions = {
    DBClusterIdentifier = aws_docdb_cluster.docdb_cluster.cluster_identifier
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "docdb_cluster_storage_high" {
  alarm_name          = "docdb-cluster-storage-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "VolumeBytesUsed"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 400 * 1024 * 1024 * 1024
  alarm_description   = "DocDB cluster storage usage > 400 GB"
  dimensions = {
    DBClusterIdentifier = aws_docdb_cluster.docdb_cluster.cluster_identifier
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

locals {
  docdb_instance_map = { for inst in aws_docdb_cluster_instance.docdb_instances : inst.id => inst }
}

resource "aws_cloudwatch_metric_alarm" "docdb_instance_cpu_high" {
  for_each = local.docdb_instance_map

  alarm_name          = "docdb-instance-high-cpu-${each.key}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "DocDB instance CPU > 80%"
  dimensions = {
    DBInstanceIdentifier = each.key
  }
  alarm_actions      = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions         = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "docdb_instance_memory_low" {
  for_each = local.docdb_instance_map

  alarm_name          = "docdb-instance-low-memory-${each.key}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeableMemory"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 500000000   # 500 MB
  alarm_description   = "DocDB instance free memory < 500 MB"
  dimensions = {
    DBInstanceIdentifier = each.key
  }
  alarm_actions      = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions         = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "docdb_instance_disk_queue" {
  for_each = local.docdb_instance_map

  alarm_name          = "docdb-instance-disk-queue-${each.key}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DiskQueueDepth"
  namespace           = "AWS/DocDB"
  period              = 300
  statistic           = "Average"
  threshold           = 5
  alarm_description   = "DocDB instance disk queue depth > 5"
  dimensions = {
    DBInstanceIdentifier = each.key
  }
  alarm_actions      = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions         = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data = "notBreaching"
}

#------------------------------#
# ---- ElastiCache Alarms ---- #
#------------------------------#

resource "aws_cloudwatch_metric_alarm" "redis_high_cpu" {
  alarm_name          = "Redis-HighCPU"
  namespace           = "AWS/ElastiCache"
  metric_name         = "CPUUtilization"
  dimensions          = {
    ReplicationGroupId = aws_elasticache_replication_group.redis_cluster.id
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  comparison_operator = "GreaterThanThreshold"
  threshold           = 70
  alarm_description   = "Alarm when Redis CPU utilization exceeds 75% for 10 minutes."
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "redis_low_cpu" {
  alarm_name          = "Redis-low-cpu"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = 300
  statistic           = "Average"
  threshold           = 30
  alarm_description   = "Scale in Redis if CPU < 30% for 2 consecutive periods"
  dimensions = {
    ReplicationGroupId = aws_elasticache_replication_group.redis_cluster.id
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
  tags = {
    Monitoring = "Redis"
  }
}

resource "aws_cloudwatch_metric_alarm" "redis_low_freedablememory" {
  alarm_name          = "${var.project_name}-Redis-Low-FreeableMemory"
  namespace           = "AWS/ElastiCache"
  metric_name         = "FreeableMemory"
  dimensions          = {
    ReplicationGroupId = aws_elasticache_replication_group.redis_cluster.id
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  comparison_operator = "LessThanThreshold"
  threshold           = 104857600
  alarm_description   = "Alarm when freeable memory falls below 100 MB."
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "redis_replication_lag" {
  alarm_name          = "Redis-ReplicationLag"
  namespace           = "AWS/ElastiCache"
  metric_name         = "ReplicationLag"
  dimensions          = {
    ReplicationGroupId= aws_elasticache_replication_group.redis_cluster.id
  }
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 3
  comparison_operator = "GreaterThanThreshold"
  threshold           = 30
  alarm_description   = "Alarm when Redis replication lag exceeds 30 seconds."
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "redis_evictions" {
  alarm_name          = "${var.project_name}-Redis-KeyEvictions"
  namespace           = "AWS/ElastiCache"
  metric_name         = "Evictions"
  dimensions          = {
    ReplicationGroupId = aws_elasticache_replication_group.redis_cluster.id
  }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  alarm_description   = "Alarm when Redis starts evicting keys due to memory pressure."
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

#-----------------------------#
# ---- CloudFront Alarms ---- #
#-----------------------------#
resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx_high" {
  alarm_name          = "cloudfront-high-5xx-errors"
  alarm_description   = "CloudFront 5xx errors exceed 1% over 10 minutes"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 1
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  dimensions = {
    DistributionId = aws_cloudfront_distribution.frontend_app_distribution.id
    Region         = "Global"
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_4xx_high" {
  alarm_name          = "cloudfront-high-4xx-errors"
  alarm_description   = "CloudFront 4xx errors exceed 5% over 10 minutes"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 5
  metric_name         = "4xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  dimensions = {
    DistributionId = aws_cloudfront_distribution.frontend_app_distribution.id
    Region         = "Global"
  }
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  ok_actions          = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
}


#----------------------------------#
#--- Alarms based on dlq events ---#
#----------------------------------#
resource "aws_cloudwatch_metric_alarm" "policy_dlq_alarm" {
  alarm_name          = "${var.project_name}-policy-dlq-not-empty"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Policy DLQ has messages — check failed event processing!"

  dimensions = {
    QueueName = aws_sqs_queue.policy_dlq.name
  }

  alarm_actions = [aws_sns_topic.alarm_sns_topic.arn]
}

resource "aws_cloudwatch_metric_alarm" "claims_dlq_alarm" {
  alarm_name          = "${var.project_name}-claims-dlq-not-empty"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Claims DLQ has messages — check failed event processing!"

  dimensions = {
    QueueName = aws_sqs_queue.claim_queue.name
  }

  alarm_actions = [aws_sns_topic.alarm_sns_topic.arn]
}

#----------------------------------------------------#
#--- Alarms based on cloudtrail-management-events ---#
#----------------------------------------------------#
resource "aws_cloudwatch_log_metric_filter" "failed_login_attempts" {
  name           = "FailedLoginAttempts"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  pattern        = "{ ($.eventName = \"ConsoleLogin\") && ($.errorMessage = \"Failed authentication\") }"

  metric_transformation {
    name      = "FailedLoginCount"
    namespace = "SecurityMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "failed_login_alarm" {
  alarm_name          = "Failed-Login-Attempts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "FailedLoginCount"
  namespace           = "SecurityMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 2
  alarm_description   = <<EOF
  Alarm:       Failed-Login-Attempts
  Metric:      FailedLoginCount
  Threshold:   Triggers when 2 failed login attempts in 5 min occur
  Region:      ${var.region}
  Events:      AWS CloudTrail Management events
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
}

resource "aws_cloudwatch_log_metric_filter" "root_account_usage" {
  name           = "RootAccountUsage"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  pattern        = "{ $.userIdentity.type = \"Root\" }"

  metric_transformation {
    name      = "RootAccountUsageCount"
    namespace = "SecurityMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "root_account_alarm" {
  alarm_name          = "Root-Account-Usage"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "RootAccountUsageCount"
  namespace           = "SecurityMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = <<EOF
  Alarm:     Root-Account-Usage
  Metric:    RootAccountUsageCount
  Threshold: Triggers when the root account is used
  Region:    ${var.region}
  Events:    AWS CloudTrail Management events
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
}

resource "aws_cloudwatch_log_metric_filter" "cloudtrail_deletion" {
  name           = "CloudTrailDeletion"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  pattern        = "{ ($.eventName = \"DeleteTrail\") || ($.eventName = \"StopLogging\") }"

  metric_transformation {
    name      = "CloudTrailDeletionCount"
    namespace = "SecurityMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "cloudtrail_deletion_alarm" {
  alarm_name          = "CloudTrail-Deletion"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CloudTrailDeletionCount"
  namespace           = "SecurityMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = <<EOF
  Alarm:     CloudTrail-Deletion
  Metric:    CloudTrailDeletionCount
  Threshold: Triggers when CloudTrail logging is disabled.
  Region:    ${var.region}
  Events:    AWS CloudTrail Management events
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
}

resource "aws_cloudwatch_log_metric_filter" "unauthorized_s3_access" {
  name           = "UnauthorizedS3Access"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  pattern        = "{ ($.eventName = \"GetObject\") && ($.errorCode = \"AccessDenied\") }"

  metric_transformation {
    name      = "UnauthorizedS3AccessCount"
    namespace = "SecurityMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "unauthorized_s3_access_alarm" {
  alarm_name          = "Unauthorized-S3-Access"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "UnauthorizedS3AccessCount"
  namespace           = "SecurityMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = <<EOF
  Alarm:     Unauthorized-S3-Access
  Metric:    UnauthorizedS3AccessCount
  Threshold: Triggers when an unauthorized user tries to access S3.
  Region:    ${var.region}
  Events:    AWS CloudTrail Management events
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
}

resource "aws_cloudwatch_log_metric_filter" "iam_changes_alarm" {
  name           = "IAMChanges"
  pattern        = "{ ($.eventSource = \"iam.amazonaws.com\") && ($.eventName = \"CreateUser\" || $.eventName = \"DeleteUser\" || $.eventName = \"CreateRole\" || $.eventName = \"DeleteRole\" || $.eventName = \"CreatePolicy\" || $.eventName = \"DeletePolicy\" || $.eventName = \"AttachUserPolicy\" || $.eventName = \"DetachUserPolicy\" || $.eventName = \"AttachRolePolicy\" || $.eventName = \"DetachRolePolicy\") }"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  metric_transformation {
    name      = "IAMChangesCount"
    namespace = "CloudTrailMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "iam_changes_alarm" {
  alarm_name          = "IAMChangesHigh"
  namespace           = "CloudTrailMetrics"
  metric_name         = "IAMChangesCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 3
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  alarm_description   = <<EOF
  Alarm:     IAMChangesHigh
  Metric:    IAMChangesCount
  Threshold: Alarm when IAM changes are detected in CloudTrail
  Region:    ${var.region}
  Events:    AWS CloudTrail Management events
  EOF
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
  tags = {
    Name    = "${var.project_name}-iam-changes-alarm"
    Project = var.project_name
  }
}

resource "aws_cloudwatch_log_metric_filter" "security_group_changes" {
  name           = "${var.project_name}-SecurityGroupChanges"
  pattern        = "{ ($.eventSource = \"ec2.amazonaws.com\") && ($.eventName = \"AuthorizeSecurityGroupIngress\" || $.eventName = \"AuthorizeSecurityGroupEgress\" || $.eventName = \"RevokeSecurityGroupIngress\" || $.eventName = \"RevokeSecurityGroupEgress\" || $.eventName = \"CreateSecurityGroup\" || $.eventName = \"DeleteSecurityGroup\") }"
  log_group_name = aws_cloudwatch_log_group.cloudtrail_log_group.name
  metric_transformation {
    name      = "SecurityGroupChangesCount"
    namespace = "CloudTrailMetrics"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "security_group_changes_alarm" {
  alarm_name          = "SecurityGroupChangesHigh"
  namespace           = "CloudTrailMetrics"
  metric_name         = "SecurityGroupChangesCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 3
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  alarm_description   = "Alarm when security group changes are detected in CloudTrail"
  alarm_actions       = [aws_sns_topic.alarm_sns_topic.arn]
  treat_missing_data  = "notBreaching"
  tags = {
    Name    = "${var.project_name}-security-group-changes-alarm"
    Project = var.project_name
  }
}