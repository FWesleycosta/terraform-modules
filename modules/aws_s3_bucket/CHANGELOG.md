# Changelog - aws_s3_bucket

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_s3_bucket/vX.Y.Z`.

## [Não publicado]

## [0.3.0] - 2026-12-22

### Adicionado

- `check` `expiracao_de_versoes`: avisa no `plan`, sem bloquear, quando o versionamento está ligado e nenhuma regra ativa de `lifecycle_rules` tem `noncurrent_version_expiration`. Quem usa só os padrões do módulo passa a ver o aviso até criar uma regra.

## [0.2.1] - 2026-12-22

### Corrigido

- Regras de lifecycle que a AWS não aceita agora falham no `plan`, e não no `apply` (`lifecycle_rules`):
  - `newer_noncurrent_versions` fora do intervalo de 1 a 100;
  - expiração que não vem depois de todas as transições da mesma regra, nas versões correntes e nas não correntes;
  - filtro por tag junto com `abort_incomplete_multipart_upload_days` ou `expired_object_delete_marker`.

## [0.2.0] - 2026-12-01

### Adicionado

- Variável `allow_public_policy` (padrão `false`): desliga só `block_public_policy` e `restrict_public_buckets`, para buckets que precisam de uma policy pública restrita (ex.: discovery de issuer OIDC). Os bloqueios de ACL continuam ligados, e o `check` `policy_publica` avisa quando o opt-in está ligado.

## [0.1.1] - 2026-11-24

### Corrigido

- Provider AWS limitado a `>= 6.40, < 7.0`, para que uma versão MAJOR nova, com possíveis quebras, não seja aceita sem revisão do módulo.

## [0.1.0] - 2026-10-06

### Adicionado

- Bucket S3 de uso geral com nome exato (`name`) e validação das regras de nomes da AWS.
- Bloqueio de acesso público total e ACLs desativadas (`BucketOwnerEnforced`).
- Versionamento ligado por padrão (`versioning_enabled`).
- Criptografia SSE-KMS por padrão com S3 Bucket Key, suporte a AES256, `aws:kms:dsse` e chave KMS do cliente (`encryption`); SSE-C sempre bloqueado.
- Policy do bucket que exige TLS 1.2+, com mesclagem de policy adicional (`policy`).
- Regras de lifecycle opcionais (`lifecycle_rules`) com filtros por prefixo, tags e tamanho, transições, expiração e versões não correntes.
- `force_destroy` como opt-in explícito e avisos (`check`) para `force_destroy` ligado e versionamento suspenso.
- Outputs `id`, `arn`, `bucket_regional_domain_name`, `region`, `versioning_status` e `kms_key_arn`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.40`.
