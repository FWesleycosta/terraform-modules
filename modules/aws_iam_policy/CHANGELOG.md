# Changelog - aws_iam_policy

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_iam_policy/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-11

### Adicionado

- Policy gerenciada do IAM com `name`, `description` opcional, `path` (padrão `/`) e `tags`.
- Documento recebido pronto em `policy` (JSON validado).
- Outputs `arn`, `name` e `policy_id`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.0, < 7.0`.
