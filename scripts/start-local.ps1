param([string]$FlutterSdk = 'E:\flutter_sdk\flutter')
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$env:PATH = "$FlutterSdk\bin;$env:PATH"
$localDir = Join-Path $projectRoot '.local'
New-Item -ItemType Directory -Force -Path $localDir | Out-Null

function IsListening([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Port); return $true } catch { return $false } finally { $client.Dispose() }
}
function WaitPort([int]$Port) {
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if (IsListening $Port) { return }
        Start-Sleep -Seconds 1
    }
    throw "Service on port $Port failed. See .local logs."
}

$mongoExe = Join-Path $projectRoot '.tools\mongodb\bin\mongod.exe'
if (!(IsListening 27017)) {
    if (!(Test-Path -LiteralPath $mongoExe)) { throw 'Local mongod missing. Install MongoDB or configure server/.env for Atlas and start services manually.' }
    $dbDir = Join-Path $localDir 'mongodb'
    New-Item -ItemType Directory -Force -Path $dbDir | Out-Null
    $mongoArgs = '--dbpath "' + $dbDir + '" --bind_ip 127.0.0.1 --port 27017 --logpath "' + (Join-Path $localDir 'mongodb.log') + '"'
    Start-Process -FilePath $mongoExe -ArgumentList $mongoArgs -WindowStyle Hidden | Out-Null
    WaitPort 27017
}
if (!(IsListening 8000)) {
    Start-Process -FilePath (Join-Path $projectRoot 'ai\.venv\Scripts\python.exe') -ArgumentList '-m uvicorn main:app --host 127.0.0.1 --port 8000' -WorkingDirectory (Join-Path $projectRoot 'ai') -RedirectStandardOutput (Join-Path $localDir 'ai.out.log') -RedirectStandardError (Join-Path $localDir 'ai.err.log') -WindowStyle Hidden | Out-Null
    WaitPort 8000
}
if (!(IsListening 3000)) {
    Push-Location (Join-Path $projectRoot 'server')
    try {
        & npm.cmd run seed -- --if-empty
        if ($LASTEXITCODE -ne 0) { throw 'Vocabulary seed failed.' }
        & npm.cmd run seed:quiz-images -- --if-empty
        if ($LASTEXITCODE -ne 0) { throw 'Quiz image seed failed.' }
    } finally { Pop-Location }
    Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList 'src/server.js' -WorkingDirectory (Join-Path $projectRoot 'server') -RedirectStandardOutput (Join-Path $localDir 'server.out.log') -RedirectStandardError (Join-Path $localDir 'server.err.log') -WindowStyle Hidden | Out-Null
    WaitPort 3000
}
Write-Host 'Server: http://127.0.0.1:3000/health'
Write-Host 'YOLOv8:  http://127.0.0.1:8000/docs'
Write-Host 'Run app: cd app/mobile; flutter run'

