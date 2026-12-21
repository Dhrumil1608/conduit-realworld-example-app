output "cloudtrail_name" {
  description = "Account-level CloudTrail trail name"
  value       = module.security.cloudtrail_name
}

output "cloudtrail_arn" {
  description = "Account-level CloudTrail trail ARN"
  value       = module.security.cloudtrail_arn
}

output "audit_bucket_name" {
  description = "CloudTrail audit log S3 bucket"
  value       = module.security.audit_bucket_name
}

output "audit_log_group_name" {
  description = "CloudWatch log group for CloudTrail audit events"
  value       = module.security.audit_log_group_name
}

output "global_security_rule_names" {
  description = "Global EventBridge security rule names"
  value       = module.security.global_security_rule_names
}

output "regional_security_rule_names" {
  description = "Regional EventBridge security rule names"
  value       = module.security.regional_security_rule_names
}

output "budget_name" {
  description = "Account-level monthly AWS budget name"
  value       = module.cost_management.budget_name
}

output "budget_amount" {
  description = "Configured monthly budget amount"
  value       = module.cost_management.budget_amount
}

output "budget_currency" {
  description = "AWS budget currency"
  value       = module.cost_management.budget_currency
}
