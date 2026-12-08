param(
    [ValidatePattern('^[A-Za-z0-9.-]+$')][string]$HostName = 'localhost',
    [ValidateRange(1, 65535)][int]$Port = 8000,
    [switch]$ValidateOnly
)

$ErrorActionPreference = 'Stop'
$deployment = $PSScriptRoot
$envFile = Join-Path $deployment '.env'
$composeFile = Join-Path $deployment 'docker-compose.yml'
$dashboardFile = Join-Path $deployment 'dashboard.blade.php'

if (-not (Test-Path -LiteralPath $composeFile)) { throw 'docker-compose.yml is missing.' }
if (-not (Test-Path -LiteralPath $dashboardFile)) { throw 'dashboard.blade.php is missing.' }
if (-not $ValidateOnly -and (Test-Path -LiteralPath $envFile)) { throw '.env already exists. It was not overwritten.' }

# Use the official configuration template for the exact application version.
$templateUrl = 'https://raw.githubusercontent.com/grokability/snipe-it/v8.8.6/.env.docker'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$content = (Invoke-WebRequest -Uri $templateUrl -UseBasicParsing -TimeoutSec 45).Content
if ([string]::IsNullOrWhiteSpace($content)) { throw 'Could not download the official environment template.' }

function New-RandomBytes([int]$length) {
    $bytes = New-Object byte[] $length
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return ,$bytes
}

function Set-EnvValue([string]$name, [string]$value) {
    $pattern = '(?m)^' + [regex]::Escape($name) + '=.*$'
    if (-not [regex]::IsMatch($script:content, $pattern)) { throw "Missing expected setting: $name" }
    $script:content = [regex]::Replace($script:content, $pattern, ($name + '=' + $value))
}

$appKey = 'base64:' + [Convert]::ToBase64String((New-RandomBytes 32))
$dbPassword = [BitConverter]::ToString((New-RandomBytes 24)).Replace('-', '').ToLowerInvariant()
$rootPassword = [BitConverter]::ToString((New-RandomBytes 24)).Replace('-', '').ToLowerInvariant()

Set-EnvValue 'APP_VERSION' 'v8.8.6'
Set-EnvValue 'APP_PORT' ([string]$Port)
Set-EnvValue 'APP_KEY' $appKey
Set-EnvValue 'APP_URL' "http://${HostName}:$Port"
Set-EnvValue 'APP_TIMEZONE' "'Asia/Shanghai'"
Set-EnvValue 'APP_LOCALE' 'zh-CN'
Set-EnvValue 'DB_PASSWORD' $dbPassword
Set-EnvValue 'MYSQL_ROOT_PASSWORD' $rootPassword
Set-EnvValue 'MAIL_MAILER' 'log'
Set-EnvValue 'MAIL_FROM_ADDR' 'assets@example.invalid'
Set-EnvValue 'MAIL_REPLYTO_ADDR' 'assets@example.invalid'

if ($ValidateOnly) {
    Write-Host 'Official template and generated settings validated. No files were written.'
    exit 0
}

[IO.File]::WriteAllText($envFile, $content, [Text.UTF8Encoding]::new($false))
New-Item -ItemType Directory -Path (Join-Path $deployment 'storage') -Force | Out-Null
Write-Host "Configuration created in $deployment"
Write-Host "Open http://${HostName}:$Port after running: docker compose up -d"
Write-Host 'Keep .env private. Do not upload it to GitHub.'
