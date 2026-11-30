output "backend_repository_url" {
  description = "The URL of the backend repository"
  value       = aws_ecr_repository.backend.repository_url
}

output "backend_repository_arn" {
  description = "The ARN of the backend repository"
  value       = aws_ecr_repository.backend.arn
}

output "frontend_repository_url" {
  description = "The URL of the frontend repository"
  value       = aws_ecr_repository.frontend.repository_url
}

output "frontend_repository_arn" {
  description = "The ARN of the frontend repository"
  value       = aws_ecr_repository.frontend.arn
}
