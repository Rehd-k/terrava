# Builds a signed Android App Bundle for Google Play.
# Run from the project root:  powershell -ExecutionPolicy Bypass -File tool/build_play_release.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$problems = @()

if (-not (Test-Path 'android/key.properties')) {
    $problems += 'android/key.properties is missing. Create the upload key first (see store/PLAY_STORE_GUIDE.md, step 1).'
}

$envValues = @{}
if (Test-Path '.env') {
    foreach ($line in Get-Content '.env') {
        if ($line -match '^\s*([A-Z0-9_]+)\s*=\s*(.*)$') {
            $envValues[$Matches[1]] = $Matches[2].Trim()
        }
    }
} else {
    $problems += '.env is missing. Copy .env.example to .env and fill it in.'
}

function Get-EnvValue($key) {
    if ($envValues.ContainsKey($key)) { return $envValues[$key] }
    return ''
}

$apiBase = Get-EnvValue 'API_BASE_URL'
if ($apiBase -ne '' -and -not $apiBase.StartsWith('https://')) {
    $problems += 'API_BASE_URL in .env must be https://api.theterrang.com (or blank to use it by default). Release builds block plain http.'
}
if (-not (Get-EnvValue 'MAPBOX_ACCESS_TOKEN').StartsWith('pk.')) {
    $problems += 'MAPBOX_ACCESS_TOKEN in .env must be a public Mapbox token (pk....).'
}
$shareBase = Get-EnvValue 'SHARE_BASE_URL'
if ($shareBase -eq '') { $shareBase = 'https://theterrang.com' }
if (-not $shareBase.StartsWith('https://')) {
    $problems += 'SHARE_BASE_URL in .env must be https://theterrang.com (or blank).'
}
if ((Get-EnvValue 'GOOGLE_WEB_CLIENT_ID') -eq '') {
    Write-Warning 'GOOGLE_WEB_CLIENT_ID is empty: Sign in with Google will not work.'
}

if ($problems.Count -gt 0) {
    Write-Host ''
    Write-Host 'Cannot build a Play release yet:' -ForegroundColor Red
    $problems | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
    exit 1
}

$shareHost = ([Uri]$shareBase).Host

flutter pub get
flutter build appbundle --release `
    --obfuscate --split-debug-info=build/symbols `
    "--android-project-arg=terra.shareHost=$shareHost"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ''
Write-Host 'Upload this file to Google Play Console:' -ForegroundColor Green
Write-Host '  build/app/outputs/bundle/release/app-release.aab'
Write-Host 'Keep build/symbols (needed to read crash reports from obfuscated builds).'
