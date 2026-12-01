# Changelog - aws_iam_role

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_iam_role/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-01

### Adicionado

- Role do IAM com `name`, `description`, `path` (padrão `/`), `max_session_duration` (padrão 3600, validado entre 3600 e 43200) e `permissions_boundary` opcional.
- Trust policy recebida pronta em `assume_role_policy` (JSON validado).
- Policies gerenciadas anexadas por `managed_policy_arns` (da AWS ou da conta, até 20, com o ARN como chave).
- Policies inline por `inline_policies` (a chave é o nome da policy).
- Anexos em `aws_iam_role_policy_attachment` e `aws_iam_role_policy`, sem os argumentos depreciados do `aws_iam_role`.
- Outputs `arn`, `name` e `unique_id`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.0, < 7.0`.
