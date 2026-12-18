variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "project_name" {
  description = "Application project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key"
  type        = string
}

variable "ami_owner_id" {
  description = "Ubuntu AMI owner account ID"
  type        = string
}

variable "ami_name_filter" {
  description = "Ubuntu AMI name filter"
  type        = string
}

variable "ami_id" {
  description = "Optional explicitly selected AMI ID"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet for the application instance"
  type        = string
}

variable "ec2_security_group_id" {
  description = "Application EC2 security group ID"
  type        = string
}

variable "instance_profile_name" {
  description = "EC2 IAM instance profile name"
  type        = string
}

variable "root_volume_size_gb" {
  description = "EC2 root volume size in GiB"
  type        = number
}

variable "log_group_names" {
  description = "CloudWatch log group names used by the application instance"
  type        = map(string)
}

variable "common_tags" {
  description = "Common cost allocation tags for compute storage resources"
  type        = map(string)
}