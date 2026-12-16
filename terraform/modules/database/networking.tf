
# RDS subnet group using private subnets across two Availability Zones.

resource "aws_db_subnet_group" "main" {
  name        = "${var.common_name}-db-subnet-group"
  description = "Private subnet group for the Conduit PostgreSQL database"

  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.common_name}-db-subnet-group"
  }
}
