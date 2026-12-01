output "arn" {
  description = "ARN da role (vai no ProviderConfig, no role_arn de um perfil ou na anotação de uma ServiceAccount)."
  value       = aws_iam_role.this.arn
}

output "name" {
  description = "Nome da role."
  value       = aws_iam_role.this.name
}

output "unique_id" {
  description = "ID estável da role (AROA...), que muda se a role for recriada com o mesmo nome."
  value       = aws_iam_role.this.unique_id
}
