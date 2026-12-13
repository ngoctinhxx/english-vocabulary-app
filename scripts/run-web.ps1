param(
    [int]$Port = 5000,
    [string]$ApiBaseUrl = 'http://localhost:3000/api',
    [switch]$BuildOnly
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$flutterCommand = Get-Command flutter.bat -ErrorAction Stop
$taskJunction = Join-Path $env:LOCALAPPDATA 'vision-vocabulary-workspace'
if (!(Test-Path -LiteralPath $taskJunction)) {
    New-Item -ItemType Junction -Path $taskJunction -Value $projectRoot | Out-Null
}
if ((Get-Item -LiteralPath $taskJunction).Target -ne $projectRoot) {
    throw 'Workspace junction points to a different project.'
}
# Windows font subsetting tools require an ASCII path for release builds.
Push-Location (Join-Path $taskJunction 'app\mobile')
try {
    if ($BuildOnly) {
        & $flutterCommand.Source build web --no-wasm-dry-run --no-tree-shake-icons "--dart-define=API_BASE_URL=$ApiBaseUrl"
    } else {
        & $flutterCommand.Source run -d chrome --web-port $Port "--dart-define=API_BASE_URL=$ApiBaseUrl"
    }
    if ($LASTEXITCODE -ne 0) { throw 'Flutter web failed. See output above.' }
} finally { Pop-Location }
