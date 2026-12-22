# Pipeline: CI, release dos módulos e portal

## O que o pipeline entrega

Este repositório não implanta infraestrutura. Ele entrega versões de módulos Terraform: cada versão é uma tag `<modulo>/vX.Y.Z` na `main`, e quem consome fixa essa tag no `source` (veja "Como consumir" no [README da raiz](../../README.md#como-consumir)). Também entrega o portal de documentação no GitHub Pages.

São quatro partes:

- **CI automático:** o workflow `ci` valida os módulos alterados em todo pull request para a `main` (`.github/workflows/ci.yml`).
- **Validação do catálogo:** o workflow `catalogo` confere em todo pull request se o cadastro do repositório no Backstage segue o padrão (`.github/workflows/catalogo.yml`).
- **Release manual:** depois do merge, o responsável cria a tag do módulo e a release no GitHub. Nenhum workflow roda em tags, então essa parte não tem automação. O passo a passo está no runbook [Publicar uma versão de módulo](../runbooks/publicar-versao-de-modulo.md).
- **Portal automático:** o workflow `portal` republica o portal a cada merge na `main` que mude a documentação (`.github/workflows/portal.yml`).

Responsável pelo pipeline e pelo repositório: @FWesleycosta.

## Do pull request à versão publicada

O diagrama mostra o caminho de uma mudança num módulo até a versão publicada. Repare no losango: os rulesets `exige-ci-ok` e `exige-catalogo` tornam os dois checks obrigatórios, e o GitHub bloqueia o merge enquanto algum deles não estiver verde (veja [Gatilhos e aprovações](#gatilhos-e-aprovações)). Depois do merge, o portal é republicado sozinho; a tag e a release, não.

```mermaid
---
title: Do pull request à versão publicada
---
flowchart LR
    accTitle: Fluxo do pull request à versão publicada de um módulo
    accDescr: O pull request para a main dispara o CI, que detecta os módulos alterados, valida cada um numa matriz e consolida o resultado no ci-ok. O mesmo pull request dispara o workflow catalogo, que confere o catalog-info.yaml. Com algum dos dois checks vermelho, o GitHub bloqueia o merge e a correção volta para o PR. Com os dois verdes, o PR entra na main por squash. O merge dispara o workflow portal, que republica o portal no GitHub Pages, e o responsável cria à mão a tag do módulo e a release no GitHub.
    pr["PR para a main"] --> detectar["Job detectar"]
    detectar --> matriz["Job modulo: matriz por módulo e versão do Terraform"]
    matriz --> ciok["Job ci-ok"]
    pr --> catalogo["Workflow catalogo"]
    ciok --> verde{"ci-ok e catálogo verdes? (exigidos pelos rulesets)"}
    catalogo --> verde
    verde -- não --> corrigir["Corrigir no PR"]
    corrigir --> pr
    verde -- sim --> squash["Squash na main"]
    squash --> portal["Workflow portal (automático)"]
    squash --> tag["Tag modulo/vX.Y.Z (manual)"]
    tag --> release["GitHub Release (manual)"]
```

No mesmo PR da mudança entram o `CHANGELOG.md` do módulo, já com a seção da versão nova e a data do merge, e a linha do módulo no índice do README da raiz, com a versão apontando para esse CHANGELOG (`README.md`, linha 59). No mesmo dia do merge, o responsável publica a tag e a release. Uma tag publicada nunca é apagada nem movida.

### Quem participa da publicação de uma versão

O diagrama de sequência mostra, na ordem, quem age em cada passo da publicação. Os participantes são os contêineres do [diagrama de contêineres](../arquitetura/monorepo-de-modulos.md#contêineres-onde-ficam-os-módulos-e-o-que-executa). O ponto a observar é o passo 6: o merge só acontece com os dois checks verdes. Os passos 7 e 8 correm sozinhos; os passos 9 e 10 dependem do responsável.

```mermaid
---
title: Publicação de uma versão de módulo
---
sequenceDiagram
    accTitle: Quem participa da publicação de uma versão de módulo
    accDescr: O responsável abre o PR no repositório, que dispara os workflows ci e catalogo. Cada um reporta o seu check. Com os dois verdes, o responsável faz o merge por squash. O push na main dispara o workflow portal, que publica o portal no GitHub Pages. Em seguida, o responsável cria e envia a tag do módulo e publica a release no GitHub Releases.
    autonumber
    actor resp as Responsável
    participant repo as Repositório Git
    participant ci as Workflow ci
    participant cat as Workflow catalogo
    participant portal as Workflow portal
    participant pages as GitHub Pages
    participant rel as GitHub Releases

    resp->>repo: Abre o PR com o CHANGELOG e o índice do README
    repo->>ci: Dispara a validação (pull_request)
    repo->>cat: Dispara a conferência do catálogo (pull_request)
    ci-->>repo: Reporta o check ci-ok
    cat-->>repo: Reporta o check Catálogo no padrão
    resp->>repo: Faz o merge por squash, só com os dois checks verdes
    repo->>portal: Dispara a publicação (push na main)
    portal->>pages: Publica o portal (deploy-pages)
    resp->>repo: Cria e envia a tag modulo/vX.Y.Z (git tag -a, git push)
    resp->>rel: Publica a release (gh release create --verify-tag)
```

### Como o CI escolhe os módulos

O job `detectar` monta a lista de módulos que a matriz vai validar (`ci.yml`, linhas 30 a 100). O ponto mais importante do diagrama: mudar a configuração compartilhada da raiz faz o CI validar todos os módulos.

```mermaid
---
title: Escolha dos módulos validados pelo CI
---
flowchart TD
    accTitle: Decisões do job detectar
    accDescr: Num workflow_dispatch com todos marcado, o job valida todos os módulos. Nos outros casos, ele compara a branch com a base. Se a configuração compartilhada mudou, valida todos, senão só os módulos com arquivos alterados. Em seguida descarta módulos que não existem mais e falha se algum nome não estiver em snake_case.
    evento["Evento do workflow"] --> manual{"workflow_dispatch com todos marcado?"}
    manual -- sim --> todos["Todos os módulos"]
    manual -- não --> diff["git diff base...HEAD"]
    diff --> comp{"Mudou .tflint.hcl, .terraform-docs.yml ou ci.yml?"}
    comp -- sim --> todos
    comp -- não --> alterados["Só módulos com arquivos alterados"]
    todos --> existe["Descarta módulos que não existem mais"]
    alterados --> existe
    existe --> nome{"Nome em snake_case?"}
    nome -- não --> falha["Job falha"]
    nome -- sim --> lista["Lista JSON para a matriz"]
```

Detalhes:

- A base da comparação é `origin/<branch base do PR>` no `pull_request` e `origin/main` no `workflow_dispatch` (linhas 59 a 64).
- Um módulo é qualquer pasta direta de `modules/` (linha 53).
- O nome precisa casar com `^[a-z][a-z0-9_]*$` (linha 77). Um nome inválido derruba o job com uma mensagem de erro por módulo, em vez de sumir da matriz em silêncio (linhas 91 a 96).
- Se nenhum módulo mudou, por exemplo num PR que só altera a `docs/` ou o `README.md`, a lista sai vazia e o job `modulo` é pulado (linha 105).

## Etapas do CI

Referência das etapas do workflow `ci`. Os passos do job `modulo` rodam dentro de `modules/<modulo>` (linhas 116 a 118).

| Etapa | O que faz | Onde está definido | Versão do Terraform | Falha bloqueia? |
|---|---|---|---|---|
| Detectar módulos alterados | Monta a lista de módulos da matriz | `ci.yml`, linhas 30 a 100 | Não usa | Sim, faz o `ci-ok` falhar |
| `terraform fmt` | `terraform fmt -check -recursive -diff` | `ci.yml`, linhas 131 e 132 | `~1.11.0` e `latest` | Sim |
| `init` e `validate` do módulo | `init -backend=false` e `validate` | `ci.yml`, linhas 134 a 137 | `~1.11.0` e `latest` | Sim |
| `init` e `validate` dos exemplos | O mesmo para cada pasta em `examples/*/` | `ci.yml`, linhas 139 a 147 | `~1.11.0` e `latest` | Sim |
| `terraform test` | Roda os arquivos `tests/*.tftest.hcl`, com provider simulado (`mock_provider`) | `ci.yml`, linhas 149 e 150 | `~1.11.0` e `latest` | Sim |
| TFLint | Regras do `.tflint.hcl`: preset `recommended` e plugin AWS | `ci.yml`, linhas 153 a 166, e `.tflint.hcl` | Só `latest` | Sim |
| Trivy | `trivy config --exit-code 1 --severity HIGH,CRITICAL .` | `ci.yml`, linhas 168 a 177 | Só `latest` | Sim, para achados HIGH e CRITICAL |
| terraform-docs | Confere se o README do módulo está igual ao gerado (`--output-check`) | `ci.yml`, linhas 179 a 193, e `.terraform-docs.yml` | Só `latest` | Sim |
| `ci-ok` | Falha se algum job anterior terminou em `failure` ou `cancelled` | `ci.yml`, linhas 195 a 212 | Não usa | É o resultado consolidado |

Por que duas versões do Terraform: `~1.11.0` é a mínima de todos os módulos (`required_version >= 1.11`) e `latest` é a mais recente (linhas 112 a 115). A matriz usa `fail-fast: false` (linha 109), então uma combinação que falha não cancela as outras. TFLint, Trivy e terraform-docs não dependem da versão do Terraform e rodam só na combinação `latest` (linha 152).

O plugin AWS do TFLint é carregado para todos os módulos, inclusive o Proxmox; as regras dele só se aplicam a recursos `aws_*`.

O `ci-ok` roda sempre (`if: always()`, linha 200). Job pulado conta como sucesso, então um PR sem módulos alterados termina com o `ci-ok` verde.

As mesmas verificações podem rodar na sua máquina. Os comandos estão em [Validação local](../../README.md#validação-local).

## Validação do catálogo

O repositório está cadastrado no Backstage, o portal que reúne os serviços e as bibliotecas do responsável, pelo `catalog-info.yaml`. O workflow `catalogo` confere esse cadastro em todo PR para a `main`, mesmo nos que não alteram o arquivo, e reporta o check `catalogo / Catálogo no padrão`, obrigatório para o merge.

O `catalogo.yml` só chama o workflow reutilizável `validar-catalogo.yml`, do repositório `FWesleycosta/Reusable-Actions`, compartilhado pelos repositórios que têm `catalog-info.yaml`. O que ele confere:

| Conferência | O que reprova o PR |
|---|---|
| Formato | Campo obrigatório faltando ou valor fora do padrão de nomenclatura, por exemplo um item de `metadata.tags` que não está na lista permitida |
| Referências | Dono (`spec.owner`) que não é um time, ou sistema (`spec.system`) que não existe no catálogo. A área (`spec.domain`) só é conferida em entidades do tipo `System`, que este repositório não tem |
| Descrição | `metadata.description` igual ao título |
| Dono no `CODEOWNERS` | Linha `*` diferente das pessoas do time dono. Este repositório não tem `CODEOWNERS`, então o passo só avisa e passa |

Os times, sistemas e áreas válidos vêm do `catalog/entities.yaml` do repositório `FWesleycosta/backstage`, lido com o secret `CATALOGO_TOKEN`.

### O que fica fixo e o que acompanha a `main`

| Parte | De onde vem | Quem atualiza |
|---|---|---|
| Workflow reutilizável (os passos, inclusive o que recebe o token) | SHA da v1.18.0 (`catalogo.yml`, linha 9) | Dependabot, toda semana |
| Regras (pasta `catalogo/` do `Reusable-Actions`: `schema.json`, `validar.py` e `codeowners.py`) | `main` do `Reusable-Actions`, valor padrão do parâmetro `versao` do workflow reutilizável | Valem assim que entram na `main` de lá |
| Times, sistemas e áreas | Branch padrão do `backstage` | Valem assim que entram lá |
| Actions usadas dentro do workflow reutilizável | Versão MAJOR (`actions/checkout@v4` e `actions/setup-python@v5`) | Mudam no `Reusable-Actions` e chegam aqui com o SHA novo |

A divisão é proposital. O código que recebe o token só muda por um PR neste repositório, e o padrão do catálogo continua central: um valor novo liberado para `metadata.tags`, por exemplo, vale aqui sem outro PR. A contrapartida é que uma mudança nas regras pode reprovar um PR daqui que não mexeu no `catalog-info.yaml`.

### Se o check falhar

Depois de uma correção feita fora do PR, rode o check de novo pela aba Actions ou com `gh run rerun <id> --failed`.

- **O PR não mexeu no `catalog-info.yaml`:** as regras ou os times e sistemas mudaram depois do último PR. A anotação diz o que deixou de valer; trate como no item seguinte.
- **Erro no `catalog-info.yaml`:** a mensagem aparece como anotação no PR, com o campo e o motivo. Corrija o arquivo no mesmo PR. Se o valor estiver certo e o padrão não o conhecer, mude a origem: formato e listas permitidas ficam no `catalogo/schema.json` do `Reusable-Actions`; times e sistemas, no `catalog/entities.yaml` do `backstage`.
- **"Falta o secret CATALOGO_TOKEN":** o workflow rodou sem o token. É o que acontece em PRs de forks, que não recebem secrets. O secret precisa existir em dois lugares nas configurações do repositório: no Actions e no Dependabot, porque os PRs do Dependabot só leem o segundo (os dois cadastrados, conferido via API em 22/12/2026).
- **Erro do `curl` ao buscar times, sistemas e áreas:** o token pode ter expirado ou perdido o acesso ao `backstage`. Gere outro, só com leitura do conteúdo desse repositório, e troque nos dois lugares.

## Portal de documentação

O workflow `portal` gera uma página única com o `README.md` da raiz, os Markdown da `docs/` e os READMEs dos módulos, e a publica em https://fwesleycosta.github.io/terraform-modules/.

| Item | Valor | Onde está definido |
|---|---|---|
| Gatilho | Push na `main` que altere `README.md`, `docs/**`, `modules/*/README.md` ou o próprio `portal.yml`; ou à mão (`workflow_dispatch`) | `portal.yml`, linhas 5 a 13 |
| Geração | Action `FWesleycosta/portal-docs` v1.0.1, fixada pelo SHA, com os READMEs dos módulos incluídos | `portal.yml`, linhas 34 a 37 |
| Publicação | `actions/upload-pages-artifact` com a pasta `_portal`, espera de 60 segundos e `actions/deploy-pages`. A espera contorna o atraso do GitHub em listar o artefato ([issue #451](https://github.com/actions/deploy-pages/issues/451)) | `portal.yml`, linhas 38 a 46 |
| Concorrência | Um deploy por vez (grupo `pages`), sem cancelar o que está em andamento | `portal.yml`, linhas 20 a 22 |
| Configuração do repositório | Pages com origem "GitHub Actions" e HTTPS obrigatório (conferido via API em 24/11/2026) | `portal.yml`, linha 2 |

O portal não passa pelo `ci-ok`: o workflow roda depois do merge, e uma falha nele não desfaz o merge nem afeta as tags. Se falhar, dispare uma execução nova pela aba Actions ("Run workflow") ou com `gh workflow run portal.yml --ref main`. Não repita a que falhou: isso duplica o artefato `github-pages`, e o deploy dá erro.

As imagens da `docs/` entram embutidas na página. Por isso os diagramas C4 são versionados como `.drawio.svg`, o formato menor.

## Gatilhos e aprovações

- **`pull_request` para a `main`** (`ci.yml`, linhas 4 a 6). É o gatilho normal do CI e o único do `catalogo` (`catalogo.yml`, linhas 3 a 5).
- **`workflow_dispatch`** (`ci.yml`, linhas 7 a 12), disparado à mão na aba Actions. O input `todos` vem marcado por padrão e valida todos os módulos. Desmarcado, valida só os módulos alterados em relação à `origin/main`.
- **Concorrência do CI** (linhas 17 a 19): um push novo no mesmo PR cancela a execução anterior.

> [!NOTE]
> A `main` é protegida por três rulesets ativos do GitHub (conferido via API em 22/12/2026). O `exige-ci-ok` torna o `ci-ok` obrigatório, e o `exige-catalogo`, o `catalogo / Catálogo no padrão`. O `protege-main-develop` exige PR e commits assinados e bloqueia exclusão e force push. A tabela com as regras está em [Proteção da `main`](../arquitetura/monorepo-de-modulos.md#proteção-da-main).

- **Merge:** o repositório só tem o squash habilitado. Cada PR vira um único commit na `main`, criado e assinado pelo GitHub, com o título do PR seguido do número, por exemplo `feat(aws_s3_bucket): ... (#4)`. Por isso o título do PR precisa seguir o padrão `tipo(<modulo>): ...`: é dele que sai o tipo de versão (veja o [runbook de release](../runbooks/publicar-versao-de-modulo.md)).
- **Aprovação de PR:** o ruleset exige PR, mas com 0 aprovações, então o responsável faz o merge dos próprios PRs.
- **PRs de forks:** o gatilho é `pull_request`, e não `pull_request_target`, e o token do CI só tem permissão de leitura. O código vindo de um fork roda sem acesso a segredos e sem permissão de escrita. Sem o `CATALOGO_TOKEN`, o check do catálogo falha nesses PRs e bloqueia o merge; para aproveitar a contribuição, o responsável precisa levá-la para uma branch deste repositório. Além disso, o repositório exige aprovação para todos os contribuidores externos: o workflow só roda num PR de quem não é membro depois que o responsável aprovar a execução (conferido via API em 24/11/2026).
- **Tags e releases:** só o responsável cria. Não existe ruleset que proteja as tags.

### Limitação conhecida: `workflow_dispatch` na `main` com `todos` desmarcado

Disparado na própria `main` com `todos` desmarcado, o `git diff origin/main...HEAD` (linha 64) sai vazio. Nenhum módulo é validado e o `ci-ok` termina verde. Para validar a `main`, dispare com `todos` marcado, que é o padrão.

## Credenciais e permissões

- O token do `ci` só tem permissão de leitura do conteúdo (`ci.yml`, linhas 14 e 15).
- O token do `portal` lê o conteúdo e tem `pages: write` e `id-token: write`, que o `deploy-pages` exige para publicar (`portal.yml`, linhas 15 a 18). O deploy usa o ambiente `github-pages` (linhas 27 a 29).
- O `catalogo` recebe o secret `CATALOGO_TOKEN`, só de leitura do conteúdo do `FWesleycosta/backstage`, e o repassa ao workflow reutilizável (`catalogo.yml`, linhas 10 e 11). O job de lá só tem leitura do conteúdo deste repositório.
- Os checkouts do `ci` e do `portal` não guardam credenciais no repositório clonado (`persist-credentials: false`: `ci.yml`, linhas 41 e 123; `portal.yml`, linha 33).
- O `GITHUB_TOKEN` só é passado ao passo do TFLint (`ci.yml`, linhas 162 e 163), que o usa no `tflint --init` para baixar o plugin AWS do GitHub.
- O pipeline não acessa nenhuma conta de nuvem, servidor Proxmox nem Keycloak. O `init` roda com `-backend=false`, e os testes usam `mock_provider`.
- Toda GitHub Action e o workflow reutilizável do catálogo são fixados pelo SHA do commit, com a versão em comentário (`ci.yml`, linhas 38, 121, 126, 155 e 170; `portal.yml`, linhas 31, 34, 38 e 46; `catalogo.yml`, linha 9). As exceções estão em [O que fica fixo e o que acompanha a `main`](#o-que-fica-fixo-e-o-que-acompanha-a-main).
- O terraform-docs é baixado da release oficial e conferido pelo SHA-256 antes do uso (`ci.yml`, linhas 26, 27 e 179 a 189).

## Versões das ferramentas e como atualizá-las

| Item | Versão atual | Onde está fixada | Quem atualiza |
|---|---|---|---|
| GitHub Actions e workflow reutilizável | SHAs em `ci.yml`, `portal.yml` e `catalogo.yml` | `ci.yml`, linhas 38, 121, 126, 155 e 170; `portal.yml`, linhas 31, 34, 38 e 46; `catalogo.yml`, linha 9 | Dependabot, toda semana, num PR agrupado com prefixo `ci` (`.github/dependabot.yml`) |
| TFLint | v0.64.0 | `ci.yml`, linha 23 | Responsável, à mão |
| Plugin AWS do TFLint | 0.49.0 | `.tflint.hcl`, linhas 13 a 17 | Responsável, à mão |
| Trivy | v0.75.0 | `ci.yml`, linha 24 | Responsável, à mão |
| terraform-docs | v0.24.0 | `ci.yml`, linhas 25 a 27 (versão e SHA-256) | Responsável, à mão |
| Terraform | `~1.11.0` e `latest` | `ci.yml`, linhas 113 a 115 | `latest` acompanha a versão mais recente sozinho. A mínima muda junto com o `required_version` dos módulos |

O `dependabot.yml` diz que as ferramentas fixadas no `ci.yml` e o plugin do `.tflint.hcl` são atualizados manualmente (linhas 1 a 3). [A CONFIRMAR: com que frequência o responsável revisa essas versões.]

Ao atualizar o terraform-docs, troque também o `TERRAFORM_DOCS_SHA256` pelo valor do arquivo `.sha256sum` publicado na release da versão nova.

Qualquer PR que altere o `ci.yml` valida todos os módulos (linha 67), e isso inclui os PRs do Dependabot. Um PR que altere só o `portal.yml` ou o `catalogo.yml` não valida nenhum módulo.

## Como reverter

Uma tag publicada nunca é apagada nem movida. Para desfazer uma versão com problema:

1. Quem consome volta para a versão anterior trocando o `?ref=` do `source` para a tag anterior do módulo e roda `terraform init` de novo.
2. A correção entra num PR novo, como qualquer mudança, e sai como uma versão nova, seguindo as regras de [Versionamento](../../README.md#versionamento) do README.

Se o erro estiver na própria tag (commit errado ou número errado), o procedimento está em [Se não resolver](../runbooks/publicar-versao-de-modulo.md#se-não-resolver), no runbook de release.

## Referências

GITHUB. **Workflow syntax for GitHub Actions**. Disponível em: https://docs.github.com/actions/reference/workflows-and-actions/workflow-syntax. Acesso em: 6 out. 2026.

GITHUB. **Available rules for rulesets**. Disponível em: https://docs.github.com/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets. Acesso em: 6 out. 2026.

GITHUB. **Dependabot options reference**. Disponível em: https://docs.github.com/code-security/dependabot/working-with-dependabot/dependabot-options-reference. Acesso em: 6 out. 2026.

GITHUB. **Events that trigger workflows**. Disponível em: https://docs.github.com/actions/reference/workflows-and-actions/events-that-trigger-workflows. Acesso em: 6 out. 2026.

PRESTON-WERNER, Tom. **Versionamento Semântico 2.0.0**. Disponível em: https://semver.org/lang/pt-BR/. Acesso em: 6 out. 2026.
