locals {
  # As chaves de condição das trust policies usam o issuer sem o esquema
  # (ex.: <issuer_host>:aud e <issuer_host>:sub).
  issuer_host = trimprefix(var.url, "https://")
}
