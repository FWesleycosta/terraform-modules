output "id" {
  description = "ID da política (p-...)."
  value       = aws_organizations_policy.this.id
}

output "arn" {
  description = "ARN da política."
  value       = aws_organizations_policy.this.arn
}
