output "arn" {
  description = "ARN do permission set."
  value       = aws_ssoadmin_permission_set.this.arn
}

output "id" {
  description = "ID do permission set no Terraform (<ARN do permission set>,<ARN da instância>)."
  value       = aws_ssoadmin_permission_set.this.id
}

output "name" {
  description = "Nome do permission set."
  value       = aws_ssoadmin_permission_set.this.name
}
