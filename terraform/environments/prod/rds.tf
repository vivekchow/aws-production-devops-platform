# ============================================================
# TaskFlow Production - Amazon RDS PostgreSQL
# ============================================================

resource "aws_db_subnet_group" "taskflow" {
  name        = "taskflow-prod-db-subnets"
  description = "Private database subnets for TaskFlow"

  subnet_ids = [
    aws_subnet.db_private_a.id,
    aws_subnet.db_private_b.id
  ]

  tags = {
    Name        = "taskflow-prod-db-subnets"
    Project     = "TaskFlow"
    Environment = "prod"
  }
}

resource "aws_db_instance" "taskflow" {
  identifier = "taskflow-prod-postgres"

  engine         = "postgres"
  instance_class = "db.t3.micro"

  db_name  = "taskflow_db"
  username = "taskflow_admin"

  # AWS generates and manages the master password in Secrets Manager.
  manage_master_user_password = true

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  port                   = 5432
  db_subnet_group_name   = aws_db_subnet_group.taskflow.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  multi_az                   = false
  backup_retention_period    = 7
  auto_minor_version_upgrade = true
  deletion_protection        = false
  skip_final_snapshot        = true
  final_snapshot_identifier  = null

  tags = {
    Name        = "taskflow-prod-postgres"
    Project     = "TaskFlow"
    Environment = "prod"
  }
}
