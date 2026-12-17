output "cloudtrail_name" {
  description = "Account-level CloudTrail trail name"
  value       = try(aws_cloudtrail.account[0].name, null)
}

output "cloudtrail_arn" {
  description = "Account-level CloudTrail trail ARN"
  value       = try(aws_cloudtrail.account[0].arn, null)
}

output "audit_bucket_name" {
  description = "CloudTrail audit log S3 bucket"
  value       = try(aws_s3_bucket.cloudtrail[0].bucket, null)
}

output "audit_log_group_name" {
  description = "CloudWatch log group for CloudTrail audit events"
  value       = try(aws_cloudwatch_log_group.cloudtrail[0].name, null)
}

output "global_security_rule_names" {
  description = "Global EventBridge security rule names"

  value = {
    for key, rule in aws_cloudwatch_event_rule.global_security :
    key => rule.name
  }
}

output "regional_security_rule_names" {
  description = "Regional EventBridge security rule names"

  value = {
    for key, rule in aws_cloudwatch_event_rule.regional_security :
    key => rule.name
  }
}