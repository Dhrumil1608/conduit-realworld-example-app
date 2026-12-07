locals {
  security_account_id = data.aws_caller_identity.current.account_id

  security_trail_name = "${var.project_name}-account-trail"

  security_trail_arn = "arn:aws:cloudtrail:${var.aws_region}:${local.security_account_id}:trail/${local.security_trail_name}"
}

resource "aws_s3_bucket" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  bucket = "${var.project_name}-${local.security_account_id}-cloudtrail"
}

resource "aws_s3_bucket_public_access_block" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  bucket = aws_s3_bucket.cloudtrail[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  bucket = aws_s3_bucket.cloudtrail[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  bucket = aws_s3_bucket.cloudtrail[0].id

  rule {
    id     = "ExpireAuditLogs"
    status = "Enabled"

    filter {}

    expiration {
      days = 90
    }
  }
}

resource "aws_s3_bucket_policy" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  bucket = aws_s3_bucket.cloudtrail[0].id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "CloudTrailAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.cloudtrail[0].arn

        Condition = {
          StringEquals = {
            "aws:SourceArn" = local.security_trail_arn
          }
        }
      },
      {
        Sid    = "CloudTrailWrite"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.cloudtrail[0].arn}/AWSLogs/${local.security_account_id}/*"

        Condition = {
          StringEquals = {
            "aws:SourceArn" = local.security_trail_arn
            "s3:x-amz-acl"  = "bucket-owner-full-control"
          }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"

        Resource = [
          aws_s3_bucket.cloudtrail[0].arn,
          "${aws_s3_bucket.cloudtrail[0].arn}/*"
        ]

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  name              = "/aws/cloudtrail/${var.project_name}-account"
  retention_in_days = 30
}

resource "aws_iam_role" "cloudtrail" {
  count = var.create_account_resources ? 1 : 0

  name = "${var.project_name}-cloudtrail-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "cloudtrail.amazonaws.com"
      }

      Action = "sts:AssumeRole"

      Condition = {
        StringEquals = {
          "aws:SourceArn" = local.security_trail_arn
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "cloudtrail_logs" {
  count = var.create_account_resources ? 1 : 0

  name = "${var.project_name}-cloudtrail-logs"
  role = aws_iam_role.cloudtrail[0].name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]

      Resource = "${aws_cloudwatch_log_group.cloudtrail[0].arn}:log-stream:${local.security_account_id}_CloudTrail_*"
    }]
  })
}

resource "aws_cloudtrail" "account" {
  count = var.create_account_resources ? 1 : 0

  name                          = local.security_trail_name
  s3_bucket_name                = aws_s3_bucket.cloudtrail[0].id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  enable_logging                = true

  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.cloudtrail[0].arn}:*"
  cloud_watch_logs_role_arn  = aws_iam_role.cloudtrail[0].arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  depends_on = [
    aws_s3_bucket_policy.cloudtrail,
    aws_s3_bucket_public_access_block.cloudtrail,
    aws_s3_bucket_server_side_encryption_configuration.cloudtrail,
    aws_iam_role_policy.cloudtrail_logs
  ]
}