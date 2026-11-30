output "vpc_id" {
  description = "The VPC ID"
  value       = module.networking.vpc_id
}

output "eks_cluster_name" {
  description = "The EKS cluster name"
  value       = module.eks.cluster_id
}

output "eks_cluster_endpoint" {
  description = "EKS API server endpoint"
  value       = module.eks.cluster_endpoint
}

output "rds_endpoint" {
  description = "PostgreSQL RDS connection endpoint"
  value       = module.rds.endpoint
}

output "ecr_backend_url" {
  description = "Backend ECR repository URL"
  value       = module.ecr.backend_repository_url
}

output "ecr_frontend_url" {
  description = "Frontend ECR repository URL"
  value       = module.ecr.frontend_repository_url
}

output "github_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions CI/CD"
  value       = module.iam.github_deploy_role_arn
}
