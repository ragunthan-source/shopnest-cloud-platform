# DB Subnet Group across isolated database subnets
resource "aws_db_subnet_group" "main" {
  name        = "shopnest-db-subnet-group-${var.environment}"
  description = "Subnet group for ShopNest RDS database"
  subnet_ids  = var.private_db_subnet_ids

  tags = {
    Name        = "shopnest-db-subnet-group-${var.environment}"
    Environment = var.environment
  }
}

# DB Parameter Group for PostgreSQL 16
resource "aws_db_parameter_group" "pg16" {
  name        = "shopnest-pg16-params-${var.environment}"
  family      = "postgres16"
  description = "Custom parameter group for ShopNest PostgreSQL 16"

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "500" # Log queries taking more than 500ms
  }

  tags = {
    Name        = "shopnest-pg16-params-${var.environment}"
    Environment = var.environment
  }
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "main" {
  identifier = "shopnest-postgres-${var.environment}"

  engine                = "postgres"
  engine_version        = "16.3"
  instance_class        = var.instance_class
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  db_name  = var.database_name
  username = var.admin_username
  password = var.admin_password
  port     = 5432

  multi_az               = var.multi_az
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.rds_security_group_id]
  parameter_group_name   = aws_db_parameter_group.pg16.name

  backup_retention_period    = var.backup_retention_period
  backup_window              = "03:00-04:00"
  maintenance_window         = "Sun:04:30-Sun:05:30"
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  deletion_protection        = var.deletion_protection
  skip_final_snapshot        = !var.deletion_protection
  final_snapshot_identifier  = "shopnest-postgres-${var.environment}-final-snapshot"

  tags = {
    Name        = "shopnest-postgres-${var.environment}"
    Environment = var.environment
  }
}
