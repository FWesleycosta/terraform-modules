output "oidc_provider_arn" {
  description = "ARN do OIDC Provider criado."
  value       = module.aws_iam_openid_connect_provider.arn
}

output "trust_policy_json" {
  description = "Trust policy de exemplo que aceita tokens do issuer."
  value       = data.aws_iam_policy_document.trust.json
}
