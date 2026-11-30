variable "environment" {
  description = "Target environment name (dev, staging, prod)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository in format 'organization/repository' or '*'"
  type        = string
  default     = "shopnest-org/shopnest-cloud-platform"
}

variable "eks_oidc_provider_arn" {
  description = "ARN of the EKS OIDC identity provider"
  type        = string
}

variable "eks_oidc_provider_url" {
  description = "URL of the EKS OIDC identity provider (without https://)"
  type        = string
}
