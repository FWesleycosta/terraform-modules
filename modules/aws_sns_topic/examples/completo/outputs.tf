output "topico_fifo_arn" {
  description = "ARN do tópico FIFO criado."
  value       = module.topico_fifo.arn
}

output "topico_padrao_arn" {
  description = "ARN do tópico padrão criado."
  value       = module.topico_padrao.arn
}
