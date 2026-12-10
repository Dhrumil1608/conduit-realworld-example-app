
# Trust policy allowing EC2 instances to assume this IAM role.

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM role for the Conduit application EC2 instance.

resource "aws_iam_role" "ec2" {
  name               = "${local.common_name}-ec2-role"
  description        = "IAM role for the Conduit application EC2 instance"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${local.common_name}-ec2-role"
  }
}

# AWS-managed policy for Systems Manager access.

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile makes the IAM role available to EC2.

resource "aws_iam_instance_profile" "ec2" {
  name = "${local.common_name}-ec2-instance-profile"
  role = aws_iam_role.ec2.name

  tags = {
    Name = "${local.common_name}-ec2-instance-profile"
  }
}

# Allow EC2 to retrieve only the Conduit database and app secrets.
data "aws_iam_policy_document" "ec2_secrets" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue"
    ]

    resources = [
      aws_secretsmanager_secret.db.arn,
      aws_secretsmanager_secret.app.arn
    ]
  }
}

# Attach the restricted permissions to the existing EC2 role.
resource "aws_iam_role_policy" "ec2_secrets" {
  name   = "${local.common_name}-secrets-policy"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_secrets.json
}

# Phase 7 - Environment-specific Parameter Store access.

locals {
  app_parameter_path_arn = "arn:${data.aws_partition.current.partition}:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/${var.project_name}/${local.environment}"
}

data "aws_iam_policy_document" "ec2_parameters" {
  statement {
    sid    = "ReadAppParameters"
    effect = "Allow"

    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath"
    ]

    resources = [
      local.app_parameter_path_arn,
      "${local.app_parameter_path_arn}/*"
    ]
  }
  statement {
    sid    = "DenyOtherEnvironmentParameters"
    effect = "Deny"

    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
      "ssm:GetParameterHistory"
    ]

    resources = [
      "arn:${data.aws_partition.current.partition}:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/${var.project_name}/${local.environment == "dev" ? "prod" : "dev"}",
      "arn:${data.aws_partition.current.partition}:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/${var.project_name}/${local.environment == "dev" ? "prod" : "dev"}/*"
    ]
  }
}

resource "aws_iam_role_policy" "ec2_parameters" {
  name   = "${local.common_name}-parameters-policy"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_parameters.json
}
