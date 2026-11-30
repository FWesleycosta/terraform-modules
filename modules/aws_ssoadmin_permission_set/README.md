# Módulo aws_ssoadmin_permission_set

Cria um permission set do IAM Identity Center com tudo o que costuma vir junto:

- **Permission set** com nome, descrição e duração de sessão (`session_duration`, padrão `PT1H`, igual à AWS).
- **Policies gerenciadas pela AWS** anexadas (`managed_policy_arns`).
- **Policy inline** opcional (`inline_policy`, em JSON).
- **Vínculos com contas AWS** (`account_assignments`) para usuários ou grupos do Identity Store. Os vínculos só são criados depois das policies, para o role nascer completo em cada conta.

Fora do escopo (use outros recursos ou módulos em composição): customer managed policies, permissions boundary, relay state, grupos e usuários do Identity Store.

## Uso

```hcl
module "aws_ssoadmin_permission_set" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_ssoadmin_permission_set?ref=aws_ssoadmin_permission_set/v0.1.0"

  instance_arn        = one(data.aws_ssoadmin_instances.this.arns)
  name                = "ReadOnly"
  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}
```

Com policy inline e vínculo de um grupo com uma conta:

```hcl
module "aws_ssoadmin_permission_set" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_ssoadmin_permission_set?ref=aws_ssoadmin_permission_set/v0.1.0"

  instance_arn     = one(data.aws_ssoadmin_instances.this.arns)
  name             = "Governanca"
  description      = "Leitura geral e billing"
  session_duration = "PT8H"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
    "arn:aws:iam::aws:policy/job-function/Billing",
  ]

  inline_policy = data.aws_iam_policy_document.inline.json

  account_assignments = {
    admins_prod = {
      principal_type = "GROUP"
      principal_id   = aws_identitystore_group.admins.group_id
      account_id     = "111111111111"
    }
  }
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo).

## Observações

- A chave de `account_assignments` é o endereço do vínculo no state (`aws_ssoadmin_account_assignment.this["<chave>"]`). Trocar a chave remove e recria o vínculo; use nomes fixos que descrevam quem e onde (ex.: `admins_prod`).
- Os attachments de `managed_policy_arns` usam o próprio ARN como chave.
- O provider `aws` passado ao módulo precisa apontar para a conta e a região da instância do Identity Center (a management da Organization ou uma conta de administração delegada).
- Mudanças em policies são provisionadas de novo nas contas vinculadas pelo próprio provider.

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
| [aws_ssoadmin_account_assignment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssoadmin_account_assignment) | resource |
| [aws_ssoadmin_managed_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssoadmin_managed_policy_attachment) | resource |
| [aws_ssoadmin_permission_set.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssoadmin_permission_set) | resource |
| [aws_ssoadmin_permission_set_inline_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssoadmin_permission_set_inline_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_instance_arn"></a> [instance\_arn](#input\_instance\_arn) | ARN da instância do IAM Identity Center (ex.: one(data.aws\_ssoadmin\_instances.this.arns)). | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome do permission set, exibido no portal de acesso. De 1 a 32 caracteres: letras, números e os símbolos + = , . @ - \_. | `string` | n/a | yes |
| <a name="input_account_assignments"></a> [account\_assignments](#input\_account\_assignments) | Vínculos do permission set com contas AWS. A chave do mapa é um identificador fixo do vínculo (ex.: admins\_homelab), usado no for\_each; trocar a chave recria o vínculo.<br/>- principal\_type: USER ou GROUP.<br/>- principal\_id: ID do usuário ou grupo no Identity Store (ex.: aws\_identitystore\_group.x.group\_id).<br/>- account\_id: ID da conta AWS, com 12 dígitos. | <pre>map(object({<br/>    principal_type = string<br/>    principal_id   = string<br/>    account_id     = string<br/>  }))</pre> | `{}` | no |
| <a name="input_description"></a> [description](#input\_description) | Descrição do permission set (até 700 caracteres). | `string` | `null` | no |
| <a name="input_inline_policy"></a> [inline\_policy](#input\_inline\_policy) | Policy inline do permission set, em JSON (ex.: data.aws\_iam\_policy\_document.x.json ou jsonencode(...)). Com null, nenhuma policy inline é criada. | `string` | `null` | no |
| <a name="input_managed_policy_arns"></a> [managed\_policy\_arns](#input\_managed\_policy\_arns) | ARNs de policies gerenciadas pela AWS anexadas ao permission set (ex.: arn:aws:iam::aws:policy/ReadOnlyAccess). A AWS aceita até 20 por permission set. | `set(string)` | `[]` | no |
| <a name="input_session_duration"></a> [session\_duration](#input\_session\_duration) | Duração da sessão no formato ISO 8601, de PT1H a PT12H, em horas com minutos opcionais (ex.: PT8H, PT1H30M). | `string` | `"PT1H"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas ao permission set (os demais recursos do módulo não aceitam tags). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN do permission set. |
| <a name="output_id"></a> [id](#output\_id) | ID do permission set no Terraform (<ARN do permission set>,<ARN da instância>). |
| <a name="output_name"></a> [name](#output\_name) | Nome do permission set. |
<!-- END_TF_DOCS -->
