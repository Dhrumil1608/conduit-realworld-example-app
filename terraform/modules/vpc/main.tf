module "networking" {
  source = "./networking"

  common_name          = var.common_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "security_groups" {
  source = "./security_groups"

  common_name      = var.common_name
  vpc_id           = module.networking.vpc_id
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "vpc_endpoints" {
  count  = var.enable_dev_resources ? 1 : 0
  source = "./vpc_endpoints"

  common_name = var.common_name
  aws_region  = var.aws_region
  vpc_id      = module.networking.vpc_id

  route_table_ids = [
    module.networking.public_route_table_id,
    module.networking.private_route_table_id
  ]

  private_subnet_id     = module.networking.private_subnet_ids[0]
  ec2_security_group_id = module.security_groups.ec2_security_group_id

  enable_secretsmanager_endpoint = var.enable_secretsmanager_endpoint
}
