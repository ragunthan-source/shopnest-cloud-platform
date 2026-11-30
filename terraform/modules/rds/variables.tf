variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where RDS is provisioned"
  type        = string
}

variable "private_db_subnet_ids" {
  description = "List of private database subnet IDs"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID for RDS"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS Key ARN for storage encryption"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class (e.g. db.t4g.micro for dev, db.t4g.small for prod)"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GiB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Upper limit for storage autoscaling in GiB"
  type        = number
  default     = 100
}

variable "multi_az" {
  description = "Specifies if the RDS instance is multi-AZ (high availability for prod)"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to retain automated backups (0-35)"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Prevents accidental database deletion"
  type        = bool
  default     = false
}

variable "database_name" {
  description = "The name of the database to create"
  type        = string
  default     = "shopnest_db"
}

variable "admin_username" {
  description = "Master database administrator username"
  type        = string
  default     = "shopnest_admin"
}

variable "admin_password" {
  description = "Master database administrator password (retrieved from Secrets Manager or variable)"
  type        = string
  sensitive   = true
  default     = "DefaultSecureShopNestDevPassword2026!"
}
