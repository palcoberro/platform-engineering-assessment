variable "region" {
  default = "eu-central-1"
}

variable "stage" {
  default = "production"
}

variable "us_region" {
  default = "us-east-1"
}

variable "account_id" {
  default = "01234567890"
}

variable "domain_name" {
  default = "allianz-assignment.com"
}

variable "api_domain_name" {
  default = "api.allianz-assignment.com"
}

variable "auth_domain_name" {
  default = "auth.allianz-assignment.com"
}

variable "project_name" {
  default = "allianz-assignment"
}

variable "vpc_cidr_blocks" {
  default = "10.1.0.0/16"
}

variable "public_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
}

data "aws_availability_zones" "regional_az" {
  state = "available"
}

variable "private_subnet_cidr_blocks" {
  default = ["10.1.101.0/24", "10.1.102.0/24", "10.1.103.0/24"]
}

variable "isolated_private_subnet_cidr_blocks" {
  default = ["10.1.201.0/24", "10.1.202.0/24", "10.1.203.0/24"]
}

variable "ecr_repos" {
  type    = list(string)
  default = ["policies", "claims", "notifications", "authentication"]
}

variable "redis_port" {
  default = 6379
}

variable "admin_email" {
  type        = string
  default     = "admin@example.com"
}

variable "ecs_services" {
  type    = list(string)
  default = ["authentication-svc", "claims-svc", "policies-svc",
             "notifications-svc"]
}

# ----------------------------------------------------------------
# Connections between AWS & Git repository (git_connection,
# git_connection_frontend, git_connection_backend).
# The connections have been created manually and imported with data.
# ----------------------------------------------------------------
data "aws_codestarconnections_connection" "git_connection" {
  name  = "terraform-repository-connection"
}

data "aws_codestarconnections_connection" "git_connection_frontend" {
  name  = "app-frontend-connection"
}

data "aws_codestarconnections_connection" "git_connection_backend" {
  name  = "app-backend-connection"
}

variable "source_branch" {
  type        = string
  default     = "master"
}

variable "tfstate_bucket" {
  type        = string
  default     = "terraform-state"
}

variable "tfstate_key" {
  type    = string
  default = "state/terraform.tfstate"
}