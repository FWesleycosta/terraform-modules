# Módulo keycloak_realm

Cria um realm do Keycloak com padrões seguros:

- **HTTPS** exigido fora da rede privada (`ssl_required = "external"`) ou sempre (`all`). O valor `none` não é aceito.
- **Proteção contra força bruta** ligada: 5 erros bloqueiam por 60 s, com bloqueio crescente até 15 min.
- **Política de senha** com 12 caracteres no mínimo, diferente do usuário e do e-mail e sem repetir as 3 últimas.
- **Login** por usuário ou e-mail, sem cadastro aberto e sem reset de senha (os dois dependem de SMTP, fora deste módulo).
- **Idioma** pt-BR por padrão, com inglês como alternativa.
- **Organizations** opcional (`organizations_enabled`), para multi-tenant num realm só.
- **Proteção contra destroy** do Terraform ligada (`deletion_protection`).

Os tempos de sessão e token seguem os padrões do Keycloak e podem ser trocados em `sessions`.

Fora do escopo (use outros recursos ou módulos em composição): clients, organizations, mappers, usuários, grupos, papéis, SMTP e fluxos de autenticação.

## Uso

```hcl
module "keycloak_realm" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/keycloak_realm?ref=keycloak_realm/v0.1.0"

  realm        = "minha-app"
  display_name = "Minha App"
}
```

Realm multi-tenant, com Organizations e "Lembrar de mim":

```hcl
module "keycloak_realm" {
  source = "git::https://github.com/FWesleycosta/terraform-modules.git//modules/keycloak_realm?ref=keycloak_realm/v0.1.0"

  realm                 = "meu-produto"
  display_name          = "Meu Produto"
  organizations_enabled = true

  login = {
    remember_me = true
  }
}

resource "keycloak_organization" "cliente" {
  realm_internal_id = module.keycloak_realm.internal_id
  name              = "cliente-a"
  enabled           = true

  domain {
    name = "cliente-a.com.br"
  }
}
```

Veja também [`examples/basico`](examples/basico) e [`examples/completo`](examples/completo).

## Observações

