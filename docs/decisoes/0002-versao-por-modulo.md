# ADR-0002: Versionar cada módulo de forma independente no monorepo

- **Status:** aceito
- **Data:** 05/10/2026 (registrado em 22/12/2026)
- **Responsáveis:** @FWesleycosta

Todos os módulos Terraform ficam num repositório só (monorepo), mas cada um tem a própria versão e é publicado sozinho. Assim, a manutenção fica num lugar só, e quem consome atualiza apenas o módulo que usa.

## Contexto

Os módulos cobrem recursos bem diferentes, como buckets S3, máquinas virtuais no Proxmox VE e realms do Keycloak. Eles mudam em ritmos diferentes, e um consumidor pode usar um deles sem usar os outros.

A manutenção, por outro lado, é igual para todos: a mesma validação no CI, as mesmas regras de lint (`.tflint.hcl`), o mesmo formato de documentação (`.terraform-docs.yml`) e as mesmas regras de contribuição.

## Alternativas consideradas

| Alternativa | Prós | Contras |
|---|---|---|
| Monorepo com versão por módulo (escolhida) | Configuração num lugar só; publicação independente | Publicação repetida por módulo; tags de todos os módulos no mesmo repositório |
| Monorepo com versão única | Uma tag e uma publicação para tudo | Uma correção num módulo gera versão nova para todos, inclusive os que não mudaram |
| Um repositório por módulo | Publicação independente; o consumidor baixa só o que usa | CI, lint, documentação e regras do GitHub se repetem em cada repositório |

## Decisão

Vamos manter os módulos num monorepo e versionar cada um de forma independente:

- Cada módulo fica em `modules/<modulo>/`, com o próprio `CHANGELOG.md`.
- A versão segue o SemVer (`MAJOR.MINOR.PATCH`) e é publicada com uma tag `<modulo>/vX.Y.Z` e uma release no GitHub. As regras de cada número estão em [Versionamento](../../README.md#versionamento).
- Quem consome fixa a versão pela tag, no `?ref=` do endereço do módulo, como em [Como consumir](../../README.md#como-consumir).
- Uma tag publicada nunca é apagada nem movida. Uma versão com problema é corrigida por uma versão nova.

## Consequências

- **Positivas:**
  - Uma melhoria no CI ou no lint vale para todos os módulos num PR só.
  - Publicar um módulo não muda nada para quem usa os outros.
- **Negativas e o que aceitamos perder:**
  - A publicação é manual: se um PR gera versão nova em três módulos, o responsável pelo repositório cria três tags e três releases. Mudança só de documentação ou de testes não gera versão.
  - O `terraform init` do consumidor clona o monorepo, mesmo que ele use um módulo só.
  - As tags não têm proteção no GitHub: não apagar nem mover uma tag é convenção, e nenhuma regra impede.
- **Como verificamos que a decisão continua sendo seguida:**
  - O responsável pelo repositório confere a versão, o `CHANGELOG.md` e a tag a cada publicação, pelo runbook [Publicar uma versão de módulo](../runbooks/publicar-versao-de-modulo.md). Não há verificação automática.

## Referências

- [ADR-0001: Usar trunk-based com squash na `main`](0001-trunk-based-com-squash.md), que tem a versão por módulo como motivo
- [Arquitetura do monorepo de módulos](../arquitetura/monorepo-de-modulos.md)
