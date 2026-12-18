# Uploads the current state of this folder to GitHub:
#   local folder : the folder this script is in (multi matrix helper)
#   GitHub       : https://github.com/mthissen-cisco/roomos-control  (branch main)
# Steps: safety check -> git add -A -> commit -> push -> refresh the separate clone.
# Use -DryRun to only show what would be uploaded.
param(
  [string]$Message = '',
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$dir      = $PSScriptRoot
$expected = 'https://github.com/mthissen-cisco/roomos-control.git'
$clone    = 'C:\Users\mthissen\GitHub\roomos-control'   # separate local copy, refreshed after the upload (if it exists)
Set-Location -LiteralPath $dir

function Invoke-Git {
  # runs git, returns its output as text, stops on errors (git writes progress to stderr, so no PowerShell error handling on it)
  $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
  $out = & git.exe @args 2>&1 | ForEach-Object { "$_" }
  $code = $LASTEXITCODE; $ErrorActionPreference = $old
  if ($code -ne 0) { throw "git $($args -join ' ') failed:`n$($out -join "`n")" }
  ($out -join "`n").TrimEnd()
}

# 1) the folder must be the right repository
$url = Invoke-Git remote get-url origin
if ($url -ne $expected) { throw "Wrong repository: origin is '$url', expected '$expected'. Nothing uploaded." }
$branch = Invoke-Git rev-parse --abbrev-ref HEAD
if ($branch -ne 'main') { throw "Branch is '$branch', expected 'main'. Nothing uploaded." }

# 2) safety check: the repository is public, so never upload credentials
$changed = (Invoke-Git status --porcelain) -split "`n" | Where-Object { $_.Trim() } | ForEach-Object { $_.Substring(3).Trim('"') }
$bad = @()
foreach ($f in $changed) {
  if ($f -match '(^|/)(\.env|id_rsa|id_ed25519)$|\.(pem|key|pfx|p12|kdbx)$') { $bad += "$f  (sensitive file type)"; continue }
  $p = Join-Path $dir $f
  if ((Test-Path -LiteralPath $p -PathType Leaf) -and $f -match '\.(html|ps1|md|mdc|js|json|txt|csv)$') {
    $hit = Select-String -LiteralPath $p -Pattern '(?i)(password|passwd|secret|api[_-]?key|token)\s*[:=]\s*["'']?[A-Za-z0-9+/_\-]{12,}|BEGIN (RSA|OPENSSH|EC|PRIVATE)|gh[pousr]_[A-Za-z0-9]{20,}' | Select-Object -First 1
    if ($hit) { $bad += "$f  line $($hit.LineNumber)" }
  }
}
if ($bad) { throw "Upload stopped: possible credentials found. Check and remove them first:`n  $($bad -join "`n  ")" }

# 3) what will be uploaded
$ahead = [int](Invoke-Git rev-list --count 'origin/main..HEAD')
if (-not $changed -and $ahead -eq 0) { "Nothing to upload: GitHub is already up to date."; return }
"To upload: $($changed.Count) changed file(s), $ahead commit(s) not yet on GitHub."
$changed | Select-Object -First 30 | ForEach-Object { "  $_" }
if ($changed.Count -gt 30) { "  ... and $($changed.Count - 30) more" }
if ($DryRun) { "Dry run: nothing committed or pushed."; return }

# 4) commit + push
if ($changed) {
  if (-not $Message) {
    $page = Get-ChildItem -LiteralPath $dir -File -Filter 'RoomOS-control-V*.html' | Sort-Object Name | Select-Object -Last 1
    $ver  = if ($page -and $page.Name -match '-(V[\d.]+)\.html$') { $Matches[1] } else { 'n/a' }
    $Message = "Sync $(Get-Date -Format 'yyyy-MM-dd HH:mm'): current page $ver"
  }
  Invoke-Git add -A | Out-Null
  Invoke-Git commit -q -m $Message | Out-Null
}
Invoke-Git push origin main | Out-Null
$short = Invoke-Git rev-parse --short HEAD
"Uploaded to $($expected -replace '\.git$',''): commit $short on main."

# 5) refresh the separate clone (best effort)
if (Test-Path -LiteralPath (Join-Path $clone '.git')) {
  $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; $null = & git.exe -C $clone pull --ff-only origin main 2>&1; $pc = $LASTEXITCODE; $ErrorActionPreference = $old; if ($pc -eq 0) { "Separate clone updated: $clone" } else { "Separate clone not updated (pull exit code $pc)" }

}
