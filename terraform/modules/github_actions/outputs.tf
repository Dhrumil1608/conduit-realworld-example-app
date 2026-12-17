output "github_actions_role_arn" {
  description = "IAM role assumed by GitHub Actions using OIDC"
  value       = aws_iam_role.github_actions.arn
}

output "github_oidc_provider_arn" {
  description = "Account-level GitHub OIDC provider ARN"
  value       = local.github_oidc_provider_arn
}

output "ssm_deploy_document" {
  description = "SSM document used for backend container deployment"
  value       = aws_ssm_document.deploy_container.name
}
