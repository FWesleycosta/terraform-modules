# Changelog - aws_organizations_policy

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_organizations_policy/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-11-30

### Adicionado

- Política da AWS Organizations com `name`, `description`, `type` (SCP, RCP, Tag, Backup, AI opt-out, Chatbot e Declarative EC2) e `content` em JSON.
- Attachments na root, em OUs ou em contas por `target_ids`, com chaves fixas no state.
- Outputs `id` e `arn`.
- Requer Terraform `>= 1.11` e provider AWS `>= 6.0, < 7.0`.
