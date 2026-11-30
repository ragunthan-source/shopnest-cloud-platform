# KMS Key for EKS Cluster Envelope Encryption (Secrets)
resource "aws_kms_key" "eks" {
  description             = "KMS Key for EKS Secrets Envelope Encryption - ${var.environment}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "shopnest-eks-key-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "eks" {
  name          = "alias/shopnest-eks-${var.environment}"
  target_key_id = aws_kms_key.eks.key_id
}

# KMS Key for EBS Volume Encryption on Worker Nodes
resource "aws_kms_key" "ebs" {
  description             = "KMS Key for EKS Node EBS Volume Encryption - ${var.environment}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "shopnest-ebs-key-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "ebs" {
  name          = "alias/shopnest-ebs-${var.environment}"
  target_key_id = aws_kms_key.ebs.key_id
}

# KMS Key for RDS PostgreSQL Storage Encryption
resource "aws_kms_key" "rds" {
  description             = "KMS Key for RDS PostgreSQL Storage Encryption - ${var.environment}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "shopnest-rds-key-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "rds" {
  name          = "alias/shopnest-rds-${var.environment}"
  target_key_id = aws_kms_key.rds.key_id
}

# AWS Secrets Manager Secret for Database Credentials
resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "shopnest/${var.environment}/rds/credentials"
  kms_key_id              = aws_kms_key.rds.arn
  recovery_window_in_days = 0 # Immediate deletion on destroy for sandbox friendliness

  tags = {
    Name        = "shopnest-db-credentials-${var.environment}"
    Environment = var.environment
  }
}

# Initial placeholder secret value template (real secrets injected by pipeline or admin)
resource "aws_secretsmanager_secret_version" "db_credentials_initial" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "shopnest_admin"
    password = "CHANGE_ME_IN_PRODUCTION_VIA_SECRET_ROTATION"
    engine   = "postgres"
    port     = 5432
    database = "shopnest_db"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
