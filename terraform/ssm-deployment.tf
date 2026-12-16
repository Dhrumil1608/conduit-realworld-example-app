
resource "aws_ssm_document" "deploy_container" {
  name            = "${local.common_name}-deploy-container"
  document_type   = "Command"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Conduit backend container deployment"

    parameters = {
      ImageTag = {
        type              = "String"
        description       = "Immutable ECR release tag"
        interpolationType = "ENV_VAR"
        allowedPattern    = "^(phase8-v2|[0-9a-f]{40})$"
      }

      Mode = {
        type              = "String"
        description       = "Validate or deploy the application"
        default           = "validate"
        interpolationType = "ENV_VAR"
        allowedValues     = ["validate", "deploy"]
      }
    }

    mainSteps = [
      {
        action = "aws:runShellScript"
        name   = "deployContainer"

        precondition = {
          StringEquals = ["platformType", "Linux"]
        }

        inputs = {
          timeoutSeconds = "900"

          runCommand = [
            "set -eu",
            "umask 077",
            "tmp=$(mktemp /usr/local/sbin/conduit-deploy.XXXXXX)",
            "trap 'rm -f \"$tmp\"' EXIT",
            "printf '%s' '${base64encode(replace(file("${path.module}/../scripts/deploy-container.sh"), "\r\n", "\n"))}' | base64 -d > \"$tmp\"",
            "bash -n \"$tmp\"",
            "chown root:root \"$tmp\"",
            "chmod 700 \"$tmp\"",
            "mv -f \"$tmp\" /usr/local/sbin/conduit-deploy-container",
            "exec /bin/bash /usr/local/sbin/conduit-deploy-container '${var.aws_region}' '${local.environment}' '${var.project_name}' '${aws_ecr_repository.backend.repository_url}' \"$SSM_ImageTag\" \"$SSM_Mode\""
          ]
        }
      }
    ]
  })

  tags = {
    Name = "${local.common_name}-deploy-container"
  }
}

data "aws_iam_policy_document" "github_actions_ssm" {

  statement {
    sid    = "ExecuteConduitDeploymentDocument"
    effect = "Allow"

    actions = [
      "ssm:SendCommand"
    ]

    resources = [
      aws_ssm_document.deploy_container.arn,
      module.compute.instance_arn
    ]
  }

  statement {
    sid    = "ReadDeploymentCommandStatus"
    effect = "Allow"

    actions = [
      "ssm:GetCommandInvocation",
      "ec2:DescribeInstances"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "github_actions_ssm" {
  name   = "${local.common_name}-github-actions-ssm"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_ssm.json
}

output "ssm_deploy_document" {
  description = "SSM document used for backend container deployment"
  value       = aws_ssm_document.deploy_container.name
}
