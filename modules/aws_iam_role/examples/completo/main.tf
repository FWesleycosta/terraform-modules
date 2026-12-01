# Role assumida por uma ServiceAccount via OIDC, com policy gerenciada,
# policy inline, permissions boundary, caminho próprio e sessão de 2 h.

module "aws_iam_role" {
  source = "../.."

  name                 = var.name
  description          = "Assumida pela ServiceAccount ${var.subject}."
  path                 = "/exemplo/"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 7200
  permissions_boundary = "arn:aws:iam::aws:policy/PowerUserAccess"

  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]

  inline_policies = {
    ler-bucket = data.aws_iam_policy_document.ler_bucket.json
  }

  tags = var.tags
}
