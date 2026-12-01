# OIDC Provider com duas audiences, thumbprint fixo e tags. O issuer_host
# vira o prefixo das condições de uma trust policy de exemplo.

module "aws_iam_openid_connect_provider" {
  source = "../.."

  url             = var.url
  client_id_list  = ["sts.amazonaws.com", "minha-aplicacao"]
  thumbprint_list = var.thumbprint_list

  tags = var.tags
}
