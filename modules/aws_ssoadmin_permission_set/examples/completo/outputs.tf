output "permission_set_arn" {
  description = "ARN do permission set criado."
  value       = module.aws_ssoadmin_permission_set.arn
}

output "group_id" {
  description = "ID do grupo vinculado à conta."
  value       = aws_identitystore_group.exemplo.group_id
}
