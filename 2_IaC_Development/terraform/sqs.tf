resource "aws_sqs_queue" "policy_queue" {
  name = "${var.project_name}-policy-queue"
  visibility_timeout_seconds = 60
  message_retention_seconds  = 345600

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.policy_dlq.arn
    maxReceiveCount     = 5
  })
}

resource "aws_sqs_queue" "claim_queue" {
  name = "${var.project_name}-claim-queue"
  visibility_timeout_seconds = 60
  message_retention_seconds  = 345600

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.claim_dlq.arn
    maxReceiveCount     = 5
  })
}

resource "aws_sqs_queue" "policy_dlq" {
  name                      = "${var.project_name}-policy-dlq"
  message_retention_seconds = 1209600 # 14 days
}

resource "aws_sqs_queue" "claim_dlq" {
  name                      = "${var.project_name}-claim-dlq"
  message_retention_seconds = 1209600 # 14 days
}
