param([string]$Device, [string]$ApiBaseUrl = 'http://10.0.2.2:3000/api', [switch]$BuildOnly)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$flutterCommand = Get-Command flutter.bat -ErrorAction SilentlyContinue
if (!$flutterCommand) { throw 'Flutter SDK was not found on PATH. Install Flutter and reopen the terminal.' }
$flutterExe = $flutterCommand.Source
# Java/Gradle on this Windows machine cannot resolve Unicode classpaths.
# A junction keeps the actual project in its original directory.
$taskJunction = Join-Path $env:LOCALAPPDATA 'vision-vocabulary-workspace'
if (!(Test-Path -LiteralPath $taskJunction)) {
    New-Item -ItemType Junction -Path $taskJunction -Value $projectRoot | Out-Null
}
if ((Get-Item -LiteralPath $taskJunction).Target -ne $projectRoot) { throw 'Workspace junction points to a different project.' }
Push-Location (Join-Path $taskJunction 'app\mobile')
try {
    if ($BuildOnly) { & $flutterExe build apk --debug "--dart-define=API_BASE_URL=$ApiBaseUrl" }
    elseif ($Device) { & $flutterExe run -d $Device "--dart-define=API_BASE_URL=$ApiBaseUrl" }
    else { & $flutterExe run "--dart-define=API_BASE_URL=$ApiBaseUrl" }
    if ($LASTEXITCODE -ne 0) { throw 'Flutter command failed. See output above.' }
} finally { Pop-Location }
