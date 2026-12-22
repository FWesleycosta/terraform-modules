# Runbook: publicar uma versão de módulo

> [!NOTE]
> Quando usar: um PR que altera `modules/<modulo>/` acabou de entrar na `main` e o módulo precisa de uma versão nova. A visão geral do fluxo está em [Pipeline: CI, release dos módulos e portal](../pipelines/ci-e-release-de-modulos.md).

## Antes de começar

- **Quem executa:** só o responsável pelo repositório (@FWesleycosta) cria tags e releases.
- **Acessos necessários:**
  - permissão de escrita no repositório. Ele é público, então qualquer pessoa lê e clona, mas criar tag e release exige escrita;
  - GitHub CLI (`gh`) autenticado numa conta com essa permissão;
  - Git configurado para assinar tags com chave SSH, como todas as tags publicadas até hoje. Confira com `git config --get tag.gpgSign` (esperado: `true`) e `git config --get gpg.format` (esperado: `ssh`).
  - Um shell POSIX, como o Git Bash no Windows: os comandos abaixo usam aspas simples e sintaxe de `sh`.
- **Impacto esperado:** nenhum sobre quem já consome o módulo. Cada consumidor fixa uma tag no `?ref=` e só recebe a versão nova quando trocar essa referência.
- **Quando executar:** no mesmo dia do merge.
- **O que já precisa estar na `main`,** porque entra no próprio PR do módulo:
  - O `CHANGELOG.md` do módulo com a seção da versão nova (`## [X.Y.Z] - AAAA-MM-DD`), no formato Keep a Changelog. A data é a do merge. Se o merge acontecer num dia diferente do previsto, ajuste a data no PR antes de fazer o merge.
  - A linha do módulo no índice "Módulos" do `README.md` da raiz, com a versão nova na coluna "Versão atual" e link para o CHANGELOG do módulo: `[X.Y.Z](modules/<modulo>/CHANGELOG.md)`. O link aponta para o CHANGELOG, e não para a release, porque a release só passa a existir depois do merge.
  - Os exemplos do `README.md` do módulo com `?ref=<modulo>/vX.Y.Z` na versão nova. A tag só passa a existir na publicação, por isso publique no mesmo dia do merge.

> [!WARNING]
> Uma tag publicada (enviada ao `origin`) nunca é apagada nem movida. Confira a versão antes do `git push` da tag. Se uma versão sair com problema, a correção sai como uma versão nova.

## Diagnóstico: confirmar a versão

O tipo de versão sai dos Conventional Commits que tocaram o módulo desde a última tag dele. Com o squash, cada PR é um commit, e a mensagem é o título do PR. O diagrama mostra a decisão. Repare que, na série `0.x`, uma quebra de interface sobe o MINOR, e não o MAJOR. A versão escolhida precisa bater com a que já está no CHANGELOG.

```mermaid
---
title: Tipo de versão pelos commits do módulo
---
flowchart TD
    accTitle: Decisão do tipo de versão de um módulo
    accDescr: Sem commits no módulo desde a última tag, não há versão nova. Com algum commit marcado com exclamação ou BREAKING CHANGE, a versão é MAJOR, exceto na série 0.x, em que é MINOR. Senão, com algum feat é MINOR, e com algum fix ou perf é PATCH. Só docs, chore, ci ou test não geram versão.
    inicio["Commits em modules/modulo desde a última tag"] --> ha{"Há commits?"}
    ha -- não --> nenhuma["Sem versão nova"]
    ha -- sim --> quebra{"Algum tipo! ou BREAKING CHANGE?"}
    quebra -- sim --> serie{"Módulo na série 0.x?"}
    serie -- não --> major["MAJOR"]
    serie -- sim --> minor
    quebra -- não --> feat{"Algum feat?"}
    feat -- sim --> minor["MINOR"]
    feat -- não --> fix{"Algum fix ou perf?"}
    fix -- sim --> patch["PATCH"]
    fix -- não --> nenhuma
```

1. Atualize a `main` local:

   ```sh
   git switch main
   git pull --ff-only
   ```

2. Descubra a última tag do módulo:

   ```sh
   git describe --tags --abbrev=0 --match '<modulo>/v[0-9]*'
   ```

   Esperado: algo como `aws_s3_bucket/v0.1.1`. Se o comando falhar com `No names found`, o módulo nunca foi publicado (caso do `proxmox_virtual_environment_vm` até a primeira tag). Considere a versão base `0.0.0` e, no passo seguinte, liste todos os commits do módulo com `git log --format='%s%n%b' -- modules/<modulo>`.

3. Liste os commits do módulo desde essa tag:

   ```sh
   git log <ultima-tag>..HEAD --format='%s%n%b' -- modules/<modulo>
   ```

4. Aplique a decisão do diagrama sobre a versão base:
   - Algum commit com `!` depois do tipo (ex.: `feat(<modulo>)!:`) ou uma linha `BREAKING CHANGE:` no corpo → MAJOR (`X+1.0.0`). Na série `0.x`, a quebra sobe o MINOR (`0.Y+1.0`). A passagem para `1.0.0` não sai dos commits: é decisão do responsável.
   - Senão, algum `feat` → MINOR (`X.Y+1.0`).
   - Senão, algum `fix` ou `perf` → PATCH (`X.Y.Z+1`).
   - Nenhum `feat`, `fix`, `perf` nem quebra (só `docs`, `chore`, `ci`, `test`, `refactor`, `style` ou `build`) → não publique versão.

   Um módulo novo, sem tag e com um `feat`, sai como `0.1.0`, a versão inicial definida no README.

