# ADR-0003: Validar no CI só os módulos alterados

- **Status:** aceito
- **Data:** 05/10/2026 (registrado em 22/12/2026)
- **Responsáveis:** @FWesleycosta

Em cada pull request (PR), o CI valida só os módulos que o PR alterou, e não o repositório inteiro. O motivo é a rapidez: o trabalho do CI acompanha o tamanho do PR, e não o número de módulos.

## Contexto

Os módulos ficam num repositório só, cada um com a própria versão ([ADR-0002](0002-versao-por-modulo.md)). A maior parte dos PRs muda um módulo.

O CI valida cada módulo em duas versões do Terraform, a mínima suportada e a mais recente. Isso dá dois jobs por módulo. Se cada PR validasse tudo, cada módulo novo deixaria todos os PRs mais pesados, inclusive os que não têm relação com ele.

## Alternativas consideradas

| Alternativa | Prós | Contras |
|---|---|---|
| Um workflow que detecta os módulos alterados (escolhida) | O CI acompanha o tamanho do PR; configuração num lugar só | Módulo que não muda fica sem validação |
| Validar todos os módulos em todo PR | Cobertura total em cada PR | O CI cresce a cada módulo novo |
| Um workflow por módulo, com filtro de `paths` | Também roda só o necessário | Repete a configuração em cada módulo e complica o check obrigatório, porque um workflow que não roda não reporta resultado |

## Decisão

Vamos validar em cada PR só os módulos alterados, num workflow único (`.github/workflows/ci.yml`):

- O CI compara o PR com a `main` e monta a lista dos módulos com arquivos alterados.
- Se o PR muda a configuração compartilhada (`.tflint.hcl`, `.terraform-docs.yml` ou o próprio `ci.yml`), o CI valida todos os módulos.
- O job `ci-ok` resume o resultado num check só, que é obrigatório para o merge. Um PR que não altera módulos também termina com o `ci-ok` verde.
- Para validar todos os módulos a qualquer momento, o responsável pelo repositório dispara o workflow `ci` à mão, na aba Actions, com a opção `todos` marcada.

## Consequências

- **Positivas:**
  - Um PR de um módulo roda dois jobs de validação, tenha o repositório 10 ou 50 módulos.
  - Um módulo novo entra no CI sem mudança no workflow: basta criar a pasta em `modules/`.
- **Negativas e o que aceitamos perder:**
  - Um módulo parado pode deixar de funcionar com uma versão nova do Terraform ou do provider sem ninguém perceber. Não há execução agendada nem frequência definida para o disparo manual. O problema só aparece no próximo PR do módulo, num PR que mude a configuração compartilhada ou num disparo manual. Nos dois últimos casos, a falha pode ser antiga, e não do PR.
- **Como verificamos que a decisão continua sendo seguida:**
  - O job "Detectar módulos alterados" mostra no log a lista de módulos de cada PR.
  - O ruleset `exige-ci-ok` bloqueia o merge enquanto o `ci-ok` não estiver verde. Os detalhes estão em [Proteção da `main`](../arquitetura/monorepo-de-modulos.md#proteção-da-main).

## Referências

- [ADR-0002: Versionar cada módulo de forma independente no monorepo](0002-versao-por-modulo.md)
- [Pipeline: CI, release dos módulos e portal](../pipelines/ci-e-release-de-modulos.md)
