output "repository_name" {
  description = "Backend ECR repository name"
  value       = aws_ecr_repository.backend.name
}

output "repository_arn" {
  description = "Backend ECR repository ARN"
  value       = aws_ecr_repository.backend.arn
}

output "repository_url" {
  description = "Private ECR repository URL for the backend image"
  value       = aws_ecr_repository.backend.repository_url
}