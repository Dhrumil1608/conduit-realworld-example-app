locals {
  global_security_patterns = {
    create_iam_user = {
      source        = ["aws.iam"]
      "detail-type" = ["AWS API Call via CloudTrail"]
      detail = {
        eventSource = ["iam.amazonaws.com"]
        eventName   = ["CreateUser"]
      }
    }

    create_access_key = {
      source        = ["aws.iam"]
      "detail-type" = ["AWS API Call via CloudTrail"]
      detail = {
        eventSource = ["iam.amazonaws.com"]
        eventName   = ["CreateAccessKey"]
      }
    }

    attach_user_policy = {
      source        = ["aws.iam"]
      "detail-type" = ["AWS API Call via CloudTrail"]
      detail = {
        eventSource = ["iam.amazonaws.com"]
        eventName   = ["AttachUserPolicy"]
      }
    }

    root_console_login = {
      source        = ["aws.signin"]
      "detail-type" = ["AWS Console Sign In via CloudTrail"]
      detail = {
        eventName = ["ConsoleLogin"]
        userIdentity = {
          type = ["Root"]
        }
      }
    }
  }

  regional_security_patterns = {
    authorize_ingress = {
      source        = ["aws.ec2"]
      "detail-type" = ["AWS API Call via CloudTrail"]
      detail = {
        eventSource = ["ec2.amazonaws.com"]
        eventName   = ["AuthorizeSecurityGroupIngress"]
      }
    }

    revoke_ingress = {
      source        = ["aws.ec2"]
      "detail-type" = ["AWS API Call via CloudTrail"]
      detail = {
        eventSource = ["ec2.amazonaws.com"]
        eventName   = ["RevokeSecurityGroupIngress"]
      }
    }
  }

  all_security_patterns = merge(
    local.global_security_patterns,
    local.regional_security_patterns
  )

  regional_event_bus_arn = "arn:aws:events:${var.aws_region}:${local.security_account_id}:event-bus/default"
}

resource "aws_iam_role" "global_event_forwarder" {
  count = var.create_account_resources ? 1 : 0

  name = "${var.project_name}-global-event-forwarder"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "events.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "global_event_forwarder" {
  count = var.create_account_resources ? 1 : 0

  name = "${var.project_name}-regional-event-delivery"
  role = aws_iam_role.global_event_forwarder[0].name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect   = "Allow"
      Action   = "events:PutEvents"
      Resource = local.regional_event_bus_arn
    }]
  })
}

resource "aws_cloudwatch_event_rule" "global_security" {
  provider = aws.global_events

  for_each = {
    for key, pattern in local.global_security_patterns :
    key => pattern if var.create_account_resources
  }

  name          = "${var.project_name}-${replace(each.key, "_", "-")}"
  event_pattern = jsonencode(each.value)
}

resource "aws_cloudwatch_event_target" "global_security" {
  provider = aws.global_events

  for_each = aws_cloudwatch_event_rule.global_security

  rule      = each.value.name
  target_id = "ForwardToMumbai"
  arn       = local.regional_event_bus_arn
  role_arn  = aws_iam_role.global_event_forwarder[0].arn

  depends_on = [
    aws_iam_role_policy.global_event_forwarder
  ]
}

resource "aws_cloudwatch_event_rule" "regional_security" {
  for_each = {
    for key, pattern in local.all_security_patterns :
    key => pattern if var.create_account_resources
  }

  name          = "${var.project_name}-alert-${replace(each.key, "_", "-")}"
  event_pattern = jsonencode(each.value)
}


resource "aws_cloudwatch_event_target" "security_sns" {
  for_each = aws_cloudwatch_event_rule.regional_security

  rule      = each.value.name
  target_id = "SecurityAlert"
  arn       = aws_sns_topic.alerts.arn

  # Convert raw CloudTrail events into readable security alerts.
  input_transformer {
    input_paths = {
      event = "$.detail.eventName"
      who   = "$.detail.userIdentity.arn"
      ip    = "$.detail.sourceIPAddress"
      time  = "$.time"
    }

    input_template = "\"Security alert: <event> by <who> from <ip> at <time>\""
  }

  depends_on = [
    aws_sns_topic_policy.alerts
  ]
}
