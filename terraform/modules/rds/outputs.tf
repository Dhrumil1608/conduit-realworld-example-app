output "db_identifier" {
  description = "RDS database identifier"
  value       = module.database.db_identifier
}

output "db_endpoint" {
  description = "RDS database endpoint address"
  value       = module.database.db_endpoint
}

output "db_port" {
  description = "PostgreSQL database port"
  value       = module.database.db_port
}

output "db_subnet_group_name" {
  description = "RDS database subnet group name"
  value       = module.database.db_subnet_group_name
}


output "db_secret_name" {
  description = "Database credentials secret name"
  value       = module.configuration.db_secret_name
}

output "db_secret_arn" {
  description = "Database credentials secret ARN"
  value       = module.configuration.db_secret_arn
}

output "app_secret_name" {
  description = "Application JWT secret name"
  value       = module.configuration.app_secret_name
}

output "app_secret_arn" {
  description = "Application JWT secret ARN"
  value       = module.configuration.app_secret_arn
}
