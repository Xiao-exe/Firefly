$ErrorActionPreference = "Stop"

$repo = "D:\Blog\Firefly"
$git = "C:\Program Files\Git\cmd\git.exe"
$logDir = Join-Path $env:LOCALAPPDATA "FireflyAutoSync"
$null = New-Item -ItemType Directory -Path $logDir -Force
$logFile = Join-Path $logDir "sync.log"

function Write-Log([string]$Message) {
    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Message
    Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8
}

Set-Location -LiteralPath $repo

try {
    Write-Log "start"

    $changes = & $git status --porcelain
    if (-not $changes) {
        Write-Log "no changes, skip"
        exit 0
    }

    & $git add -A
    $message = "chore: auto sync " + (Get-Date -Format "yyyy-MM-dd HH:mm")
    & $git commit -m $message | Out-Null

    $output = & $git push origin master 2>&1
    foreach ($line in $output) {
        Write-Log ([string]$line)
    }

    Write-Log "done"
    exit 0
}
catch {
    Write-Log ("failed: " + $_.Exception.Message)
    exit 1
}
