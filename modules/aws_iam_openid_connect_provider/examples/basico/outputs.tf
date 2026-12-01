output "oidc_provider_arn" {
  description = "ARN do OIDC Provider criado."
  value       = module.aws_iam_openid_connect_provider.arn
}
