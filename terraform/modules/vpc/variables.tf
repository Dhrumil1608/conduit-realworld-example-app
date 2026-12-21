variable "common_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "ssh_allowed_cidr" {
  type = string
}

variable "enable_dev_resources" {
  type = bool
}

variable "aws_region" {
  type = string
}

variable "enable_secretsmanager_endpoint" {
  type = bool
}
