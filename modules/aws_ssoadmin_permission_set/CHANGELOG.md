# Changelog - aws_ssoadmin_permission_set

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_ssoadmin_permission_set/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-11-30

### Adicionado

- Permission set do IAM Identity Center com `name`, `description` e `session_duration` (padrão `PT1H`, validado entre `PT1H` e `PT12H`).
- Policies gerenciadas pela AWS anexadas por `managed_policy_arns` (até 20, com o ARN como chave).
- Policy inline opcional (`inline_policy`).
- Vínculos com contas AWS (`account_assignments`) para usuários ou grupos, criados depois das policies.
- Outputs `arn`, `id` e `name`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.0, < 7.0`.
