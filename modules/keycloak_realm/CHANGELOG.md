# Changelog - keycloak_realm

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `keycloak_realm/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-04

### Adicionado

- Realm do Keycloak com `realm` (validado, sem `master`), `display_name`, `enabled`, `attributes` e `organizations_enabled` (padrão `false`).
- `ssl_required` com `external` (padrão) ou `all`.
- Opções de login em `login`: sem cadastro aberto, sem reset de senha, sem "Lembrar de mim", sem verificação de e-mail e com login por e-mail (e-mails duplicados proibidos).
- `password_policy` com padrão `length(12) and notUsername and notEmail and passwordHistory(3)`.
- Tempos de sessão e token em `sessions` (padrões do Keycloak: 30m, 10h e 5m), validados no formato de duração do Go.
- `internationalization` com pt-BR padrão e inglês, opcional.
- Temas opcionais em `themes` (login, account e email).
- Proteção contra força bruta ligada por padrão em `brute_force_detection` (5 erros, bloqueio de 60 s até 900 s), opcional.
- Proteção contra destroy do Terraform (`deletion_protection`, padrão `true`).
- Outputs `id`, `realm` e `internal_id`.
- Requer Terraform `>= 1.11` e provider `keycloak/keycloak` `>= 5.11, < 6.0` (renomear o realm no lugar e `realm_internal_id` só existem a partir da 5.11).
