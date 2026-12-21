output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app.id
}

output "instance_arn" {
  description = "EC2 instance ARN"
  value       = aws_instance.app.arn
}

output "instance_public_dns" {
  description = "EC2 instance public DNS"
  value       = aws_instance.app.public_dns
}

output "elastic_ip" {
  description = "Application Elastic IP address"
  value       = aws_eip.app.public_ip
}

output "eip_public_dns" {
  description = "Elastic IP public DNS"
  value       = aws_eip.app.public_dns
}

output "key_pair_name" {
  description = "Application SSH key pair name"
  value       = aws_key_pair.app.key_name
}