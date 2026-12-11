output "arn" {
  description = "ARN da policy (vai em managed_policy_arns ou em permissions_boundary de uma role)."
  value       = aws_iam_policy.this.arn
}

output "name" {
  description = "Nome da policy."
  value       = aws_iam_policy.this.name
}

output "policy_id" {
  description = "ID estável da policy (ANPA...), que muda se ela for recriada com o mesmo nome."
  value       = aws_iam_policy.this.policy_id
}
