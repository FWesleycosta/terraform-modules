# Changelog - aws_sns_topic

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_sns_topic/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-22

### Adicionado

- Tópico SNS padrão ou FIFO com `name`, `display_name`, `region` e `tags`.
- Opções de FIFO: `fifo_topic`, `content_based_deduplication`, `fifo_throughput_scope` e `archive_policy`.
- `delivery_policy` com as retentativas das entregas HTTP/S.
- `delivery_logs` com os logs de entrega por protocolo (application, firehose, http, lambda e sqs).
- `signature_version` (padrão 2, SHA256), `tracing_config` e `maximum_message_size`.
- Criptografia obrigatória com chave KMS própria (`kms_master_key_id`); chaves gerenciadas pela AWS são recusadas.
- Policy do tópico que nega publicação sem TLS, mesclada com a `policy` opcional (JSON validado).
- Outputs `arn` e `name`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.67, < 7.0`.
