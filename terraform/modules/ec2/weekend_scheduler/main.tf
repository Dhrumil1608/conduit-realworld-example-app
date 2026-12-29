locals {
  schedule_timezone = "Asia/Kolkata"

  stop_expression  = "cron(30 18 ? * FRI *)"
  start_expression = "cron(0 10 ? * MON *)"

  db_arn = "arn:${var.aws_partition}:rds:${var.aws_region}:${var.account_id}:db:${var.db_identifier}"

  schedules = {
    ec2-stop = {
      description = "Stop development EC2 every Friday at 18:30 IST"
      expression  = local.stop_expression
      service     = "ec2:stopInstances"

      input = jsonencode({
        InstanceIds = [var.instance_id]
      })
    }

    ec2-start = {
      description = "Start development EC2 every Monday at 10:00 IST"
      expression  = local.start_expression
      service     = "ec2:startInstances"

      input = jsonencode({
        InstanceIds = [var.instance_id]
      })
    }

    rds-stop = {
      description = "Stop development RDS every Friday at 18:30 IST"
      expression  = local.stop_expression
      service     = "rds:stopDBInstance"

      input = jsonencode({
        DbInstanceIdentifier = var.db_identifier
      })
    }

    rds-start = {
      description = "Start development RDS every Monday at 10:00 IST"
      expression  = local.start_expression
      service     = "rds:startDBInstance"

      input = jsonencode({
        DbInstanceIdentifier = var.db_identifier
      })
    }
  }
}

# Dedicated schedule group.
resource "aws_scheduler_schedule_group" "weekend" {
  name = "${var.common_name}-weekend"
}

# Restricted EventBridge Scheduler execution role.
resource "aws_iam_role" "scheduler" {
  name = "${var.common_name}-weekend-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "scheduler.amazonaws.com"
        }

        Action = "sts:AssumeRole"

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.account_id
            "aws:SourceArn"     = aws_scheduler_schedule_group.weekend.arn
          }
        }
      }
    ]
  })
}

# Grant access only to the designated EC2 and RDS resources.
resource "aws_iam_role_policy" "scheduler" {
  name = "${var.common_name}-weekend-scheduler-policy"
  role = aws_iam_role.scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageDevelopmentEC2"
        Effect = "Allow"

        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances"
        ]

        Resource = var.instance_arn
      },
      {
        Sid    = "ManageDevelopmentRDS"
        Effect = "Allow"

        Action = [
          "rds:StartDBInstance",
          "rds:StopDBInstance"
        ]

        Resource = local.db_arn
      }
    ]
  })
}

# Recurring weekday and weekend cost optimization schedules.
resource "aws_scheduler_schedule" "weekend" {
  for_each = merge(local.schedules, local.weekday_schedules)

  name        = "${var.common_name}-${each.key}"
  group_name  = aws_scheduler_schedule_group.weekend.name
  description = var.environment == "prod" ? replace(each.value.description, "development", "production") : each.value.description

  state                        = "ENABLED"
  schedule_expression          = each.value.expression
  schedule_expression_timezone = local.schedule_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:${var.aws_partition}:scheduler:::aws-sdk:${each.value.service}"
    role_arn = aws_iam_role.scheduler.arn
    input    = each.value.input

    retry_policy {
      maximum_event_age_in_seconds = 900
      maximum_retry_attempts       = 3
    }
  }

  depends_on = [
    aws_iam_role_policy.scheduler
  ]
}