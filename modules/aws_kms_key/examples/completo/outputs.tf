output "chave_dos_alertas_arn" {
  description = "ARN da chave simétrica criada."
  value       = module.chave_dos_alertas.arn
}

output "chave_de_assinatura_alias" {
  description = "Alias da chave de assinatura criada."
  value       = module.chave_de_assinatura.alias_name
}
