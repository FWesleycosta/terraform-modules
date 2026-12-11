# Policy gerenciada que só lê um bucket, pronta para anexar a uma role ou
# para servir de permissions boundary.

module "aws_iam_policy" {
  source = "../.."

  name        = var.name
  description = "Leitura do bucket ${var.bucket}."
  path        = "/exemplo/"
  policy      = data.aws_iam_policy_document.ler_bucket.json

  tags = var.tags
}
