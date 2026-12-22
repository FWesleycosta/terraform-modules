# Bucket com os defaults seguros do módulo: versionamento, SSE-KMS (chave aws/s3),
# bloqueio de acesso público, ACLs desativadas e TLS 1.2+ obrigatório.

module "aws_s3_bucket" {
  source = "../.."

  name = local.bucket_name

  # Limita o custo do versionamento: versões antigas são apagadas depois de 90 dias.
  lifecycle_rules = [
    {
      id                            = "versoes-antigas"
      noncurrent_version_expiration = { noncurrent_days = 90 }
    },
  ]

  tags = var.tags
}
