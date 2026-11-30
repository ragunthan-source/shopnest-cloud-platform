variable "aws_region" {
  description = "Target AWS region for deploying infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Globally unique name for the S3 bucket hosting remote Terraform state"
  type        = string
  default     = "shopnest-terraform-state-backend-prod"
}
