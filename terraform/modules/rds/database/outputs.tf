output "db_identifier" {
  description = "RDS database identifier"
  value       = aws_db_instance.main.identifier
}

output "db_endpoint" {
  description = "RDS database endpoint address"
  value       = aws_db_instance.main.address
}

output "db_port" {
  description = "PostgreSQL database port"
  value       = aws_db_instance.main.port
}

output "db_subnet_group_name" {
  description = "RDS database subnet group name"
  value       = aws_db_subnet_group.main.name
}

output "db_password" {
  description = "Database master password for Secrets Manager integration"
  value       = random_password.db.result
  sensitive   = true
}