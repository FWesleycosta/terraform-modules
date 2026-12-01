# Módulo aws_iam_role

Cria uma role do IAM com o que costuma vir junto:

- **Role** com nome, descrição, caminho (`path`, padrão `/`), duração máxima de sessão (`max_session_duration`, padrão 3600 s, igual à AWS) e permissions boundary opcional.
- **Trust policy** (`assume_role_policy`) recebida pronta, em JSON. Quem consome monta o documento num `data "aws_iam_policy_document"`, do jeito que o caso pedir: serviço da AWS, outra conta ou web identity.
- **Policies gerenciadas** anexadas (`managed_policy_arns`), da AWS ou da própria conta.
- **Policies inline** (`inline_policies`), uma por chave do mapa.

Os anexos usam recursos próprios (`aws_iam_role_policy_attachment` e `aws_iam_role_policy`), e não os argumentos `managed_policy_arns` e `inline_policy` do `aws_iam_role`, depreciados no provider 6.x.

Fora do escopo (use outros recursos ou módulos em composição): instance profile, o OIDC Provider (módulo [`aws_iam_openid_connect_provider`](../aws_iam_openid_connect_provider)) e policies gerenciadas da conta.

## Uso

```hcl
module "aws_iam_role" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_iam_role?ref=aws_iam_role/v0.1.0"

  name               = "minha-lambda"
  assume_role_policy = data.aws_iam_policy_document.trust.json

  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"]
}
```

Role assumida por uma ServiceAccount do Kubernetes, com policy inline:

```hcl
module "aws_iam_role" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_iam_role?ref=aws_iam_role/v0.1.0"

  name               = "minha-app"
  description        = "Assumida pela ServiceAccount minha-app"
  assume_role_policy = data.aws_iam_policy_document.trust_oidc.json

  inline_policies = {
    ler-bucket = data.aws_iam_policy_document.ler_bucket.json
  }

  tags = {
    Component = "minha-app"
  }
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo).

## Observações

- Trocar o `name` ou o `path` recria a role. Ela ganha um `unique_id` novo, e as trust policies de outras contas que citam a role pelo ARN precisam ser salvas de novo.
- A chave de `inline_policies` é o nome da policy e o endereço no state (`aws_iam_role_policy.this["<chave>"]`). Trocar a chave remove e recria a policy.
- Os anexos de `managed_policy_arns` usam o próprio ARN como chave.
- A role pode nascer sem nenhuma policy de permissão, só com a trust policy, quando quem consome anexa as permissões em outro lugar.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0, < 7.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_assume_role_policy"></a> [assume\_role\_policy](#input\_assume\_role\_policy) | Trust policy em JSON: quem pode assumir a role (ex.: data.aws\_iam\_policy\_document.trust.json). | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome da role. De 1 a 64 caracteres: letras, números e os símbolos + = , . @ - \_. | `string` | n/a | yes |
| <a name="input_description"></a> [description](#input\_description) | Descrição da role (até 1000 caracteres). | `string` | `null` | no |
| <a name="input_inline_policies"></a> [inline\_policies](#input\_inline\_policies) | Policies inline da role. A chave é o nome da policy (usado no for\_each; trocar a chave recria a policy) e o valor, o documento em JSON. | `map(string)` | `{}` | no |
| <a name="input_managed_policy_arns"></a> [managed\_policy\_arns](#input\_managed\_policy\_arns) | ARNs de policies gerenciadas (da AWS ou da conta) anexadas à role. A cota padrão da AWS é 10 por role, ampliável até 20. | `set(string)` | `[]` | no |
| <a name="input_max_session_duration"></a> [max\_session\_duration](#input\_max\_session\_duration) | Duração máxima da sessão, em segundos, de 3600 (1 h) a 43200 (12 h). | `number` | `3600` | no |
| <a name="input_path"></a> [path](#input\_path) | Caminho da role no IAM, começando e terminando com barra (ex.: /, /plataforma/). | `string` | `"/"` | no |
| <a name="input_permissions_boundary"></a> [permissions\_boundary](#input\_permissions\_boundary) | ARN da policy usada como permissions boundary (limite máximo do que a role pode fazer). Com null, sem boundary. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas à role (os anexos de policy não aceitam tags). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da role (vai no ProviderConfig, no role\_arn de um perfil ou na anotação de uma ServiceAccount). |
| <a name="output_name"></a> [name](#output\_name) | Nome da role. |
| <a name="output_unique_id"></a> [unique\_id](#output\_unique\_id) | ID estável da role (AROA...), que muda se a role for recriada com o mesmo nome. |
<!-- END_TF_DOCS -->
