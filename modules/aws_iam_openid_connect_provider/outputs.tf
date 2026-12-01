output "arn" {
  description = "ARN do OIDC Provider (principal Federated nas trust policies)."
  value       = aws_iam_openid_connect_provider.this.arn
}

output "url" {
  description = "URL do issuer, como informada em var.url."
  value       = var.url
}

output "issuer_host" {
  description = "URL do issuer sem https://, prefixo das chaves de condição nas trust policies (<issuer_host>:aud e <issuer_host>:sub)."
  value       = local.issuer_host
}
