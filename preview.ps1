$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$python = Join-Path $repo '.venv\Scripts\python.exe'
$cli = Join-Path $repo '.venv\Scripts\drivemesh.exe'
$data = Join-Path $repo 'data'
$keyFile = Join-Path $data 'preview.key'

Push-Location $repo
try {
    if (-not (Test-Path $python)) {
        python -m venv .venv
    }
    if (-not (Test-Path $cli)) {
        & $python -m pip install -e .
        if ($LASTEXITCODE -ne 0) { throw 'Could not install DriveMesh.' }
    }

    New-Item -ItemType Directory -Path $data -Force | Out-Null
    if (-not (Test-Path $keyFile)) {
        $key = & $cli gen-key
        if ($LASTEXITCODE -ne 0) { throw 'Could not generate a preview key.' }
        Set-Content -LiteralPath $keyFile -Value $key -Encoding ascii -NoNewline
    }

    $env:DRIVEMESH_MASTER_KEYS = (Get-Content -LiteralPath $keyFile -Raw).Trim()
    $env:DRIVEMESH_DATABASE_URL = 'sqlite:///./data/preview.db'
    $env:DRIVEMESH_WORKERS_ENABLED = 'false'
    Write-Host 'Local preview: http://localhost:8000/'
    & $cli serve --host 127.0.0.1 --port 8000
} finally {
    Pop-Location
}
