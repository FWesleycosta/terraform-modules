output "policy_arn" {
  description = "ARN da policy criada."
  value       = module.aws_iam_policy.arn
}