- O provider se autentica no Keycloak, de preferência por client credentials num client do realm `master` com o papel `admin`. A configuração do provider é de quem consome.
- Com `deletion_protection = true`, um `terraform destroy` ou a remoção do módulo falha. Para apagar de propósito, aplique antes com `false`.
- Trocar `realm` renomeia o realm no lugar (o `internal_id` não muda), mas muda o issuer dos tokens (`/realms/<nome>`), e as aplicações precisam ser ajustadas. Recursos do realm ligados por `realm_id` (o nome) são recriados, com perda de dados; ligue-os pelo output `internal_id` em `realm_internal_id`, que exige o papel `view-realm` para a conta do provider.
- `duplicate_emails_allowed` fica sempre `false`, como o Keycloak exige quando o login por e-mail está ligado.
- `reset_password_allowed` e `verify_email` só funcionam com SMTP configurado no realm.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_keycloak"></a> [keycloak](#requirement\_keycloak) | >= 5.11, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_keycloak"></a> [keycloak](#provider\_keycloak) | >= 5.11, < 6.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [keycloak_realm.this](https://registry.terraform.io/providers/keycloak/keycloak/latest/docs/resources/realm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_realm"></a> [realm](#input\_realm) | Nome do realm, único no Keycloak e usado nas URLs (/realms/<nome>). De 1 a 36 caracteres: minúsculas, números, - e \_, começando por letra ou número. O realm master não é aceito. | `string` | n/a | yes |
| <a name="input_attributes"></a> [attributes](#input\_attributes) | Atributos livres do realm (chave e valor). | `map(string)` | `{}` | no |
| <a name="input_brute_force_detection"></a> [brute\_force\_detection](#input\_brute\_force\_detection) | Bloqueio temporário depois de várias senhas erradas. Com null, desligado. Padrões:<br/>- max\_login\_failures: erros antes do bloqueio (5);<br/>- wait\_increment\_seconds: duração de cada bloqueio, que cresce a cada novo bloqueio (60);<br/>- max\_failure\_wait\_seconds: teto do bloqueio (900);<br/>- failure\_reset\_time\_seconds: quando a contagem de erros zera (43200, 12 h);<br/>- permanent\_lockout: bloqueia de vez em vez de esperar (false). | <pre>object({<br/>    max_login_failures         = optional(number, 5)<br/>    wait_increment_seconds     = optional(number, 60)<br/>    max_failure_wait_seconds   = optional(number, 900)<br/>    failure_reset_time_seconds = optional(number, 43200)<br/>    permanent_lockout          = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Com true, o Terraform se recusa a apagar o realm (e os usuários dele). Para destruir de propósito, passe false e aplique antes. | `bool` | `true` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Nome mostrado na tela de login e no console. Com null, o Keycloak mostra o nome do realm. | `string` | `null` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Com false, usuários e clients não conseguem acessar o realm. | `bool` | `true` | no |
| <a name="input_internationalization"></a> [internationalization](#input\_internationalization) | Idiomas da tela de login e dos e-mails. default\_locale precisa estar em supported\_locales. Com null, sem internacionalização (só inglês). | <pre>object({<br/>    supported_locales = set(string)<br/>    default_locale    = string<br/>  })</pre> | <pre>{<br/>  "default_locale": "pt-BR",<br/>  "supported_locales": [<br/>    "pt-BR",<br/>    "en"<br/>  ]<br/>}</pre> | no |
| <a name="input_login"></a> [login](#input\_login) | Opções da tela de login:<br/>- registration\_allowed: mostra o link de cadastro aberto (padrão false);<br/>- reset\_password\_allowed: mostra "Esqueci minha senha" (padrão false; precisa de SMTP configurado no realm);<br/>- remember\_me: mostra "Lembrar de mim" (padrão false);<br/>- verify\_email: exige confirmar o e-mail (padrão false; precisa de SMTP);<br/>- login\_with\_email\_allowed: aceita o e-mail no lugar do usuário (padrão true; e-mails duplicados ficam proibidos). | <pre>object({<br/>    registration_allowed     = optional(bool, false)<br/>    reset_password_allowed   = optional(bool, false)<br/>    remember_me              = optional(bool, false)<br/>    verify_email             = optional(bool, false)<br/>    login_with_email_allowed = optional(bool, true)<br/>  })</pre> | `{}` | no |
| <a name="input_organizations_enabled"></a> [organizations\_enabled](#input\_organizations\_enabled) | Liga o suporte a Organizations (multi-tenant num realm só: cada organization agrupa usuários e pode ir no token). | `bool` | `false` | no |
| <a name="input_password_policy"></a> [password\_policy](#input\_password\_policy) | Política de senha no formato do Keycloak (ex.: length(12) and notUsername). Com null, sem política. | `string` | `"length(12) and notUsername and notEmail and passwordHistory(3)"` | no |
| <a name="input_sessions"></a> [sessions](#input\_sessions) | Tempos de sessão e token, no formato de duração do Go (ex.: 30m, 10h, 1h30m). Os padrões são os do Keycloak:<br/>- sso\_session\_idle\_timeout: sessão parada expira (padrão 30m);<br/>- sso\_session\_max\_lifespan: sessão expira mesmo em uso (padrão 10h);<br/>- access\_token\_lifespan: validade do access token (padrão 5m). | <pre>object({<br/>    sso_session_idle_timeout = optional(string, "30m")<br/>    sso_session_max_lifespan = optional(string, "10h")<br/>    access_token_lifespan    = optional(string, "5m")<br/>  })</pre> | `{}` | no |
| <a name="input_ssl_required"></a> [ssl\_required](#input\_ssl\_required) | Quando o Keycloak exige HTTPS: external (só para IPs fora da rede privada) ou all (sempre). O valor none não é aceito. | `string` | `"external"` | no |
| <a name="input_themes"></a> [themes](#input\_themes) | Temas do realm (login, account, email). Com null em cada um, fica o tema padrão do Keycloak. | <pre>object({<br/>    login   = optional(string)<br/>    account = optional(string)<br/>    email   = optional(string)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID do realm no Terraform (o nome do realm). |
| <a name="output_internal_id"></a> [internal\_id](#output\_internal\_id) | ID interno do realm (UUID), que não muda se o realm for renomeado. Use em realm\_internal\_id nos recursos do realm (clients, organizations, mappers). |
| <a name="output_realm"></a> [realm](#output\_realm) | Nome do realm (o que aparece nas URLs /realms/<nome>, ex.: no issuer do OIDC). |
<!-- END_TF_DOCS -->
