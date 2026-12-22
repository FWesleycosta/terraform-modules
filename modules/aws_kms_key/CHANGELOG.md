# Changelog - aws_kms_key

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_kms_key/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-22

### Adicionado

- Chave KMS com alias (`name`), `description`, `region` e `tags`.
- Rotação automática ligada por padrão (`enable_key_rotation`), com intervalo ajustável em `rotation_period_in_days`.
- Espera de 30 dias para a exclusão, ajustável em `deletion_window_in_days`.
- Policy que mantém a administração pela própria conta, mesclada com a `policy` opcional (JSON validado).
- Chaves assimétricas, HMAC e multirregionais com `key_usage`, `customer_master_key_spec` e `multi_region`, com validação das combinações.
- Outputs `arn`, `key_id`, `alias_name` e `alias_arn`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.2, < 7.0`.
