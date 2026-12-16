# Fluxo-Dev - instalacao completa no Windows (fluxo-dev + captain-software + dependencias).
# Uso (PowerShell):
#   irm https://raw.githubusercontent.com/danilloadao-hash/fluxo-dev/main/install.ps1 | iex
# Para incluir o agent-browser (programa + Chrome, ~200 MB), defina antes:
#   $env:FLUXO_DEV_NAVEGADOR = '1'

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$destino = Join-Path $env:USERPROFILE '.claude\skills'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("fluxo-dev-inst-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $tmp | Out-Null
try {
    Write-Host 'Baixando fluxo-dev ...'
    Invoke-WebRequest 'https://github.com/danilloadao-hash/fluxo-dev/archive/HEAD.zip' -OutFile "$tmp\repo.zip" -UseBasicParsing
    Expand-Archive "$tmp\repo.zip" "$tmp\x"
    $skills = Get-ChildItem "$tmp\x" -Directory | ForEach-Object { Join-Path $_.FullName 'skills' } | Select-Object -First 1
    New-Item -ItemType Directory -Force $destino | Out-Null
    foreach ($n in 'fluxo-dev', 'captain-software') {
        $dst = Join-Path $destino $n
        if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
        Copy-Item (Join-Path $skills $n) $dst -Recurse -Force
        Write-Host "  $n instalada"
    }
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

$script = Join-Path $destino 'fluxo-dev\scripts\dependencias.ps1'
$args2 = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $script, '-Instalar')
if ($env:FLUXO_DEV_NAVEGADOR -eq '1') { $args2 += '-ComNavegador' }
& powershell @args2
