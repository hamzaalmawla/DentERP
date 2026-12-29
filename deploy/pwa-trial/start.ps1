# Starts the iPhone trial (docs/pwa-trial.md). Demo data only. -Local: without the public address, to test this script.
param([switch]$Local)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
Set-Location $root
$envFile = "$root\deploy\.env"
$files = @('-f', 'deploy/docker-compose.yml', '-f', 'deploy/pwa-trial/docker-compose.yml', '-f', 'deploy/pwa-trial/tunnel.yml')

function Invoke-Compose {
    & docker compose @files @args
    if ($LASTEXITCODE -ne 0) { throw "docker compose $($args -join ' ') failed." }
}
function New-Secret([int]$bytes) {
    $b = New-Object byte[] $bytes
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($b); $rng.Dispose()
    -join ($b | ForEach-Object { $_.ToString('x2') })
}
function Write-EnvFile([hashtable]$values) {
    $lines = Get-Content "$root\deploy\.env.example" -Encoding UTF8 | ForEach-Object {
        if ($_ -match '^([A-Z0-9_]+)=' -and $values.ContainsKey($Matches[1])) {
            $k = $Matches[1]; "$k=$($values[$k])"; $values.Remove($k)
        } else { $_ }
    }
    $lines += $values.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }
    [IO.File]::WriteAllText($envFile, ($lines -join "`n") + "`n")
}

$dockerOk = $false
try { $null = & docker info --format '{{.ServerVersion}}'; $dockerOk = ($LASTEXITCODE -eq 0) } catch { }
if (-not $dockerOk) { throw 'Docker is not running. Open Docker Desktop, wait until it says it is running, then try again.' }
if (& docker ps -q --filter 'label=com.docker.compose.project=spu-pwa-trial') {
    throw 'The trial is already running, and a new start would change its address. Run stop.ps1 first if you want a new one.'
}
if (-not (Test-Path "$root\mobile\build\web\main.dart.js")) {
    throw 'The app is not built. Build it first: docs/pwa-trial.md, section 2.'
}

$password = 'Spu-' + (New-Secret 4)
$values = @{
    COMPOSE_PROJECT_NAME = 'spu-pwa-trial'
    WEB_PORT = '8023'; DB_PORT = '5452'; STORAGE_PORT = '3922'; PWA_PORT = '8022'
    DJANGO_SETTINGS_MODULE = 'config.settings.staging'
    DJANGO_SECRET_KEY = New-Secret 32
    JWT_SIGNING_KEY = New-Secret 32
    POSTGRES_PASSWORD = New-Secret 16
    S3_ACCESS_KEY_ID = 'GK' + (New-Secret 12)
    S3_SECRET_ACCESS_KEY = New-Secret 32
    GARAGE_RPC_SECRET = New-Secret 32
    GARAGE_ADMIN_TOKEN = New-Secret 16
}
Write-EnvFile $values.Clone()
# What an unfinished start left behind has other passwords. This project holds demo data only.
Invoke-Compose down -v --remove-orphans

if ($Local) {
    $address = 'https://localhost'
} else {
    Write-Host 'Asking Cloudflare for an address...'
    Invoke-Compose up -d --no-deps tunnel
    $address = $null
    for ($i = 0; $i -lt 45 -and -not $address; $i++) {
        Start-Sleep -Seconds 2
        $log = (& docker compose @files logs --no-log-prefix tunnel) -join "`n"
        if ($log -match 'https://(?!api\.)[a-z0-9-]+\.trycloudflare\.com') { $address = $Matches[0] }
    }
    if (-not $address) { throw 'Cloudflare gave no address. Check the internet connection, run stop.ps1, then try again.' }
}
$hostName = $address -replace '^https://', ''
$values.DJANGO_ALLOWED_HOSTS = "$hostName,web,localhost"
$values.DJANGO_CSRF_TRUSTED_ORIGINS = $address
$values.S3_PUBLIC_ENDPOINT_URL = $address
Write-EnvFile $values.Clone()

Write-Host 'Starting the server (some minutes the first time)...'
Invoke-Compose build web
Invoke-Compose up -d --wait web worker pwa
Write-Host 'Loading the demo data...'
Invoke-Compose exec -T web python manage.py seed_demo --password $password | Select-Object -Last 1

Write-Host ''
Write-Host '=== The trial is ready ===' -ForegroundColor Green
Write-Host "Address:   $address/app/"
Write-Host 'User:      demo_supervisor'
Write-Host "Password:  $password"
Write-Host 'Keep this computer on and awake. When you finish: deploy\pwa-trial\stop.ps1'
