# Módulo aws_kms_key

Cria uma chave KMS própria, com alias e padrões seguros:

- **Chave e alias**: `name` vira `alias/<name>`, com descrição, região e tags opcionais.
- **Rotação automática** ligada por padrão, com intervalo ajustável.
- **Exclusão com espera** de 30 dias, que pode ser cancelada nesse prazo.
- **Policy** que sempre mantém a administração pela própria conta. Uma policy adicional pode ser mesclada com `policy`.
- **Outros tipos de chave**: assimétrica, HMAC e multirregional, com validação das combinações.

Fora do escopo: réplicas de chaves multirregionais, grants, repositórios de chaves próprios (CloudHSM e externos) e a opção de ignorar a proteção contra perda de acesso (`bypass_policy_lockout_safety_check`).

## Uso

```hcl
module "aws_kms_key" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_kms_key?ref=aws_kms_key/v0.1.0"

  name        = "alertas-prod"
  description = "Criptografia dos tópicos de alertas."

  tags = {
    Environment = "prod"
  }
}
```

Para um serviço da AWS usar a chave, libere-o na policy. Exemplo com alarmes do CloudWatch que publicam em um tópico SNS criptografado:

```hcl
module "aws_kms_key" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_kms_key?ref=aws_kms_key/v0.1.0"

  name   = "alertas-prod"
  policy = data.aws_iam_policy_document.alarmes.json
}

data "aws_caller_identity" "atual" {}

data "aws_iam_policy_document" "alarmes" {
  statement {
    sid       = "UsoPeloCloudWatch"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]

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

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo), que inclui uma chave de assinatura.

## Observações

- A policy do módulo dá `kms:*` à conta, como a policy padrão da AWS. Com isso, as policies do IAM da conta também controlam quem usa a chave.
- Na `policy` adicional, `resources = ["*"]` significa a própria chave. O sid `AdministracaoPelaConta` é do módulo: um statement com o mesmo sid é substituído.
- Trocar o `name` recria só o alias. Trocar `region`, `key_usage`, `customer_master_key_spec` ou `multi_region` recria a chave, e o que foi criptografado com a antiga deixa de abrir depois que ela for excluída.
- A rotação automática só existe em chaves `SYMMETRIC_DEFAULT`. Nos outros tipos, use `enable_key_rotation = false`.
- O destroy agenda a exclusão da chave, que não acontece na hora. Depois de excluída, os dados criptografados com ela não podem ser recuperados.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.2, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.2, < 7.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_kms_alias.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | Nome da chave, sem o prefixo alias/. Vira o alias alias/<name>. De 1 a 250 caracteres: letras, números, barras, hífens e sublinhados. Trocar recria só o alias, e não a chave. | `string` | n/a | yes |
| <a name="input_customer_master_key_spec"></a> [customer\_master\_key\_spec](#input\_customer\_master\_key\_spec) | Tipo da chave: SYMMETRIC\_DEFAULT, RSA\_*, ECC\_*, HMAC\_*, ML\_DSA\_* ou SM2 (só nas regiões da China). Precisa ser compatível com key\_usage. Trocar recria a chave. | `string` | `"SYMMETRIC_DEFAULT"` | no |
| <a name="input_deletion_window_in_days"></a> [deletion\_window\_in\_days](#input\_deletion\_window\_in\_days) | Dias de espera, de 7 a 30, entre o destroy e a exclusão definitiva da chave. Nesse prazo, a exclusão pode ser cancelada. | `number` | `30` | no |
| <a name="input_description"></a> [description](#input\_description) | Descrição da chave (até 8192 caracteres). | `string` | `null` | no |
| <a name="input_enable_key_rotation"></a> [enable\_key\_rotation](#input\_enable\_key\_rotation) | Liga a rotação automática do material da chave. Só existe para SYMMETRIC\_DEFAULT: nos outros tipos, use false. | `bool` | `true` | no |
| <a name="input_key_usage"></a> [key\_usage](#input\_key\_usage) | Uso da chave: ENCRYPT\_DECRYPT, SIGN\_VERIFY, GENERATE\_VERIFY\_MAC ou KEY\_AGREEMENT. Trocar recria a chave. | `string` | `"ENCRYPT_DECRYPT"` | no |
| <a name="input_multi_region"></a> [multi\_region](#input\_multi\_region) | Cria uma chave multirregional primária, que pode ser replicada em outras regiões (as réplicas ficam fora do módulo). Trocar recria a chave. | `bool` | `false` | no |
| <a name="input_policy"></a> [policy](#input\_policy) | Policy adicional da chave, em JSON (ex.: data.aws\_iam\_policy\_document.exemplo.json). É mesclada com o statement do módulo que dá a administração à própria conta (sid AdministracaoPelaConta). Em resources, use "*", que significa a própria chave. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Região AWS da chave e do alias. Com null, usa a região do provider. Trocar recria a chave. | `string` | `null` | no |
| <a name="input_rotation_period_in_days"></a> [rotation\_period\_in\_days](#input\_rotation\_period\_in\_days) | Intervalo da rotação automática, de 90 a 2560 dias. Com null, a AWS usa 365. Exige enable\_key\_rotation. | `number` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas à chave (o alias não aceita tags). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_alias_arn"></a> [alias\_arn](#output\_alias\_arn) | ARN do alias. |
| <a name="output_alias_name"></a> [alias\_name](#output\_alias\_name) | Nome do alias, com o prefixo alias/. |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da chave (vai no kms\_master\_key\_id de um tópico, no kms\_key\_arn de um bucket ou em policies do IAM). |
| <a name="output_key_id"></a> [key\_id](#output\_key\_id) | ID da chave. |
<!-- END_TF_DOCS -->
