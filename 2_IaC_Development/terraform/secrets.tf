resource "random_password" "master_password" {
  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "docdb_password" {
  name                    = "${var.project_name}-docdb-cluster-master-password"
  description             = "Master password for DocumentDB cluster"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "docdb_password" {
  secret_id     = aws_secretsmanager_secret.docdb_password.id
  secret_string = random_password.master_password.result
}

# -------------------------------------------------------------------------
# Manually created secret in AWS Secrets Manager
#
# It is assumed that the secret named "terraform_user_credentials" has
# already been created manually in AWS Secrets Manager with keys:
# AWS_ACCESS_KEY_ID
# AWS_SECRET_ACCESS_KEY
# --------------------------------------------------------------------------
data "aws_secretsmanager_secret" "terraform_user_credentials" {
  name  = "terraform_user_credentials"
}
