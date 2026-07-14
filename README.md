# procede

CLI Git seguro e interativo, escrito em PowerShell 7+. Ele sincroniza branches, protege alterações locais com stash identificado, orienta conflitos e detecta sozinho quais validações fazem sentido para cada projeto.

## Uso

```powershell
procede                    # abre o menu interativo original
procede sync               # sincroniza com a branch principal
procede new                # começa uma feature
procede validate           # detecta e executa validações do projeto
procede remote             # busca e compara com o remoto
procede pr                 # prepara a branch para Pull Request
procede conflicts          # orienta a resolução de conflitos
procede doctor             # diagnóstico do repositório
procede help               # lista todos os comandos e aliases
procede sync -DryRun       # simula a sincronização sem fazer alterações
```

Também são aceitos os aliases `novo`, `validade`, `validar`, `remoto`,
`conflitos`, `diagnostico`, `diagnóstico` e `ajuda`.

Para disponibilizar o comando `procede` no perfil do usuário:

```powershell
pwsh -File ./install.ps1
```

## Configuração (edite antes de usar)

O comando `salvar` (opção 6 / `procede salvar`) tem dois valores fixos que **você precisa ajustar para a sua conta**. Eles ficam no topo do [`procede.ps1`](procede.ps1), logo após o bloco de comentários, por volta das **linhas 30 e 31**:

```powershell
$SaveBranch = 'branchKenzo'   # branch fixa de destino do push
$SaveName   = 'Kenzo'         # nome que vai no fim da mensagem
```

- `$SaveBranch`: a branch para onde o `salvar` faz o push (ex.: `HEAD:branchKenzo`). Troque para a sua branch de trabalho.
- `$SaveName`: o texto que aparece no fim da mensagem de commit datada, no formato `DDMMYYYY-NN-Nome` (ex.: `10072026-01-Kenzo`). Troque para o seu nome/identificador.

Se você não editar, seus commits vão para a branch e com o nome do autor original. Edite o arquivo, salve e reinstale (`pwsh -File ./install.ps1`) para atualizar a cópia usada pelo alias.

## Detecção inteligente

O comando `validate` inspeciona evidências concretas, sem assumir Node.js:

| Evidência | Ferramenta/ação |
|---|---|
| `package.json` + lockfile | npm, pnpm, Yarn ou Bun; apenas scripts existentes |
| `pyproject.toml` | pytest e/ou Ruff somente quando declarados |
| `go.mod` | `go test ./...` |
| `Cargo.toml` | `cargo test --all` |
| `pom.xml` / `build.gradle` | Maven / Gradle, preferindo wrapper |
| `*.sln` | `dotnet test` |

Projetos híbridos podem gerar várias etapas. Se não houver evidência suficiente, o CLI não inventa um comando: informa a dúvida e encerra sem alterar nada.

## Fluxo do `sync`

O `sync` executa sempre, na ordem, o mesmo padrão:

```
git status
git add .
git stash -u
git fetch origin
git merge origin/main
git stash pop
```

O `git stash pop` só roda se o `git stash -u` realmente tiver guardado algo. Se o `merge` gerar conflito, o fluxo para antes do `pop` e suas mudanças continuam no stash (`git stash list`).

## Segurança

- Nunca executa `reset --hard`, exclusão de branch ou force push.
- Bloqueia novos fluxos se houver merge, rebase, cherry-pick ou conflito em andamento.
- No `sync`, nunca descarta o stash às cegas: se houver conflito no merge ou no pop, para e avisa onde está seu backup.
- `procede new` descobre a branch principal via `origin/HEAD` (fallback `main`, `master`, `develop`) e usa `--ff-only` para não criar merge acidental nela.
- Explica planos relevantes e pede confirmação; `-DryRun` mostra o fluxo sem mutações.

## Arquitetura e evolução

A versão inicial é deliberadamente um script único para instalação simples e auditoria fácil. Na evolução para equipe, separe `Git.psm1`, `Detection.psm1`, `Flows.psm1` e `UI.psm1`; adicione Pester com repositórios temporários; empacote no PowerShell Gallery; e permita configuração por `.procede.json` para branch principal, remoto, idioma e validadores personalizados.
