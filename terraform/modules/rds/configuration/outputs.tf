output "db_secret_name" {
  description = "Database credentials secret name"
  value       = aws_secretsmanager_secret.db.name
}

output "db_secret_arn" {
  description = "Database credentials secret ARN"
  value       = aws_secretsmanager_secret.db.arn
}

output "app_secret_name" {
  description = "Application JWT secret name"
  value       = aws_secretsmanager_secret.app.name
}

output "app_secret_arn" {
  description = "Application JWT secret ARN"
  value       = aws_secretsmanager_secret.app.arn
}