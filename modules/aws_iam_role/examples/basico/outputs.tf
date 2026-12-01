output "role_arn" {
  description = "ARN da role criada."
  value       = module.aws_iam_role.arn
}
