# Upload the public SSH key to AWS.
resource "aws_key_pair" "app" {
  key_name   = "${var.common_name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))

  tags = {
    Name = "${var.common_name}-key"
  }
}

# Find the Ubuntu AMI.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = [var.ami_owner_id]

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Conduit application EC2 instance.
resource "aws_instance" "app" {
  ami                    = var.ami_id != null ? var.ami_id : data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.ec2_security_group_id]
  key_name               = aws_key_pair.app.key_name

  iam_instance_profile = var.instance_profile_name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size_gb
    volume_type = "gp3"
    encrypted   = true

    tags = var.common_tags
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    aws_region   = var.aws_region
    environment  = var.environment
    project_name = var.project_name

    cloudwatch_agent_config = templatefile("${path.module}/templates/cloudwatch-agent.json.tftpl", {
      nginx_access_log_group = var.log_group_names["nginx_access"]
      nginx_error_log_group  = var.log_group_names["nginx_error"]
      app_output_log_group   = var.log_group_names["app_output"]
      app_error_log_group    = var.log_group_names["app_error"]
      bootstrap_log_group    = var.log_group_names["bootstrap"]
    })
  })

  user_data_replace_on_change = true

  # Preserve the existing instance during infrastructure refactoring.
  # Updated bootstrap configuration applies to newly created instances.
  lifecycle {
    ignore_changes = [
      user_data
    ]
  }

  tags = {
    Name = "${var.common_name}-app"
    App  = var.project_name
  }
}

# Allocate and associate a static public IPv4 address.
resource "aws_eip" "app" {
  domain   = "vpc"
  instance = aws_instance.app.id

  tags = {
    Name = "${var.common_name}-eip"
  }
}