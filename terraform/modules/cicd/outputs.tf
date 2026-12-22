output "repository_name" {
  description = "Backend ECR repository name"
  value       = module.ecr.repository_name
}

output "repository_arn" {
  description = "Backend ECR repository ARN"
  value       = module.ecr.repository_arn
}

output "repository_url" {
  description = "Private ECR repository URL for the backend image"
  value       = module.ecr.repository_url
}

output "github_actions_role_arn" {
  description = "IAM role assumed by GitHub Actions using OIDC"
  value       = module.github_actions.github_actions_role_arn
}

output "github_oidc_provider_arn" {
  description = "Account-level GitHub OIDC provider ARN"
  value       = module.github_actions.github_oidc_provider_arn
}

output "ssm_deploy_document" {
  description = "SSM document used for backend container deployment"
  value       = module.github_actions.ssm_deploy_document
}
