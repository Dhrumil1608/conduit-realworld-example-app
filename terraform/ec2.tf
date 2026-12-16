# Upload the public SSH key to AWS.
# The private key remains on the local computer.
resource "aws_key_pair" "app" {
  key_name   = "${local.common_name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))

  tags = {
    Name = "${local.common_name}-key"
  }
}

# Find the latest Ubuntu 22.04 LTS AMI from Canonical.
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
  subnet_id              = module.networking.public_subnet_ids[0]
  vpc_security_group_ids = [module.security_groups.ec2_security_group_id]
  key_name               = aws_key_pair.app.key_name

  iam_instance_profile = aws_iam_instance_profile.ec2.name
  depends_on = [
    aws_iam_role_policy_attachment.ec2_ssm,
    aws_iam_role_policy_attachment.ec2_cloudwatch,
    aws_iam_role_policy.ec2_secrets,
    aws_iam_role_policy.ec2_ecr_pull,
    aws_iam_role_policy.ec2_parameters,
    module.networking
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size_gb
    volume_type = "gp3"
    encrypted   = true
  }


  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    aws_region   = var.aws_region
    environment  = local.environment
    project_name = var.project_name

    cloudwatch_agent_config = templatefile("${path.module}/templates/cloudwatch-agent.json.tftpl", {
      nginx_access_log_group = aws_cloudwatch_log_group.monitoring["nginx_access"].name
      nginx_error_log_group  = aws_cloudwatch_log_group.monitoring["nginx_error"].name
      app_output_log_group   = aws_cloudwatch_log_group.monitoring["app_output"].name
      app_error_log_group    = aws_cloudwatch_log_group.monitoring["app_error"].name
      bootstrap_log_group    = aws_cloudwatch_log_group.monitoring["bootstrap"].name
    })
  })


  user_data_replace_on_change = true

  # Temporarily preserve the existing EC2 instance during
  # Phase 3 CI/CD stabilization.
  #
  # The updated bootstrap template will be used for new instances.
  # Remove this protection only during an explicitly approved
  # instance replacement or infrastructure rebuild.
  lifecycle {
    ignore_changes = [
      user_data
    ]
  }

  tags = {
    Name = "${local.common_name}-app"
    App  = var.project_name
  }
}

# Allocate and associate a static public IPv4 address.
resource "aws_eip" "app" {
  domain   = "vpc"
  instance = aws_instance.app.id

  tags = {
    Name = "${local.common_name}-eip"
  }
}
