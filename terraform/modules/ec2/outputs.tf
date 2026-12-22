output "instance_id" {
  description = "EC2 instance ID"
  value       = module.compute.instance_id
}

output "instance_arn" {
  description = "EC2 instance ARN"
  value       = module.compute.instance_arn
}

output "instance_public_dns" {
  description = "EC2 instance public DNS"
  value       = module.compute.instance_public_dns
}

output "elastic_ip" {
  description = "Application Elastic IP address"
  value       = module.compute.elastic_ip
}

output "eip_public_dns" {
  description = "Elastic IP public DNS"
  value       = module.compute.eip_public_dns
}

output "key_pair_name" {
  description = "Application SSH key pair name"
  value       = module.compute.key_pair_name
}

output "role_name" {
  description = "Application EC2 IAM role name"
  value       = module.iam.role_name
}

output "instance_profile_name" {
  description = "Application EC2 instance profile name"
  value       = module.iam.instance_profile_name
}
