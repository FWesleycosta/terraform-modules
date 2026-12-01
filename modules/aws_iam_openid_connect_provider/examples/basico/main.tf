# OIDC Provider só com a URL do issuer: audience sts.amazonaws.com e
# validação do certificado pela AWS.

module "aws_iam_openid_connect_provider" {
  source = "../.."

  url = var.url
}
