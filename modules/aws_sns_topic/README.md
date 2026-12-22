# Módulo aws_sns_topic

Cria um tópico SNS padrão ou FIFO, com configuração segura desde o início:

- **Tópico** com nome, nome de exibição, região, tamanho máximo de mensagem e tags.
- **FIFO** opcional (`fifo_topic`), com deduplicação por conteúdo, alta vazão e arquivamento de mensagens.
- **Entrega**: retentativas HTTP/S (`delivery_policy`) e logs por protocolo (`delivery_logs`).
- **Assinatura SHA256** das mensagens por padrão (`signature_version`) e rastreamento opcional no X-Ray (`tracing_config`).
- **Criptografia** obrigatória com uma chave KMS própria (`kms_master_key_id`), criada fora do módulo.
- **TLS obrigatório**: a policy do tópico nega publicação sem HTTPS. Uma policy adicional pode ser mesclada com `policy`.

Fora do escopo (use outros recursos ou módulos em composição): assinaturas, chave KMS, roles dos logs de entrega e policy de proteção de dados.

## Uso

```hcl
module "aws_sns_topic" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_sns_topic?ref=aws_sns_topic/v0.1.0"

  name              = "alertas-prod"
  kms_master_key_id = module.aws_kms_key.arn

  tags = {
    Environment = "prod"
  }
}
```

Para receber alarmes do CloudWatch, libere o serviço na policy do tópico:

```hcl
module "aws_sns_topic" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_sns_topic?ref=aws_sns_topic/v0.1.0"

  name              = "alertas-prod"
  kms_master_key_id = module.aws_kms_key.arn
  policy            = data.aws_iam_policy_document.alarmes.json
}

data "aws_iam_policy_document" "alarmes" {
  statement {
    actions   = ["sns:Publish"]
    resources = [module.aws_sns_topic.arn]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.atual.account_id]
    }
  }
}
```

A policy da chave também precisa liberar `kms:Decrypt` e `kms:GenerateDataKey*` para `cloudwatch.amazonaws.com`. Com o módulo [`aws_kms_key`](../aws_kms_key), isso vai na variável `policy` dele.

Tópico FIFO com alta vazão e 30 dias de arquivamento:

