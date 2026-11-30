variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "rds_instance_id" {
  description = "The RDS PostgreSQL instance identifier to monitor"
  type        = string
}

variable "eks_cluster_name" {
  description = "The EKS cluster name to monitor"
  type        = string
}

variable "alert_email" {
  description = "Email address for receiving CloudWatch operational alerts"
  type        = string
  default     = "devops-alerts@shopnest.local"
}
