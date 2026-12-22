# Duas chaves: uma simétrica multirregional, liberada para o CloudWatch, e uma
# assimétrica de assinatura.

module "chave_dos_alertas" {
  source = "../.."

  name                    = "${var.name_prefix}/alertas"
  description             = "Criptografia dos tópicos de alertas de exemplo."
  region                  = var.region
  multi_region            = true
  rotation_period_in_days = 180
  deletion_window_in_days = 7
  policy                  = data.aws_iam_policy_document.alarmes.json

  tags = var.tags
}

module "chave_de_assinatura" {
  source = "../.."

  name                     = "${var.name_prefix}/assinatura"
  description              = "Assinatura de artefatos de exemplo."
  region                   = var.region
  key_usage                = "SIGN_VERIFY"
  customer_master_key_spec = "ECC_NIST_P256"
  enable_key_rotation      = false
  deletion_window_in_days  = 7

  tags = var.tags
}
