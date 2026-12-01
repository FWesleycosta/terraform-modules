resource "aws_iam_openid_connect_provider" "this" {
  url            = var.url
  client_id_list = var.client_id_list

  # null deixa a AWS decidir: para issuers com certificado de CA conhecida
  # (S3, EKS, GitHub) ela valida pela própria cadeia e ignora thumbprints.
  thumbprint_list = var.thumbprint_list

  tags = var.tags
}
