resource "aws_docdb_cluster" "docdb_cluster" {
  cluster_identifier              = "${var.project_name}-docdb-cluster"
  engine                          = "docdb"
  engine_version                  = "5.0.0"
  master_username                 = "docdbadmin"
  master_password                 = random_password.master_password.result
  db_subnet_group_name            = aws_docdb_subnet_group.docdb_subnet_group.name
  vpc_security_group_ids          = [aws_security_group.docdb_traffic_sg.id]
  backup_retention_period         = 14
  preferred_backup_window         = "07:00-09:00"
  apply_immediately               = true
  skip_final_snapshot             = true
  port                            = 27017
  storage_encrypted               = true
  deletion_protection             = true
  db_cluster_parameter_group_name = aws_docdb_cluster_parameter_group.docdb_parameter_group.name
  enabled_cloudwatch_logs_exports = ["audit", "profiler"]


  tags = {
    Name = "${var.project_name}-docdb-cluster"
  }
}

resource "aws_docdb_cluster_instance" "docdb_instances" {
  count               = 2
  engine              = "docdb"
  identifier          = "docdb-instance-${count.index + 1}"
  cluster_identifier  = aws_docdb_cluster.docdb_cluster.id
  instance_class      = "db.r5.large"
  apply_immediately   = true
}

resource "aws_docdb_subnet_group" "docdb_subnet_group" {
  name       = "docdb-isolated-private-subnet-group"
  subnet_ids = aws_db_subnet_group.isolated_private_subnet_group.id
  tags = {
    Name = "docdb-isolated-private-subnet-group"
  }
}

resource "aws_docdb_cluster_parameter_group" "docdb_parameter_group" {
  family      = "docdb5.0"
  name        = "${var.project_name}-docdb-cluster-params"
  description = "Custom parameters for DocumentDB"

  parameter {
    name  = "tls"
    value = "enabled"
  }

  parameter {
    name  = "audit_logs"
    value = "enabled"
  }

  parameter {
    name  = "profiler"
    value = "enabled"
  }
}