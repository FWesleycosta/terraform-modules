# Tópico criptografado com uma chave KMS própria, com permissão de publicação
# para os principals da conta.

module "aws_kms_key" {
  source = "../../../aws_kms_key"

  name        = var.name
  description = "Criptografia do tópico ${var.name}."

  tags = var.tags
}

module "aws_sns_topic" {
  source = "../.."

  name              = var.name
  display_name      = "Exemplo"
  kms_master_key_id = module.aws_kms_key.arn
  policy            = data.aws_iam_policy_document.publicar.json

  tags = var.tags
}
