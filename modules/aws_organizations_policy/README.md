# Módulo aws_organizations_policy

Cria uma política da AWS Organizations e a anexa onde for preciso:

- **Política** de qualquer tipo aceito pela Organizations (`type`): SCP, RCP, Tag Policy, Backup, opt-out de serviços de IA, Chatbot e políticas declarativas de EC2.
- **Conteúdo** em JSON (`content`), escrito por quem chama. O módulo não monta o documento, porque cada tipo tem uma sintaxe própria.
- **Attachments** na root, em OUs ou em contas (`target_ids`), com chaves fixas no state.

Fora do escopo: habilitar o tipo de política na root (`aws_organizations_organization.enabled_policy_types`), criar OUs e `skip_destroy`.

## Uso

```hcl
module "aws_organizations_policy" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_organizations_policy?ref=aws_organizations_policy/v0.1.0"

  name    = "DenyLeaveOrganization"
  type    = "SERVICE_CONTROL_POLICY"
  content = data.aws_iam_policy_document.deny_leave.minified_json

  target_ids = {
    root = data.aws_organizations_organization.this.roots[0].id
  }
}
```

Tag Policy anexada a uma OU:

```hcl
module "standardize_tags" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_organizations_policy?ref=aws_organizations_policy/v0.1.0"

  name = "StandardizeTags"
  type = "TAG_POLICY"

  content = jsonencode({
    tags = {
      Environment = {
        tag_key   = { "@@assign" = "Environment" }
        tag_value = { "@@assign" = ["dev", "prod"] }
      }
    }
  })

  target_ids = {
    workloads = data.aws_organizations_organizational_unit.workloads.id
  }
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo).

## Observações

- A chave de `target_ids` é o endereço do attachment no state (`aws_organizations_policy_attachment.this["<chave>"]`). Trocar a chave remove e recria o attachment; use nomes fixos que digam onde a política vale (ex.: `workloads`).
- SCPs não valem na conta management da Organization, só nas contas membro.
- SCPs e RCPs aceitam até 5.120 caracteres. Prefira `minified_json` do `aws_iam_policy_document` ou `jsonencode`, que não geram espaços.
- O provider `aws` passado ao módulo precisa apontar para a conta management ou para uma conta com administração delegada de políticas.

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
| [aws_organizations_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy) | resource |
| [aws_organizations_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_content"></a> [content](#input\_content) | Conteúdo da política em JSON (ex.: jsonencode(...) ou data.aws\_iam\_policy\_document.x.minified\_json). A sintaxe depende do type; SCPs e RCPs aceitam até 5.120 caracteres. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nome da política na AWS Organizations (de 1 a 128 caracteres). | `string` | n/a | yes |
| <a name="input_type"></a> [type](#input\_type) | Tipo da política: SERVICE\_CONTROL\_POLICY, RESOURCE\_CONTROL\_POLICY, TAG\_POLICY, BACKUP\_POLICY, AISERVICES\_OPT\_OUT\_POLICY, CHATBOT\_POLICY ou DECLARATIVE\_POLICY\_EC2. O tipo precisa estar habilitado na root da Organization. | `string` | n/a | yes |
| <a name="input_description"></a> [description](#input\_description) | Descrição da política (até 512 caracteres). | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas à política (os attachments não aceitam tags). | `map(string)` | `{}` | no |
| <a name="input_target_ids"></a> [target\_ids](#input\_target\_ids) | Onde a política é anexada. A chave do mapa é um identificador fixo do attachment (ex.: workloads), usado no for\_each; trocar a chave recria o attachment. O valor é o ID da root (r-...), de uma OU (ou-...) ou de uma conta (12 dígitos). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN da política. |
| <a name="output_id"></a> [id](#output\_id) | ID da política (p-...). |
<!-- END_TF_DOCS -->
