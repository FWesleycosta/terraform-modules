# Módulo aws_iam_openid_connect_provider

Cria um IAM OIDC Provider: registra na conta um issuer OIDC externo (cluster Kubernetes, GitHub Actions, outro IdP) para que o STS aceite trocar os tokens dele por credenciais temporárias com `sts:AssumeRoleWithWebIdentity`.

- **URL do issuer** (`url`), igual ao campo `iss` dos tokens.
- **Audiences** aceitas (`client_id_list`, padrão `sts.amazonaws.com`).
- **Thumbprints** opcionais (`thumbprint_list`). Com `null`, a AWS valida o certificado do issuer pela própria cadeia de CAs, o que basta para issuers no S3, no EKS ou no GitHub.
- Output `issuer_host`, a URL sem `https://`, que é o prefixo das chaves de condição nas trust policies.

Fora do escopo (use outros recursos ou módulos em composição): a role que confia no provider e a trust policy dela.

## Uso

```hcl
module "aws_iam_openid_connect_provider" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/aws_iam_openid_connect_provider?ref=aws_iam_openid_connect_provider/v0.1.0"

  url = "https://meu-bucket.s3.us-east-1.amazonaws.com"
}
```

Trust policy de uma role que aceita só uma ServiceAccount do Kubernetes:

```hcl
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.aws_iam_openid_connect_provider.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.aws_iam_openid_connect_provider.issuer_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.aws_iam_openid_connect_provider.issuer_host}:sub"
      values   = ["system:serviceaccount:meu-namespace:minha-app"]
    }
  }
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo).

## Observações

- A conta aceita um OIDC Provider por URL. Trocar a `url` recria o provider, e as trust policies que apontam para o ARN antigo deixam de funcionar.
- A `url` não pode terminar com barra: a AWS compara com o `iss` do token, e `https://x/` é diferente de `https://x`.
- Sem condição em `aud` e `sub`, qualquer token válido do issuer assume a role. Use `StringEquals` nos dois campos sempre que der.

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
| [aws_iam_openid_connect_provider.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_url"></a> [url](#input\_url) | URL do issuer OIDC, igual ao campo iss dos tokens: https://, sem barra no final (ex.: https://meu-bucket.s3.us-east-1.amazonaws.com). | `string` | n/a | yes |
| <a name="input_client_id_list"></a> [client\_id\_list](#input\_client\_id\_list) | Audiences aceitas (campo aud dos tokens). Para trocar tokens por credenciais no STS, use sts.amazonaws.com. | `set(string)` | <pre>[<br/>  "sts.amazonaws.com"<br/>]</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags aplicadas ao OIDC Provider. | `map(string)` | `{}` | no |
| <a name="input_thumbprint_list"></a> [thumbprint\_list](#input\_thumbprint\_list) | Thumbprints SHA-1 (40 caracteres hexadecimais) do certificado do issuer, até 5. Com null, a AWS valida pela cadeia de CAs conhecidas, o que basta para issuers no S3, EKS ou GitHub. | `list(string)` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN do OIDC Provider (principal Federated nas trust policies). |
| <a name="output_issuer_host"></a> [issuer\_host](#output\_issuer\_host) | URL do issuer sem https://, prefixo das chaves de condição nas trust policies (<issuer\_host>:aud e <issuer\_host>:sub). |
| <a name="output_url"></a> [url](#output\_url) | URL do issuer, como informada em var.url. |
<!-- END_TF_DOCS -->
