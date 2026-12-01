output "role_arn" {
  description = "ARN da role criada."
  value       = module.aws_iam_role.arn
}

output "role_unique_id" {
  description = "ID estável da role."
  value       = module.aws_iam_role.unique_id
}
