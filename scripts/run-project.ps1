param(
    [string]$FlutterSdk = 'E:\flutter_sdk\flutter',
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent

function IsListening([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Port); return $true }
    catch { return $false }
    finally { $client.Dispose() }
}

try {
    Set-Location -LiteralPath $projectRoot
    if (!(Get-Command flutter.bat -ErrorAction SilentlyContinue)) {
        $flutterBin = Join-Path $FlutterSdk 'bin'
        if (!(Test-Path -LiteralPath (Join-Path $flutterBin 'flutter.bat'))) {
            throw 'Flutter SDK not found. Install Flutter and add flutter/bin to PATH.'
        }
        $env:PATH = "$flutterBin;$env:PATH"
    }
    Get-Command node.exe -ErrorAction Stop | Out-Null
    Get-Command npm.cmd -ErrorAction Stop | Out-Null
    foreach ($requiredFile in @('server\.env', 'server\node_modules\mongoose\package.json', 'ai\.venv\Scripts\python.exe', 'app\mobile\.dart_tool\package_config.json')) {
        if (!(Test-Path -LiteralPath (Join-Path $projectRoot $requiredFile))) {
            throw "Missing $requiredFile. Complete setup in HUONG_DAN_CHAY_PROJECT.md first."
        }
    }
    if (!(IsListening 27017) -and !(Test-Path -LiteralPath (Join-Path $projectRoot '.tools\mongodb\bin\mongod.exe'))) {
        throw 'Local MongoDB is missing. See the manual startup instructions in HUONG_DAN_CHAY_PROJECT.md.'
    }
    if ($CheckOnly) {
        Write-Host 'OK: project paths, Flutter, Node.js, Python environment and MongoDB prerequisites.' -ForegroundColor Green
        exit 0
    }

    Write-Host 'Starting VocaLens services...' -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot 'start-local.ps1') -FlutterSdk $FlutterSdk
    Write-Host ''
    Write-Host 'Learner app: http://localhost:5000     (user / Demo@123456)'
    Write-Host 'Admin web:   http://localhost:3000/admin/  (admin / Demo@123456)'
    Write-Host 'Logs: .local'
    Write-Host ''

    if (IsListening 5000) {
        $page = Invoke-WebRequest -Uri 'http://localhost:5000' -UseBasicParsing -TimeoutSec 30
        if ($page.Content -notmatch 'flutter_bootstrap|VocaLens|flutter\.js') {
            throw 'Port 5000 is used by another website. Close that service or use a different Flutter port.'
        }
        $chromeCandidates = @(
            (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
            (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
        )
        $chromeExe = $chromeCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if ($chromeExe) {
            Start-Process -FilePath $chromeExe -ArgumentList 'http://localhost:5000'
        } else {
            Start-Process 'http://localhost:5000'
        }
        Write-Host 'The app is already running. Opened the existing app.' -ForegroundColor Green
    } else {
        Write-Host 'Opening Flutter on Chrome. Keep this window open; press q to stop Flutter.' -ForegroundColor Cyan
        & (Join-Path $PSScriptRoot 'run-web.ps1')
    }
} catch {
    Write-Host ''
    Write-Host ("Startup failed: " + $_.Exception.Message) -ForegroundColor Red
    Write-Host 'See HUONG_DAN_CHAY_PROJECT.md and .local logs.'
    exit 1
}

