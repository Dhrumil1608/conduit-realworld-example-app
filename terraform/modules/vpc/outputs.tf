output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.networking.private_subnet_ids
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.networking.internet_gateway_id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = module.networking.public_route_table_id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = module.networking.private_route_table_id
}

output "ec2_security_group_id" {
  description = "Security group ID for the application EC2 instance"
  value       = module.security_groups.ec2_security_group_id
}

output "rds_security_group_id" {
  description = "Security group ID for the PostgreSQL database"
  value       = module.security_groups.rds_security_group_id
}

output "s3_endpoint_id" {
  description = "Amazon S3 gateway endpoint ID"
  value       = try(module.vpc_endpoints[0].s3_endpoint_id, null)
}

output "secretsmanager_endpoint_id" {
  description = "Secrets Manager interface endpoint ID"
  value       = try(module.vpc_endpoints[0].secretsmanager_endpoint_id, null)
}

output "endpoint_security_group_id" {
  description = "Interface endpoint security group ID"
  value       = try(module.vpc_endpoints[0].endpoint_security_group_id, null)
}
