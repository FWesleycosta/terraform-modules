# ADR-0001: Usar trunk-based com squash na `main`

- **Status:** aceito
- **Data:** 05/10/2026 (registrado em 22/12/2026)
- **Responsáveis:** @FWesleycosta

Toda mudança neste repositório sai da `main` numa branch e volta para ela por pull request (PR), como um único commit (squash). Não existe `develop`. O motivo é a versão por módulo: cada módulo é publicado sozinho, no próprio ritmo.

## Contexto

O repositório reúne vários módulos Terraform. Cada um tem a própria versão, o próprio `CHANGELOG.md` e a própria tag, no formato `<modulo>/vX.Y.Z`. Uma correção num módulo precisa ser publicada sem esperar mudanças em outro.

O número da versão sai dos commits que tocaram o módulo desde a última tag dele, no padrão Conventional Commits: `fix` sobe o PATCH, `feat` sobe o MINOR. As regras completas estão no runbook [Publicar uma versão de módulo](../runbooks/publicar-versao-de-modulo.md). Por isso, o histórico da `main` precisa ser fácil de ler por módulo.

## Alternativas consideradas

| Alternativa | Prós | Contras |
|---|---|---|
| Trunk-based com squash (escolhida) | Um commit por PR; cada módulo é publicado logo depois do merge | O histórico interno do PR não chega à `main` |
| Git Flow (`develop`, `release/vX.Y.Z` e `main`) | Há uma branch de integração antes da `main` | A `develop` e a `release/vX.Y.Z` juntam módulos com ritmos diferentes numa versão única |
| Trunk-based com merge commit ou rebase | Preserva os commits do PR | Os commits intermediários chegam à `main`, e a versão deixa de sair de um único título por PR |

## Decisão

Vamos usar trunk-based, com o squash como único tipo de merge:

- A branch sai da `main` e volta para a `main` por PR.
- O título do PR segue o padrão `tipo(<modulo>): descrição`, porque ele vira a mensagem do commit. Mudança fora dos módulos usa outro escopo ou nenhum, como `docs: ...`, e não gera versão.
- O responsável publica a versão à mão: depois do merge, cria a tag do módulo na `main`, seguindo o runbook.

## Consequências

- **Positivas:**
  - Cada módulo é publicado sem esperar os outros.
  - Cada PR é um commit na `main`, o que facilita definir a versão e reverter uma mudança.
- **Negativas e o que aceitamos perder:**
  - Os commits intermediários ficam só no PR, no GitHub.
  - Um título de PR com o tipo errado leva à versão errada. Nenhum check confere o título: o responsável confere antes do merge e de novo no diagnóstico do runbook, antes de criar a tag.
  - Não há branch de integração: o que entra na `main` precisa estar pronto. Quem já consome um módulo não é afetado, porque fixa a versão pela tag, no `?ref=` do endereço do módulo.
- **Como verificamos que a decisão continua sendo seguida:**
  - O repositório só tem o squash habilitado no GitHub, com o título do PR como mensagem do commit.
  - Os rulesets da `main` exigem PR e CI verde. Os detalhes estão em [Proteção da `main`](../arquitetura/monorepo-de-modulos.md#proteção-da-main).

## Referências

- [README, seção "Como contribuir"](../../README.md#como-contribuir)
- [Pipeline: CI, release dos módulos e portal](../pipelines/ci-e-release-de-modulos.md)
