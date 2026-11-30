variable "aws_region" {
  description = "Target AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment identifier"
  type        = string
  default     = "dev"
}

variable "cluster_name" {
  description = "EKS Cluster identifier"
  type        = string
  default     = "shopnest-dev-cluster"
}

variable "github_repo" {
  description = "GitHub repository for OIDC trust scoping (owner/repo)"
  type        = string
  default     = "shopnest-org/shopnest-cloud-platform"
}
