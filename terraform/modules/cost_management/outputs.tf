output "budget_name" {
  description = "Account-level monthly AWS budget name"
  value       = try(aws_budgets_budget.monthly[0].name, null)
}

output "budget_amount" {
  description = "Configured monthly budget amount"
  value       = try(aws_budgets_budget.monthly[0].limit_amount, null)
}

output "budget_currency" {
  description = "AWS budget currency"
  value       = try(aws_budgets_budget.monthly[0].limit_unit, null)
}