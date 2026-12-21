variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "aws_region" {
  description = "AWS region for VPC endpoints"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for endpoint creation"
  type        = string
}

variable "route_table_ids" {
  description = "Route tables associated with the S3 gateway endpoint"
  type        = list(string)
}

variable "private_subnet_id" {
  description = "Private subnet for the Secrets Manager interface endpoint"
  type        = string
}

variable "ec2_security_group_id" {
  description = "Security group of the application EC2 instance"
  type        = string
}

variable "enable_secretsmanager_endpoint" {
  description = "Enable the billable Secrets Manager interface endpoint"
  type        = bool
  default     = false
}