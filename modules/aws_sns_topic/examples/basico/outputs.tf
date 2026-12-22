output "topic_arn" {
  description = "ARN do tópico criado."
  value       = module.aws_sns_topic.arn
}
