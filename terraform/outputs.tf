
output "vpc_id" {
  description = "ID of the Conduit VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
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
  description = "Security group ID for the PostgreSQL RDS database"
  value       = module.security_groups.rds_security_group_id
}

output "rds_db_subnet_group_name" {
  description = "DB subnet group name for the PostgreSQL database"
  value       = module.database.db_subnet_group_name
}

output "ec2_iam_role_name" {
  description = "IAM role assigned to the Conduit EC2 instance"
  value       = module.iam.role_name
}

output "ec2_instance_profile_name" {
  description = "Instance profile attached to the Conduit EC2 instance"
  value       = module.iam.instance_profile_name
}

output "db_identifier" {
  description = "RDS PostgreSQL database identifier"
  value       = module.database.db_identifier
}

output "db_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = module.database.db_endpoint
}

output "db_port" {
  description = "RDS PostgreSQL port"
  value       = module.database.db_port
}

output "instance_id" {
  description = "ID of the Conduit application EC2 instance"
  value       = module.compute.instance_id
}

output "elastic_ip" {
  description = "Static public IPv4 address of the EC2 instance"
  value       = module.compute.elastic_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = module.compute.instance_public_dns
}

output "ec2_key_pair_name" {
  description = "AWS key pair name attached to the EC2 instance"
  value       = module.compute.key_pair_name
}

output "frontend_bucket" {
  description = "Name of the private frontend S3 bucket"
  value       = module.frontend.frontend_bucket
}

output "cloudfront_id" {
  description = "ID of the CloudFront distribution"
  value       = module.frontend.cloudfront_id
}

output "cloudfront_url" {
  description = "HTTPS URL of the CloudFront distribution"
  value       = "https://${module.frontend.cloudfront_domain_name}"
}

output "db_secret_name" {
  description = "Name of the database credentials secret"
  value       = module.configuration.db_secret_name
}

output "app_secret_name" {
  description = "Name of the application JWT secret"
  value       = module.configuration.app_secret_name
}

output "backend_ecr_repository_url" {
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
