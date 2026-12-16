# Fluxo-Dev - verifica e instala as skills de que o fluxo depende.
# Uso:
#   dependencias.ps1                 lista o que esta instalado e o que falta
#   dependencias.ps1 -Instalar       instala so as que faltam
#   dependencias.ps1 -Atualizar      reinstala todas na versao mais recente
#   dependencias.ps1 -ComNavegador   tambem instala o programa agent-browser + Chrome (~200 MB)
#   dependencias.ps1 -Destino <dir>  pasta de skills (padrao: ~\.claude\skills)
param(
    [switch]$Instalar,
    [switch]$Atualizar,
    [switch]$ComNavegador,
    [string]$Destino = (Join-Path $env:USERPROFILE '.claude\skills')
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# nome da skill -> repositorio GitHub de origem
$deps = [ordered]@{
    'grilling'                      = 'mattpocock/skills'
    'grill-me'                      = 'mattpocock/skills'
    'domain-modeling'               = 'mattpocock/skills'
    'codebase-design'               = 'mattpocock/skills'
    'tdd'                           = 'mattpocock/skills'
    'improve-codebase-architecture' = 'mattpocock/skills'
    'captain-software'              = 'danilloadao-hash/fluxo-dev'
    'impeccable'                    = 'pbakaus/impeccable'
    'design-everyday-things'        = 'wondelai/skills'
    'apple-design'                  = 'emilkowalski/skills'
    'frontend-design'               = 'anthropics/skills'
    'agent-browser'                 = 'vercel-labs/agent-browser'
}
# ja vem com o Claude Code: simplify, code-review, security-review, init

function Test-Skill($nome) { Test-Path (Join-Path $Destino "$nome\SKILL.md") }

$faltando = @($deps.Keys | Where-Object { -not (Test-Skill $_) })

Write-Host "Pasta de skills: $Destino"
foreach ($n in $deps.Keys) {
    $s = if (Test-Skill $n) { 'OK      ' } else { 'FALTANDO' }
    Write-Host ("  [{0}] {1,-30} ({2})" -f $s, $n, $deps[$n])
}
Write-Host ("Instaladas: {0} de {1}" -f ($deps.Count - $faltando.Count), $deps.Count)

if (-not ($Instalar -or $Atualizar)) { exit 0 }

$alvo = if ($Atualizar) { @($deps.Keys) } else { $faltando }
if ($alvo.Count -eq 0 -and -not $ComNavegador) { Write-Host 'Nada a instalar.'; exit 0 }

New-Item -ItemType Directory -Force $Destino | Out-Null
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("fluxo-dev-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $tmp | Out-Null
$cache = @{}
$erros = @()

function Get-Repo($repo) {
    if ($cache.ContainsKey($repo)) { return $cache[$repo] }
    $dir = Join-Path $tmp ($repo -replace '/', '_')
    New-Item -ItemType Directory $dir | Out-Null
    $zip = Join-Path $dir 'repo.zip'
    Invoke-WebRequest "https://github.com/$repo/archive/HEAD.zip" -OutFile $zip -UseBasicParsing
    Expand-Archive $zip (Join-Path $dir 'x')
    $cache[$repo] = Join-Path $dir 'x'
    return $cache[$repo]
}

function Find-SkillDir($raiz, $nome) {
    $c = @(Get-ChildItem $raiz -Recurse -Directory -Filter $nome |
        Where-Object { (Test-Path (Join-Path $_.FullName 'SKILL.md')) -and ($_.FullName -notmatch '[\\/]tests?[\\/]') })
    if ($c.Count -eq 0) { return $null }
    # repositorios com copias por ferramenta: preferir a do Claude Code
    $claude = @($c | Where-Object { $_.FullName -match '[\\/]\.claude[\\/]skills[\\/]' })
    if ($claude.Count -gt 0) { return $claude[0].FullName }
    return ($c | Sort-Object { $_.FullName.Length } | Select-Object -First 1).FullName
}

try {
    foreach ($n in $alvo) {
        try {
            Write-Host "Instalando $n ..."
            $src = Find-SkillDir (Get-Repo $deps[$n]) $n
            if (-not $src) { throw "skill '$n' nao encontrada em $($deps[$n])" }
            $dst = Join-Path $Destino $n
            if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
            Copy-Item $src $dst -Recurse -Force
        } catch { $erros += "${n}: $($_.Exception.Message)" }
    }
    if ($ComNavegador) {
        try {
            Write-Host 'Instalando programa agent-browser + Chrome de automacao ...'
            npm i -g agent-browser
            agent-browser install
        } catch { $erros += "agent-browser (programa): $($_.Exception.Message)" }
    }
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

if ($erros.Count) {
    Write-Host 'ERROS:'
    $erros | ForEach-Object { Write-Host "  $_" }
    exit 1
}
Write-Host 'Concluido. Abra uma nova sessao do Claude Code para carregar as skills.'
