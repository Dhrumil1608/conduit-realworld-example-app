variable "common_tags" {
  type = map(string)
}

variable "common_name" {
  type = string
}

variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "ssh_public_key_path" {
  type = string
}

variable "ami_owner_id" {
  type = string
}

variable "ami_name_filter" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "root_volume_size_gb" {
  type = number
}

variable "public_subnet_id" {
  type = string
}

variable "ec2_security_group_id" {
  type = string
}

variable "log_group_names" {
  type = map(string)
}

variable "partition" {
  type = string
}

variable "account_id" {
  type = string
}

variable "db_secret_arn" {
  type = string
}

variable "app_secret_arn" {
  type = string
}

variable "ecr_repository_arn" {
  type = string
}

variable "enable_dev_resources" {
  type = bool
}

variable "aws_partition" {
  type = string
}

variable "db_identifier" {
  type = string
}
