[CmdletBinding()]
param([string]$InstallDir = (Join-Path $HOME '.procede'))
$ErrorActionPreference = 'Stop'

# 1. Copia o script para um diretório estável do usuário.
New-Item -ItemType Directory -Force $InstallDir | Out-Null
$target = Join-Path $InstallDir 'procede.ps1'
Copy-Item (Join-Path $PSScriptRoot 'procede.ps1') $target -Force

# 2. Descobre os perfis "AllHosts" das duas edições (5.1 e 7+) para o alias valer em qualquer terminal.
#    Trocar só o nome da pasta folha mantém o caminho correto mesmo com Documentos no OneDrive.
$current = $PROFILE.CurrentUserAllHosts
$parent = Split-Path $current
$leaf = Split-Path $parent -Leaf
$root = Split-Path $parent
$sibling = if ($leaf -eq 'PowerShell') { 'WindowsPowerShell' } elseif ($leaf -eq 'WindowsPowerShell') { 'PowerShell' } else { $null }
$profiles = @($current)
if ($sibling) { $profiles += (Join-Path (Join-Path $root $sibling) (Split-Path $current -Leaf)) }

# 3. Registra a função global:procede em cada perfil (idempotente).
$line = "function global:procede { & '$($target.Replace("'","''"))' @args }"
foreach ($p in ($profiles | Select-Object -Unique)) {
    New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
    if (-not (Test-Path $p)) { New-Item -ItemType File $p | Out-Null }
    if (Select-String -Path $p -SimpleMatch 'function global:procede' -Quiet) {
        # Já existe: reescreve a linha para apontar sempre para o script recém-instalado.
        $content = (Get-Content $p) -replace '^function global:procede \{.*\}$', $line
        Set-Content -Path $p -Value $content -Encoding UTF8
    } else {
        Add-Content -Path $p -Value "`n# procede CLI`n$line" -Encoding UTF8
    }
    Write-Host "Alias registrado em: $p" -ForegroundColor DarkGray
}

# 4. Deixa disponível já nesta sessão, sem precisar reabrir o terminal.
Set-Item -Path Function:global:procede -Value ([ScriptBlock]::Create("& '$($target.Replace("'","''"))' @args"))

Write-Host 'Instalado. Já pode usar "procede" nesta sessão e em qualquer projeto.' -ForegroundColor Green
