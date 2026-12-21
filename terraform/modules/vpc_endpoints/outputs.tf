output "s3_endpoint_id" {
  description = "Amazon S3 gateway endpoint ID"
  value       = aws_vpc_endpoint.s3.id
}

output "secretsmanager_endpoint_id" {
  description = "Secrets Manager interface endpoint ID"
  value       = try(aws_vpc_endpoint.secretsmanager[0].id, null)
}

output "endpoint_security_group_id" {
  description = "Interface endpoint security group ID"
  value       = try(aws_security_group.endpoints[0].id, null)
}