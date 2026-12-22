variable "common_name" {
  description = "Common resource naming prefix"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC containing the security groups"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "Administrator IPv4 CIDR permitted to access EC2 via SSH"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr))
    error_message = "Provide a valid IPv4 CIDR block."
  }
}