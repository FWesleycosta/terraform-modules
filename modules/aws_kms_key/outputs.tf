output "arn" {
  description = "ARN da chave (vai no kms_master_key_id de um tópico, no kms_key_arn de um bucket ou em policies do IAM)."
  value       = aws_kms_key.this.arn
}

output "key_id" {
  description = "ID da chave."
  value       = aws_kms_key.this.key_id
}

output "alias_name" {
  description = "Nome do alias, com o prefixo alias/."
  value       = aws_kms_alias.this.name
}

output "alias_arn" {
  description = "ARN do alias."
  value       = aws_kms_alias.this.arn
}