5. Compare com a seção mais recente do `CHANGELOG.md` do módulo, inclusive a data, que deve ser a do merge. Confira também se os exemplos do README do módulo usam essa versão:

   ```sh
   grep -n '?ref=<modulo>/' modules/<modulo>/README.md
   ```

   Esperado: todas as linhas com `?ref=<modulo>/vX.Y.Z`. Se algo não bater, pare: corrija o CHANGELOG, o índice do README da raiz ou os exemplos num PR `docs(<modulo>): ...` e só crie a tag depois do merge dele, no commit do PR original do módulo.

6. Anote o commit do PR do módulo, que é onde a tag vai ficar:

   ```sh
   git log --oneline -5 -- modules/<modulo>
   ```

   Esperado: na primeira linha, o commit `tipo(<modulo>): ... (#N)` do merge. O hash no início da linha é o `<commit>` da publicação.

## Publicação

1. Crie a tag anotada no commit do PR do módulo, anotado no passo 6 do diagnóstico:

   ```sh
   git tag -a <modulo>/vX.Y.Z <commit> -m "<modulo> vX.Y.Z"
   ```

2. Confira se a tag aponta para o commit do PR do módulo:

   ```sh
   git log -1 --format='%h %s' <modulo>/vX.Y.Z
   ```

   Esperado: o commit `tipo(<modulo>): ... (#N)` do merge. Confira também a assinatura:

   ```sh
   git cat-file tag <modulo>/vX.Y.Z
   ```

   Esperado: um bloco `-----BEGIN SSH SIGNATURE-----` no fim. Se a tag apontar para outro commit ou não estiver assinada, apague a tag local com `git tag -d <modulo>/vX.Y.Z` e refaça. Enquanto a tag não foi enviada, ela ainda não está publicada.

3. Envie a tag:

   ```sh
   git push origin <modulo>/vX.Y.Z
   ```

4. Copie a seção da versão no `CHANGELOG.md` do módulo para um arquivo temporário fora do repositório. A seção vai da linha seguinte ao título `## [X.Y.Z] - ...` até antes do título da versão anterior.

5. Crie a release no GitHub com essas notas:

   ```sh
   gh release create <modulo>/vX.Y.Z --title "<modulo> vX.Y.Z" --notes-file <arquivo> --verify-tag
   ```

   O `--verify-tag` faz o comando falhar se a tag não existir no `origin`. Assim a release não cria uma tag nova por engano.

## Verificação

1. A tag existe no `origin`:

   ```sh
   git ls-remote --tags origin '<modulo>/vX.Y.Z*'
   ```

   Esperado: duas linhas, a da tag e a do commit (`^{}`). O `*` no fim é
   necessário: com o nome exato, o Git mostra só a linha da tag.

2. A release existe e tem as notas certas:

   ```sh
   gh release view <modulo>/vX.Y.Z
   ```

3. No índice do README da raiz, a coluna "Versão atual" do módulo mostra a versão nova, com link para o `CHANGELOG.md` do módulo.

4. Os exemplos do README do módulo apontam para a tag publicada. Repita o `grep` do passo 5 do diagnóstico e compare com a tag do passo 1.

5. O workflow `portal` do merge terminou com sucesso, porque o índice do README mudou:

   ```sh
   gh run list --workflow portal --commit <commit-completo>
   ```

   O `--commit` pede o hash completo, que sai de `git rev-parse <commit>`. Esperado: uma linha com `completed success`. Se terminou em `failure`, rode de novo com `gh run rerun <id> --failed`, em que `<id>` é o número da coluna ID da mesma saída. A falha do portal não afeta a tag nem a release.

## Se não resolver

- **`gh release create` falhou depois do `git push` da tag:** a tag já está publicada e não pode ser recriada. Corrija a causa (autenticação, arquivo de notas) e rode o passo 5 de novo.
- **Tag errada já enviada ao `origin`** (commit errado ou número errado): a tag nunca é apagada nem movida.
  1. Publique a versão seguinte, já correta, repetindo este runbook desde o diagnóstico.
  2. Acrescente um aviso no início das notas da release errada, dizendo que ela não deve ser usada e qual versão a substitui. Salve as notas completas, já com o aviso, num arquivo temporário e rode:

     ```sh
     gh release edit <modulo>/vX.Y.Z --notes-file <arquivo>
     ```

- **Notas da release erradas:** corrija com o mesmo `gh release edit <modulo>/vX.Y.Z --notes-file <arquivo>`. Editar as notas não muda a tag.
- **Escalonamento:** não há outra pessoa para quem escalar. O responsável pelo repositório (@FWesleycosta) é quem executa este runbook.

## Pendências

- [A CONFIRMAR: se a diferença entre o `required_version >= 1.9` do módulo Proxmox e a versão mínima testada no CI (1.11) precisa ser resolvida antes de publicar a 0.1.0 dele. Detalhes em [Pendências da arquitetura](../arquitetura/monorepo-de-modulos.md#pendências).]
- Nota de manutenção: se um script que calcula a próxima versão for versionado no repositório, troque os passos 2 a 4 do diagnóstico pela chamada a ele e confira se segue a regra da série `0.x`.
