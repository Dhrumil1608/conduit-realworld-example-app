
resource "aws_sns_topic" "alerts" {
  name = "${var.common_name}-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_sns_topic_policy" "alerts" {
  arn = aws_sns_topic.alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AccountOwnerAccess"
        Effect = "Allow"

        Principal = {
          AWS = "arn:${var.partition}:iam::${var.account_id}:root"
        }

        Action = [
          "sns:GetTopicAttributes",
          "sns:SetTopicAttributes",
          "sns:AddPermission",
          "sns:RemovePermission",
          "sns:DeleteTopic",
          "sns:Subscribe",
          "sns:ListSubscriptionsByTopic",
          "sns:Publish"
        ]

        Resource = aws_sns_topic.alerts.arn
      },
      {
        Sid    = "AllowCloudWatchAlarms"
        Effect = "Allow"

        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.alerts.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.account_id
          }
        }
      },
      {
        Sid    = "AllowEventBridgeNotifications"
        Effect = "Allow"

        Principal = {
          Service = "events.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.alerts.arn
      },
      {
        Sid    = "AllowAWSBudgetsNotifications"
        Effect = "Allow"

        Principal = {
          Service = "budgets.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.alerts.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:${var.partition}:budgets::${var.account_id}:budget/*"
          }
        }
      }
    ]
  })
}
