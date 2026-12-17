
# Phase 9 - GitHub Actions OIDC authentication and IAM permissions.

locals {
  github_oidc_host = "token.actions.githubusercontent.com"

  github_oidc_subject_prefix = "repo:Dhrumil1608@318499174/conduit-realworld-example-app@1468708797"

  github_oidc_provider_arn = "arn:${var.partition}:iam::${var.account_id}:oidc-provider/${local.github_oidc_host}"
}

# Create the account-level OIDC provider only in the workspace
# responsible for shared AWS account resources.

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_account_resources ? 1 : 0

  url = "https://${local.github_oidc_host}"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  tags = {
    Name        = "${var.project_name}-github-oidc"
    Environment = "account"
  }
}

# Trust only the exact GitHub repository and matching environment.

data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"

      identifiers = [
        local.github_oidc_provider_arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_host}:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_host}:sub"

      values = [
        "${local.github_oidc_subject_prefix}:environment:${var.environment}"
      ]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name                 = "${var.common_name}-github-actions-role"
  description          = "GitHub Actions deployment role for Conduit"
  assume_role_policy   = data.aws_iam_policy_document.github_actions_assume_role.json
  max_session_duration = 3600

  depends_on = [
    aws_iam_openid_connect_provider.github
  ]

  tags = {
    Name = "${var.common_name}-github-actions-role"
  }
}

# GitHub Actions permissions for ECR and frontend deployment.
# SSM deployment permissions will be added when the custom
# deployment document is implemented.

data "aws_iam_policy_document" "github_actions_permissions" {

  statement {
    sid    = "AuthenticateToECR"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ManageBackendImages"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeImages"
    ]

    resources = [
      var.ecr_repository_arn
    ]
  }

  statement {
    sid    = "FrontendBucketAccess"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]

    resources = [
      var.frontend_bucket_arn
    ]
  }

  statement {
    sid    = "FrontendObjectDeployment"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "${var.frontend_bucket_arn}/*"
    ]
  }

  statement {
    sid    = "CloudFrontInvalidation"
    effect = "Allow"

    actions = [
      "cloudfront:CreateInvalidation",
      "cloudfront:GetInvalidation"
    ]

    resources = [
      var.cloudfront_arn
    ]
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "${var.common_name}-github-actions-policy"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_permissions.json
}
