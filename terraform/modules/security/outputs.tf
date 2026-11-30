output "eks_kms_key_arn" {
  description = "ARN of the KMS key for EKS secrets envelope encryption"
  value       = aws_kms_key.eks.arn
}

output "ebs_kms_key_arn" {
  description = "ARN of the KMS key for EBS volume encryption"
  value       = aws_kms_key.ebs.arn
}

output "rds_kms_key_arn" {
  description = "ARN of the KMS key for RDS database encryption"
  value       = aws_kms_key.rds.arn
}

output "db_credentials_secret_arn" {
  description = "ARN of the Secrets Manager secret for RDS credentials"
  value       = aws_secretsmanager_secret.db_credentials.arn
}

output "db_credentials_secret_name" {
  description = "Name of the Secrets Manager secret for RDS credentials"
  value       = aws_secretsmanager_secret.db_credentials.name
}
