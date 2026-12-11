# Módulo aws_iam_policy

Cria uma policy gerenciada do IAM na conta:

- **Policy** com nome, descrição opcional, caminho (`path`, padrão `/`) e tags.
- **Documento** (`policy`) recebido pronto, em JSON. Quem consome monta o documento num `data "aws_iam_policy_document"`.

Serve para anexar a roles (`managed_policy_arns` do módulo [`aws_iam_role`](../aws_iam_role)) e para ser o permissions boundary de roles criadas por outra ferramenta, como o Crossplane.

Fora do escopo: anexar a policy a roles, usuários ou grupos (faça no consumidor) e versões antigas da policy.

## Uso

```hcl
module "aws_iam_policy" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_iam_policy?ref=aws_iam_policy/v0.1.0"

  name        = "limite-dos-buckets"
  description = "Teto das roles que leem e gravam nos buckets do portal."
  path        = "/plataforma/"
  policy      = data.aws_iam_policy_document.limite.json

  tags = {
    Component = "crossplane"
  }
}
```

Veja também [`examples/basico`](examples/basico).

## Observações

- Trocar o `name`, a `description` ou o `path` recria a policy. Ela ganha um `policy_id` novo, e as roles que a usam como boundary precisam apontar para o ARN de novo, se ele mudou.
- Mudar o documento cria uma versão nova da policy e a deixa como padrão. A AWS guarda até 5 versões; o provider apaga a mais antiga quando precisa.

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
| [aws_iam_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | Nome da policy. De 1 a 128 caracteres: letras, números e os símbolos + = , . @ - \_. Trocar recria a policy. | `string` | n/a | yes |
| <a name="input_policy"></a> [policy](#input\_policy) | Documento da policy em JSON (ex.: data.aws\_iam\_policy\_document.exemplo.json). | `string` | n/a | yes |
| <a name="input_description"></a> [description](#input\_description) | Descrição da policy (até 1000 caracteres). Trocar recria a policy. | `string` | `null` | no |
| <a name="input_path"></a> [path](#input\_path) | Caminho da policy no IAM, começando e terminando com barra (ex.: /, /plataforma/). | `string` | `"/"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas à policy. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da policy (vai em managed\_policy\_arns ou em permissions\_boundary de uma role). |
| <a name="output_name"></a> [name](#output\_name) | Nome da policy. |
| <a name="output_policy_id"></a> [policy\_id](#output\_policy\_id) | ID estável da policy (ANPA...), que muda se ela for recriada com o mesmo nome. |
<!-- END_TF_DOCS -->
