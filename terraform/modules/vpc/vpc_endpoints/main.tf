# Amazon S3 gateway endpoint.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = var.route_table_ids

  tags = {
    Name = "${var.common_name}-s3-endpoint"
  }
}

# Dedicated security group for interface endpoints.
resource "aws_security_group" "endpoints" {
  count = var.enable_secretsmanager_endpoint ? 1 : 0

  name        = "${var.common_name}-endpoints-sg"
  description = "Allow HTTPS from the application EC2 security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTPS from application EC2"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [var.ec2_security_group_id]
  }

  tags = {
    Name = "${var.common_name}-endpoints-sg"
  }
}

# Temporary Secrets Manager interface endpoint.
resource "aws_vpc_endpoint" "secretsmanager" {
  count = var.enable_secretsmanager_endpoint ? 1 : 0

  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    var.private_subnet_id
  ]

  security_group_ids = [
    aws_security_group.endpoints[0].id
  ]

  tags = {
    Name = "${var.common_name}-secretsmanager-endpoint"
  }
}