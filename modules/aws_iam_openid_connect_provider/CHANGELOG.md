# Changelog - aws_iam_openid_connect_provider

Todas as mudanças relevantes deste módulo são documentadas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o módulo usa [Versionamento Semântico](https://semver.org/lang/pt-BR/), com tags `aws_iam_openid_connect_provider/vX.Y.Z`.

## [Não publicado]

## [0.1.0] - 2026-12-01

### Adicionado

- IAM OIDC Provider com `url` validada (https://, sem barra no final, até 255 caracteres).
- Audiences em `client_id_list` (padrão `sts.amazonaws.com`, de 1 a 100).
- `thumbprint_list` opcional (até 5 SHA-1); com `null`, a AWS valida o certificado pela cadeia de CAs.
- Outputs `arn`, `url` e `issuer_host` (a URL sem `https://`, prefixo das chaves de condição nas trust policies).
- Requer Terraform `>= 1.11` e provider AWS `>= 6.0, < 7.0`.
