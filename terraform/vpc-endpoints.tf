variable "enable_secretsmanager_interface_endpoint" {
  description = "Temporarily enable the Secrets Manager interface endpoint in development"
  type        = bool
  default     = false
}

module "vpc_endpoints" {
  count  = var.environment == "dev" && terraform.workspace == "dev" ? 1 : 0
  source = "./modules/vpc_endpoints"

  common_name = local.common_name
  aws_region  = var.aws_region
  vpc_id      = module.networking.vpc_id

  route_table_ids = [
    module.networking.public_route_table_id,
    module.networking.private_route_table_id
  ]

  private_subnet_id     = module.networking.private_subnet_ids[0]
  ec2_security_group_id = module.security_groups.ec2_security_group_id

  enable_secretsmanager_endpoint = var.enable_secretsmanager_interface_endpoint
}