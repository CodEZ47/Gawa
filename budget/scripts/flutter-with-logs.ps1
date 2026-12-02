<#
.SYNOPSIS
  Runs `flutter run` or `flutter build` with every line mirrored to budget/logs/.

.DESCRIPTION
  Merges stdout and stderr (2>&1), mirrors to the console, and appends to:
    - logs/flutter-run-latest.log   or   logs/flutter-build-latest.log
    - logs/flutter-<run|build>-<timestamp>.log   (same session, archive copy)

  Run from repo root or anywhere; the script changes directory to budget/.

.EXAMPLE
  .\scripts\flutter-with-logs.ps1 run
  .\scripts\flutter-with-logs.ps1 run --release
  .\scripts\flutter-with-logs.ps1 build apk
#>
param(
  [Parameter(Position = 0, Mandatory = $true)]
  [ValidateSet('run', 'build')]
  [string]$Command,

  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$FlutterArgs
)

$ErrorActionPreference = 'Continue'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$budgetRoot = (Resolve-Path (Join-Path $scriptDir '..')).Path
Set-Location -LiteralPath $budgetRoot

$logsDir = Join-Path $budgetRoot 'logs'
New-Item -ItemType Directory -Force -Path $logsDir | Out-Null

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$latestName = if ($Command -eq 'run') { 'flutter-run-latest.log' } else { 'flutter-build-latest.log' }
$latest = Join-Path $logsDir $latestName
$archive = Join-Path $logsDir "flutter-$Command-$stamp.log"

Remove-Item -LiteralPath $latest, $archive -ErrorAction SilentlyContinue

$header = "=== flutter $Command $(Get-Date -Format 'o') (cwd: $budgetRoot) ==="
$header | Out-File -FilePath $latest -Encoding utf8
$header | Out-File -FilePath $archive -Encoding utf8
Write-Host $header

# Mirror: console + latest + archive (streaming). Exit code from flutter may not
# propagate through Tee on Windows PowerShell 5.1; use PowerShell 7+ when possible.
& flutter $Command @FlutterArgs 2>&1 |
  Tee-Object -FilePath $latest -Append |
  Tee-Object -FilePath $archive -Append

exit $LASTEXITCODE