```hcl
module "aws_sns_topic" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_sns_topic?ref=aws_sns_topic/v0.1.0"

  name              = "pedidos-prod.fifo"
  kms_master_key_id = module.aws_kms_key.arn

  fifo_topic                  = true
  content_based_deduplication = true
  fifo_throughput_scope       = "MessageGroup"
  archive_policy              = jsonencode({ MessageRetentionPeriod = 30 })
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo), que inclui `delivery_policy` e a role dos logs de entrega.

## Observações

- A chave `alias/aws/sns` é recusada: a policy dela não pode ser editada, e por isso serviços como CloudWatch e EventBridge não conseguem publicar.
- Quem publica precisa de `kms:Decrypt` e `kms:GenerateDataKey*` na chave, além de `sns:Publish` no tópico. A mesma chave pode atender vários tópicos do mesmo domínio.
- A policy do módulo substitui a que a AWS cria junto com o tópico. Roles e usuários da mesma conta continuam publicando pelas permissões do IAM; serviços da AWS e outras contas precisam ser liberados em `policy`.
- A `policy` pode usar o output `arn` do próprio módulo em `resources`, sem criar ciclo.
- Trocar `name`, `region` ou `fifo_topic` recria o tópico, e as assinaturas precisam ser refeitas.
- Tópicos FIFO exigem o sufixo `.fifo` no nome e não entregam em HTTP/S, e-mail, SMS nem aplicativos móveis. Por isso, `delivery_policy` é recusada com `fifo_topic`.
- Com `archive_policy` ativa, a AWS não deixa apagar o tópico: remova a variável e aplique antes do destroy.
- Com `region`, a chave KMS precisa estar na mesma região do tópico.
- Quem verifica a assinatura das mensagens precisa aceitar SHA256. Para consumidores antigos, use `signature_version = 1`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.67, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.67, < 7.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_sns_topic.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_kms_master_key_id"></a> [kms\_master\_key\_id](#input\_kms\_master\_key\_id) | Chave KMS própria que criptografa o tópico: ARN, ID ou alias (alias/<nome>). Chaves gerenciadas pela AWS (alias/aws/...) não são aceitas, porque com elas serviços como CloudWatch e EventBridge não conseguem publicar. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome do tópico. De 1 a 256 caracteres: letras, números, hífens e sublinhados. Com fifo\_topic, precisa terminar em .fifo (o sufixo conta no limite). Trocar recria o tópico. | `string` | n/a | yes |
| <a name="input_archive_policy"></a> [archive\_policy](#input\_archive\_policy) | Policy de arquivamento de mensagens, em JSON, com a retenção em dias, de 1 a 365 (ex.: jsonencode({ MessageRetentionPeriod = 30 })). Só para tópicos FIFO. O arquivamento precisa ser desativado antes de destruir o tópico. | `string` | `null` | no |
| <a name="input_content_based_deduplication"></a> [content\_based\_deduplication](#input\_content\_based\_deduplication) | Deduplica as mensagens pelo hash do conteúdo, sem exigir MessageDeduplicationId em cada publicação. Só para tópicos FIFO. | `bool` | `false` | no |
| <a name="input_delivery_logs"></a> [delivery\_logs](#input\_delivery\_logs) | Logs de entrega no CloudWatch Logs, por protocolo: application, firehose, http, lambda ou sqs. Mapa vazio não liga nenhum log.<br/>- success\_role\_arn: ARN da role que o SNS assume para registrar as entregas com sucesso.<br/>- success\_sample\_rate: porcentagem das entregas com sucesso registradas, de 0 a 100. Exige success\_role\_arn.<br/>- failure\_role\_arn: ARN da role que o SNS assume para registrar as falhas (todas são registradas). | <pre>map(object({<br/>    success_role_arn    = optional(string)<br/>    success_sample_rate = optional(number)<br/>    failure_role_arn    = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_delivery_policy"></a> [delivery\_policy](#input\_delivery\_policy) | Policy de entrega em JSON, com as retentativas e os limites das entregas HTTP/S. Não pode ser usada com fifo\_topic, porque tópicos FIFO não entregam em HTTP/S. | `string` | `null` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Nome de exibição do tópico, usado como remetente em e-mails e SMS (até 100 caracteres). | `string` | `null` | no |
| <a name="input_fifo_throughput_scope"></a> [fifo\_throughput\_scope](#input\_fifo\_throughput\_scope) | Escopo da vazão e da deduplicação: Topic (tópico inteiro) ou MessageGroup (por grupo de mensagens, com vazão maior). Com null, a AWS define o valor. Só para tópicos FIFO. | `string` | `null` | no |
| <a name="input_fifo_topic"></a> [fifo\_topic](#input\_fifo\_topic) | Cria um tópico FIFO, com ordem e deduplicação de mensagens. Tópicos FIFO não entregam em HTTP/S, e-mail, SMS nem aplicativos móveis. Trocar recria o tópico. | `bool` | `false` | no |
| <a name="input_maximum_message_size"></a> [maximum\_message\_size](#input\_maximum\_message\_size) | Tamanho máximo da mensagem em bytes, de 1024 a 1048576 (1 MiB). Com null, a AWS usa 262144 (256 KiB). Acima de 256 KiB, o tópico aceita até 100 assinaturas, só de SQS, Lambda ou Firehose. | `number` | `null` | no |
| <a name="input_policy"></a> [policy](#input\_policy) | Policy adicional do tópico, em JSON (ex.: data.aws\_iam\_policy\_document.exemplo.json). É mesclada com o statement do módulo que nega publicação sem TLS. Pode usar o output arn do próprio módulo em resources. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Região AWS do tópico. Com null, usa a região do provider. A chave KMS precisa estar na mesma região. Trocar recria o tópico. | `string` | `null` | no |
| <a name="input_signature_version"></a> [signature\_version](#input\_signature\_version) | Versão da assinatura das mensagens enviadas pelo SNS: 1 (SHA1) ou 2 (SHA256). Quem verifica a assinatura precisa aceitar a versão escolhida. | `number` | `2` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas ao tópico. | `map(string)` | `{}` | no |
| <a name="input_tracing_config"></a> [tracing\_config](#input\_tracing\_config) | Rastreamento no X-Ray: PassThrough (só repassa o contexto recebido) ou Active (o SNS também gera segmentos). Com null, a AWS define o valor. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN do tópico (vai em assinaturas, alarmes e nas policies de quem publica). |
| <a name="output_name"></a> [name](#output\_name) | Nome do tópico. |
<!-- END_TF_DOCS -->
