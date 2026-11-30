output "github_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions OIDC deployment workflow"
  value       = aws_iam_role.github_actions_deploy.arn
}

output "alb_controller_role_arn" {
  description = "IAM Role ARN for AWS Load Balancer Controller IRSA"
  value       = aws_iam_role.aws_load_balancer_controller.arn
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC Identity Provider"
  value       = aws_iam_openid_connect_provider.github.arn
}
