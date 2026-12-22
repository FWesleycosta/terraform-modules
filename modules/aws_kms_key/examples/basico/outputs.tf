output "key_arn" {
  description = "ARN da chave criada."
  value       = module.aws_kms_key.arn
}
