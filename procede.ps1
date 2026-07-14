#!/usr/bin/env pwsh
[CmdletBinding()]
param(
    [ValidateSet(
        'menu','sync','original','new','novo','feature',
        'validate','validade','validar',
        'remote','remoto','pr','conflicts','conflitos',
        'save','salvar','subir','commit',
        'doctor','diagnostico','diagnóstico','help','ajuda'
    )]
    [Alias('Action')]
    [string]$Command = 'menu',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Mantem acentos e simbolos consistentes no Windows PowerShell 5.1 e no pwsh 7+.
try {
    [Console]::InputEncoding = [System.Text.UTF8Encoding]::new($false)
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $OutputEncoding = [Console]::OutputEncoding
} catch { }

# ============ Configuração do "salvar" (opção 6 / procede salvar) ============
# Faz:  git add .  ->  git commit -m "<DDMMYYYY>-<NN>-<Nome>"  ->  git push origin HEAD:<branch>
#   • <NN> = seus commits (sem merges) feitos hoje + 1, com 2 dígitos (01, 02, ...)
#   • Exemplo de mensagem: 10072026-01-Kenzo
# Ajuste os dois valores abaixo conforme sua conta/branch:
$SaveBranch = 'branchKenzo'   # branch fixa de destino do push
$SaveName   = 'Kenzo'         # nome que vai no fim da mensagem

function Write-Info([string]$Text) { Write-Host "ℹ $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text) { Write-Host "✔ $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) { Write-Host "⚠ $Text" -ForegroundColor Yellow }
function Write-Fail([string]$Text) { Write-Host "✖ $Text" -ForegroundColor Red }
function Coalesce($Value, $Fallback) { if ($null -eq $Value -or "$Value" -eq '') { return $Fallback }; return $Value }
function Confirm-Action([string]$Question) {
    if ($DryRun) { Write-Warn "[simulação] $Question -> seguindo o fluxo sem executar nada."; return $true }
    (Read-Host "$Question [s/N]").Trim() -match '^(s|sim|y|yes)$'
}

function Invoke-Git {
    param([Parameter(Mandatory)][string[]]$Args, [switch]$AllowFailure)
    Write-Host "  git $($Args -join ' ')" -ForegroundColor DarkGray
    if ($DryRun) { return '' }
    # git escreve mensagens normais (fetch/merge/push) no stderr. Com 2>&1 e
    # ErrorActionPreference=Stop, o PowerShell 5.1 transforma isso em erro terminante
    # mesmo com git retornando 0. Tratamos localmente como fluxo comum e confiamos
    # no código de saída real do git.
    $ErrorActionPreference = 'Continue'
    $output = & git @Args 2>&1
    $code = $LASTEXITCODE
    if ($code -ne 0 -and -not $AllowFailure) { throw ($output -join [Environment]::NewLine) }
    if ($output) { $output | ForEach-Object { "$_" } }
}

function Test-GitRepository {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git não foi encontrado no PATH.' }
    $inside = & git rev-parse --is-inside-work-tree 2>$null
    if ($LASTEXITCODE -ne 0 -or $inside -ne 'true') { throw 'Este diretório não é um repositório Git.' }
}

# Leituras do git só querem o stdout. Rodam com EAP=Continue para que mensagens em
# stderr (ex.: o aviso de CRLF/LF do core.autocrlf) não virem erro terminante no
# PowerShell 5.1 — o que abortava o procede antes mesmo de mostrar o plano.
function Get-GitOutput {
    param([Parameter(Mandatory)][string[]]$Args)
    $ErrorActionPreference = 'Continue'
    & git @Args 2>$null
}
function Get-Branch { (& git branch --show-current).Trim() }
function Get-Conflicts { @(Get-GitOutput @('diff','--name-only','--diff-filter=U')) }
function Get-LocalChanges { @(Get-GitOutput @('status','--porcelain')) }
function Get-GitOperation {
    $gitDir = (& git rev-parse --git-dir).Trim()
    if (Test-Path (Join-Path $gitDir 'MERGE_HEAD')) { return 'merge' }
    if ((Test-Path (Join-Path $gitDir 'rebase-merge')) -or (Test-Path (Join-Path $gitDir 'rebase-apply'))) { return 'rebase' }
    if (Test-Path (Join-Path $gitDir 'CHERRY_PICK_HEAD')) { return 'cherry-pick' }
    return $null
}

function Assert-SafeState {
    Test-GitRepository
    $operation = Get-GitOperation
    $conflicts = Get-Conflicts
    if ($operation -or @($conflicts).Count) {
        Show-ConflictHelp
        throw "Há uma operação Git em andamento ($(Coalesce $operation 'conflito')). Resolva ou aborte antes de iniciar outro fluxo."
    }
}

function Get-DefaultBranch {
    $symbolic = & git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>$null
    if ($LASTEXITCODE -eq 0 -and $symbolic) { return ($symbolic -replace '^origin/', '') }
    foreach ($candidate in @('main','master','develop')) {
        & git show-ref --verify --quiet "refs/remotes/origin/$candidate"
        if ($LASTEXITCODE -eq 0) { return $candidate }
        & git show-ref --verify --quiet "refs/heads/$candidate"
        if ($LASTEXITCODE -eq 0) { return $candidate }
    }
    throw 'Não consegui descobrir a branch principal. Configure origin/HEAD ou crie main/master/develop.'
}

function Show-ConflictHelp {
    $files = Get-Conflicts
    Write-Fail 'Deu conflitin no Mergezin meu cria?'
    if (@($files).Count) { Write-Host 'Arquivos em conflito:'; $files | ForEach-Object { Write-Host "  - $_" } }
    $operation = Get-GitOperation
    Write-Host 'Resolva os marcadores, execute git add <arquivo> e depois continue a operação.'
    if ($operation) { Write-Host "Para desistir com segurança: git $operation --abort" }
    Write-Warn 'O procede nunca escolherá automaticamente “ours” ou “theirs”, pois o significado muda entre merge e rebase.'
}

function Invoke-Sync {
    Assert-SafeState
    $branch = Get-Branch
    if (-not $branch) { throw 'HEAD destacado: crie ou selecione uma branch antes de sincronizar.' }
    Write-Info 'Plano fixo: git status -> git add . -> git stash -u -> git fetch origin -> git merge origin/main -> git stash pop'
    if (-not (Confirm-Action 'Bora proceder?')) { Write-Warn 'Operação cancelada.'; return }
    try {
        # 1. Fotografa o estado atual do repositório.
        Invoke-Git -Args @('status') | Out-Host
        # 2. Prepara tudo (rastreados) e 3. guarda com untracked; só popa se algo foi guardado.
        Invoke-Git -Args @('add','.') | Out-Host
        $before = @(& git stash list).Count
        Invoke-Git -Args @('stash','-u') -AllowFailure | Out-Host
        $stashed = (@(& git stash list).Count) -gt $before
        # 4. Busca o remoto e 5. mescla origin/main na branch atual.
        Invoke-Git -Args @('fetch','origin') | Out-Host
        Invoke-Git -Args @('merge','origin/main') -AllowFailure | Out-Host
        if (@(Get-Conflicts).Count) {
            Show-ConflictHelp
            if ($stashed) { Write-Warn 'Suas mudanças continuam guardadas no stash (git stash list). Resolva o merge e rode git stash pop.' }
            return
        }
        if ($LASTEXITCODE -ne 0) { throw 'O merge falhou sem produzir conflitos. Consulte a saída acima.' }
        # 6. Devolve as mudanças guardadas.
        if ($stashed) {
            Invoke-Git -Args @('stash','pop') -AllowFailure | Out-Host
            if (@(Get-Conflicts).Count) { Show-ConflictHelp; return }
        }
        Write-Ok 'Procedimento finalizado com sucesso.'
    } catch {
        Write-Fail $_.Exception.Message
        Write-Warn 'Se você tinha mudanças, confira "git stash list" — nada foi descartado.'
    }
}

function Get-ValidationPlan {
    $plan = [System.Collections.Generic.List[object]]::new()
    if (Test-Path package.json) {
        $pkg = Get-Content package.json -Raw | ConvertFrom-Json
        $runner = if (Test-Path pnpm-lock.yaml) {'pnpm'} elseif (Test-Path yarn.lock) {'yarn'} elseif (Test-Path bun.lockb) {'bun'} elseif (Test-Path bun.lock) {'bun'} else {'npm'}
        foreach ($script in @('lint','test','build','typecheck')) {
            if ($pkg.scripts.PSObject.Properties.Name -contains $script) {
                $args = if ($runner -eq 'npm') {@('run',$script)} else {@($script)}
                $plan.Add([pscustomobject]@{ Ecosystem='Node.js'; Tool=$runner; Args=$args })
            }
        }
    }
    if (Test-Path pyproject.toml) {
        if (Select-String pyproject.toml -Pattern '(pytest|tool\.pytest)' -Quiet) { $plan.Add([pscustomobject]@{Ecosystem='Python';Tool='python';Args=@('-m','pytest')}) }
        if (Select-String pyproject.toml -Pattern '(ruff|tool\.ruff)' -Quiet) { $plan.Add([pscustomobject]@{Ecosystem='Python';Tool='python';Args=@('-m','ruff','check','.')}) }
    } elseif ((Test-Path requirements.txt) -and (Test-Path tests)) { $plan.Add([pscustomobject]@{Ecosystem='Python';Tool='python';Args=@('-m','pytest')}) }
    if (Test-Path go.mod) { $plan.Add([pscustomobject]@{Ecosystem='Go';Tool='go';Args=@('test','./...')}) }
    if (Test-Path Cargo.toml) { $plan.Add([pscustomobject]@{Ecosystem='Rust';Tool='cargo';Args=@('test','--all')}) }
    if (Test-Path pom.xml) { $plan.Add([pscustomobject]@{Ecosystem='Java/Maven';Tool=(if (Test-Path mvnw){'./mvnw'}else{'mvn'});Args=@('test')}) }
    if (Test-Path build.gradle) { $plan.Add([pscustomobject]@{Ecosystem='Java/Gradle';Tool=(if (Test-Path gradlew){'./gradlew'}else{'gradle'});Args=@('test')}) }
    if (Get-ChildItem -Filter *.sln -ErrorAction SilentlyContinue) { $plan.Add([pscustomobject]@{Ecosystem='.NET';Tool='dotnet';Args=@('test')}) }
    return @($plan)
}

function Invoke-Validation {
    $plan = @(Get-ValidationPlan)
    if (-not $plan.Count) { Write-Warn 'Nenhum validador confiável foi detectado; não vou adivinhar comandos.'; return $false }
    Write-Info 'Validações detectadas pelos arquivos do projeto:'
    $plan | ForEach-Object { Write-Host "  [$($_.Ecosystem)] $($_.Tool) $($_.Args -join ' ')" }
    if (-not (Confirm-Action 'Executar esse plano?')) { return $false }
    foreach ($step in $plan) {
        if (-not (Get-Command $step.Tool -ErrorAction SilentlyContinue)) { Write-Warn "$($step.Tool) não está no PATH; etapa ignorada."; continue }
        if (-not $DryRun) { & $step.Tool @($step.Args); if ($LASTEXITCODE -ne 0) { throw "Validação falhou: $($step.Tool) $($step.Args -join ' ')" } }
    }
    Write-Ok 'Validações concluídas.'; return $true
}

function Show-Doctor {
    Test-GitRepository
    $branch = Get-Branch; $operation = Get-GitOperation; $changes = @(Get-LocalChanges); $conflicts = @(Get-Conflicts)
    Write-Host "Branch: $(Coalesce $branch '(HEAD destacado)')"
    Write-Host "Operação em andamento: $(Coalesce $operation 'nenhuma')"
    Write-Host "Alterações locais: $($changes.Count)"
    Write-Host "Conflitos: $($conflicts.Count)"
    Write-Host "Stashes: $(@(& git stash list).Count)"
    Write-Host "Remotos:"; & git remote -v
    Write-Host "Último commit:"; & git log -1 --oneline
    $plan = @(Get-ValidationPlan)
    Write-Host "Ecossistemas detectados: $(($plan.Ecosystem | Select-Object -Unique) -join ', ')"
}

function New-Feature {
    Assert-SafeState
    if (@(Get-LocalChanges).Count) { throw 'O repositório precisa estar limpo para criar uma feature.' }
    $base = Get-DefaultBranch
    Write-Info "Vou atualizar $base por fast-forward e criar a nova branch a partir dela."
    $name = (Read-Host 'Nome (ex.: feature/minha-feature)').Trim()
    if ($name -notmatch '^(feature|fix|chore|docs|refactor|test)/[a-z0-9][a-z0-9._-]*$') { throw 'Nome inválido. Use tipo/nome-em-minusculas.' }
    & git show-ref --verify --quiet "refs/heads/$name"; if ($LASTEXITCODE -eq 0) { throw 'Essa branch já existe localmente.' }
    Invoke-Git -Args @('fetch','origin','--prune') | Out-Host
    & git ls-remote --exit-code --heads origin $name *> $null; if ($LASTEXITCODE -eq 0) { throw 'Essa branch já existe no origin.' }
    Invoke-Git -Args @('switch',$base) | Out-Host
    Invoke-Git -Args @('merge','--ff-only',"origin/$base") | Out-Host
    Invoke-Git -Args @('switch','-c',$name) | Out-Host
    Write-Ok "Branch $name criada."
}

function Save-Work {
    Assert-SafeState
    $branch = Get-Branch
    if (-not $branch) { throw 'HEAD destacado: entre em uma branch antes de salvar.' }

    # Identidade para contar "meus commits": prioriza o e-mail configurado no git.
    $me = "$(@(Get-GitOutput @('config','user.email')) | Select-Object -First 1)".Trim()
    if (-not $me) { $me = "$(@(Get-GitOutput @('config','user.name')) | Select-Object -First 1)".Trim() }
    if (-not $me) { throw 'Configure git config user.email (ou user.name) antes de salvar.' }

    # <NN>: meus commits (não-merge) feitos hoje + 1, sempre com 2 dígitos.
    $desde = (Get-Date).Date.ToString('yyyy-MM-dd 00:00:00')
    $meus = @(Get-GitOutput @('log','--author',$me,'--since',$desde,'--no-merges','--pretty=format:%H') | Where-Object { "$_".Trim() })
    $seq = '{0:D2}' -f ($meus.Count + 1)
    $msg = "$((Get-Date).ToString('ddMMyyyy'))-$seq-$SaveName"

    Write-Info "Plano: git add . -> git commit -m `"$msg`" -> git push origin HEAD:$SaveBranch"
    if ($branch -ne $SaveBranch) { Write-Warn "Você está na branch '$branch', mas o push vai para '$SaveBranch'. Confira se é isso mesmo." }
    if (-not (Confirm-Action "Bora salvar como '$msg'?")) { Write-Warn 'Operação cancelada.'; return }

    try {
        Invoke-Git -Args @('add','.') | Out-Host
        # Não cria commit vazio: se nada foi preparado, para por aqui.
        if (-not $DryRun) {
            $staged = @(Get-GitOutput @('diff','--cached','--name-only') | Where-Object { "$_".Trim() })
            if (-not $staged.Count) { Write-Warn 'Nada para commitar — nada foi enviado.'; return }
        }
        Invoke-Git -Args @('commit','-m',$msg) | Out-Host
        Invoke-Git -Args @('push','origin',"HEAD:$SaveBranch") | Out-Host
        Write-Ok "Salvo e enviado: $msg -> origin/$SaveBranch"
    } catch {
        Write-Fail $_.Exception.Message
        Write-Warn 'Seu commit local pode já existir mesmo que o push tenha falhado — confira com "git log -1" e "git status".'
    }
}

function Write-ProcedeBanner {
    # Losango do Git ao fundo, Octocat na frente com cigarro de palha e fumaça.
    # Cada versão sai em um bloco único: -NoNewline desalinha entre terminais.
    $vt = $false
    try { $vt = [bool]$Host.UI.SupportsVirtualTerminal } catch { }
    if (-not $vt -and $env:WT_SESSION) { $vt = $true }
    if ($vt) {
        $e = [char]27
        $G = "$e[38;5;202m"   # laranja Git
        $W = "$e[38;5;255m"   # branco Octocat
        $S = "$e[38;5;245m"   # fumaça
        $C = "$e[38;5;179m"   # palha do cigarro
        $B = "$e[1;38;5;196m" # brasa acesa
        $P = "$e[1;38;5;46m"  # carimbo PROCEDE
        $D = "$e[2;37m"       # legenda
        $R = "$e[0m"
        Write-Host @"
                                                 ${S}~${R}
                                               ${S}( ~${R}
                                                ${S}) )${R}
                  ${G}◆${R}                            ${S}( (${R}
                 ${G}╱ ╲${R}                            ${S}) )${R}
                ${G}╱ ● ╲${R}                           ${S}( (${R}
               ${G}╱  │  ╲${R}  ${W}/\______________/\${R}       ${S}) )${R}
              ${G}╱   │   ╲${W}|                  |${R}     ${S}(~${R}
             ${G}╱    ●──●${R} ${W}|  ( O )    ( - )  |${R}    ${S}~)${R}
            ${G}◆     │    ${W}|        ._.       |${R}   ${S})${R}
             ${G}╲    ●    ${W}|        .___,${C}══════≡▒${B}*${R}
              ${G}╲   │   ╱${R} ${W}\________________/${R}
               ${G}╲  │  ╱${R}    ${W}_/  |     |  \_${R}
                ${G}╲   ╱${R}       ${W}(_|     |_)${R}
                 ${G}╲ ╱${R}
                  ${G}◆${R}

              ${D}[ git blame? aqui ninguém dedura ]${R}

                 ${P}▓▒░  P R O C E D E  ░▒▓${R}
"@
    } else {
        Write-Host @'
                                                 ~
                                               ( ~
                                                ) )
                  ◆                            ( (
                 ╱ ╲                            ) )
                ╱ ● ╲                           ( (
               ╱  │  ╲  /\______________/\       ) )
              ╱   │   ╲|                  |     (~
             ╱    ●──● |  ( O )    ( - )  |    ~)
            ◆     │    |        ._.       |   )
             ╲    ●    |        .___,══════≡▒*
              ╲   │   ╱ \________________/
               ╲  │  ╱    _/  |     |  \_
                ╲   ╱       (_|     |_)
                 ╲ ╱
                  ◆

              [ git blame? aqui ninguém dedura ]

                 ▓▒░  P R O C E D E  ░▒▓
'@ -ForegroundColor DarkYellow
    }
}

function Show-Menu {
    Write-ProcedeBanner
    Write-Host 'Bora proceder?'
    Write-Host '1. Atualizar branch atual com a principal'
    Write-Host '2. Começar nova feature'
    Write-Host '3. Preparar/rodar validações do projeto'
    Write-Host '4. Resolver/inspecionar conflitos'
    Write-Host '5. Diagnóstico do repositório'
    Write-Host '6. Salvar tudo e enviar (add + commit datado + push)'
    Write-Host '0. Sair'
    switch ((Read-Host 'Escolha').Trim()) {
        '1' { Invoke-Sync }; '2' { New-Feature }; '3' { Invoke-Validation | Out-Null }
        '4' { Test-GitRepository; Show-ConflictHelp }; '5' { Show-Doctor }; '6' { Save-Work }; '0' { return }
        default { Write-Warn 'Opção inválida.' }
    }
}

function Show-Help {
    Write-Host @'
Uso: procede [comando] [-DryRun]

  procede                    Abre o menu interativo original
  procede sync               Sincroniza a branch com a principal
  procede new                Começa uma feature em uma branch nova
  procede validate           Detecta a stack e executa lint/test/build disponíveis
  procede remote             Atualiza e mostra a relação com o remoto
  procede pr                 Sincroniza e valida a branch para um Pull Request
  procede salvar             add . + commit "DDMMYYYY-NN-Nome" + push na branch fixa
  procede conflicts          Mostra conflitos e instruções seguras
  procede doctor             Exibe o diagnóstico completo do repositório
  procede help               Mostra esta ajuda

Aliases em português: novo, validade, validar, remoto, salvar, subir,
conflitos, diagnostico, diagnóstico e ajuda.
'@
}

try {
    switch ($Command) {
        'menu' { Show-Menu; break }
        { $_ -in @('sync','original') } { Invoke-Sync; break }
        { $_ -in @('new','novo','feature') } { New-Feature; break }
        'pr' { Assert-SafeState; Invoke-Sync; if (-not @(Get-Conflicts).Count) { Invoke-Validation | Out-Null } }
        { $_ -in @('conflicts','conflitos') } { Test-GitRepository; Show-ConflictHelp; break }
        { $_ -in @('doctor','diagnostico','diagnóstico') } { Show-Doctor; break }
        { $_ -in @('validate','validade','validar') } { Invoke-Validation | Out-Null; break }
        { $_ -in @('save','salvar','subir','commit') } { Save-Work; break }
        { $_ -in @('remote','remoto') } { Assert-SafeState; Invoke-Git -Args @('fetch','origin','--prune') | Out-Host; Invoke-Git -Args @('status','-sb') | Out-Host; break }
        { $_ -in @('help','ajuda') } { Show-Help; break }
    }
} catch { Write-Fail $_.Exception.Message; exit 1 }
