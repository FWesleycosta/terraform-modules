# Chave simétrica com alias, rotação automática e administração pela conta.

module "aws_kms_key" {
  source = "../.."

  name        = var.name
  description = "Chave de exemplo do módulo aws_kms_key."

  tags = var.tags
}
