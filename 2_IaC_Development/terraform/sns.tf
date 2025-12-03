# --------------------------------- #
# --- Message Streaming Service --- #
# --------------------------------- #
resource "aws_sns_topic" "policy_events" {
  name = "${var.project_name}-policy-events"
}

resource "aws_sns_topic" "claim_events" {
  name = "${var.project_name}-claim-events"
}

resource "aws_sns_topic" "notification_events" {
  name = "${var.project_name}-notification-events"
}

resource "aws_sns_topic_subscription" "policy_sqs_subscription" {
  topic_arn = aws_sns_topic.policy_events.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.policy_queue.arn
}

resource "aws_sns_topic_subscription" "claim_sqs_subscription" {
  topic_arn = aws_sns_topic.claim_events.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.claim_queue.arn
}

# ---------------------------------- #
# --- SNS for Monitoring process --- #
# ---------------------------------- #
resource "aws_sns_topic" "alarm_sns_topic" {
  name          = "Alarm-topic"
  display_name  = "Monitoring-Alarm"
}

resource "aws_sns_topic_subscription" "alarm_sns_subscription" {
  topic_arn = aws_sns_topic.alarm_sns_topic.arn
  protocol  = "email"
  endpoint  = var.admin_email
}

# ------------------------------------------- #
# --- SNS for Terraform Pipeline Approval --- #
# ------------------------------------------- #
resource "aws_sns_topic" "sns_terraform_approval_topic" {
  name         = "sns-terraform-approval-topic"
  display_name = "Terraform init plan Approval Notification"
}

resource "aws_sns_topic_subscription" "sns_terraform_approval_subscription" {
  topic_arn = aws_sns_topic.sns_terraform_approval_topic.arn
  protocol  = "email"
  endpoint  = var.admin_email
}