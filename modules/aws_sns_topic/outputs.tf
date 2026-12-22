output "arn" {
  description = "ARN do tópico (vai em assinaturas, alarmes e nas policies de quem publica)."
  value       = aws_sns_topic.this.arn
}

output "name" {
  description = "Nome do tópico."
  value       = aws_sns_topic.this.name
}
