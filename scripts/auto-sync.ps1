$ErrorActionPreference = "Continue"

$repo = "D:\Blog\Firefly"
$git = "C:\Program Files\Git\cmd\git.exe"
$pnpm = "C:\Users\Ryan\AppData\Roaming\npm\pnpm.cmd"
$logDir = Join-Path $env:LOCALAPPDATA "FireflyAutoSync"
$null = New-Item -ItemType Directory -Path $logDir -Force
$logFile = Join-Path $logDir "sync.log"

function Write-Log([string]$Message) {
    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Message
    Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8
}

Set-Location -LiteralPath $repo

Write-Log "start"

$changes = & $git status --porcelain 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Log "git status failed"
    exit 1
}
if (-not $changes) {
    Write-Log "no changes, skip"
    exit 0
}

Write-Log "build check"
$buildOutput = & $pnpm build 2>&1
if ($LASTEXITCODE -ne 0) {
    $buildOutput | Select-Object -Last 20 | ForEach-Object { Write-Log ([string]$_) }
    Write-Log "build failed, abort"
    exit 1
}
Write-Log "build ok"

& $git add -A 2>&1 | ForEach-Object { Write-Log ([string]$_) }
if ($LASTEXITCODE -ne 0) {
    Write-Log "git add failed"
    exit 1
}

$message = "chore: auto sync " + (Get-Date -Format "yyyy-MM-dd HH:mm")
& $git commit -m $message 2>&1 | ForEach-Object { Write-Log ([string]$_) }
if ($LASTEXITCODE -ne 0) {
    Write-Log "git commit failed"
    exit 1
}

& $git pull --rebase origin master 2>&1 | ForEach-Object { Write-Log ([string]$_) }
if ($LASTEXITCODE -ne 0) {
    Write-Log "git pull failed, abort push"
    exit 1
}

& $git push origin master 2>&1 | ForEach-Object { Write-Log ([string]$_) }
if ($LASTEXITCODE -ne 0) {
    Write-Log "git push failed"
    exit 1
}

Write-Log "done"
exit 0
