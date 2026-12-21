# Saves the current RoomOS Control pages (and .exe, if present) under the next version name:
#   RoomOS-control-V1.<month>.<counter>.html   e.g. RoomOS-control-V1.12.000.html
# The counter (000-999) goes up by one on every run; the month is the month of saving.
# The previous version is moved to the "old HTML files" folder (created if missing); only the 5 newest stay there.
param([string]$Main = 'V1')
$ErrorActionPreference = 'Stop'

$dir  = $PSScriptRoot
$arch = Join-Path $dir 'old HTML files'
$base = 'RoomOS-control'
$rx   = "^$([regex]::Escape($base))(-light)?-$Main\.(\d{2})\.(\d{3})\.(html|exe)$"
$utf8 = New-Object System.Text.UTF8Encoding($false)

$known = @(Get-ChildItem -LiteralPath $dir -File) + @(if (Test-Path $arch) { Get-ChildItem -LiteralPath $arch -File }) |
  Where-Object { $_.Name -match $rx }
$next = 0
if ($known) { $next = [int]($known | ForEach-Object { [int]([regex]::Match($_.Name, $rx).Groups[3].Value) } | Measure-Object -Maximum).Maximum + 1 }
if ($next -gt 999) { throw "Counter limit 999 reached for $Main. Raise the main version, e.g. -Main V2." }
$ver = '{0}.{1:D2}.{2:D3}' -f $Main, (Get-Date).Month, $next

function Current($variant, $ext) {
  $f = Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Name -match $rx -and [string]$Matches[1] -eq $variant -and $Matches[4] -eq $ext } |
    Sort-Object { [int]([regex]::Match($_.Name, $rx).Groups[3].Value) } | Select-Object -Last 1
  if (-not $f -and $ext -eq 'html') {
    $legacy = Join-Path $dir ("roomos-control$variant.html")
    if (Test-Path -LiteralPath $legacy) { $f = Get-Item -LiteralPath $legacy }
  }
  $f
}

$made = @()
foreach ($variant in '', '-light') {
  foreach ($ext in 'html', 'exe') {
    $src = Current $variant $ext
    if (-not $src) { continue }
    $dest = Join-Path $dir "$base$variant-$ver.$ext"
    if ($ext -eq 'html') {
      $s = [IO.File]::ReadAllText($src.FullName)
      $s = [regex]::Replace($s, '(<meta name="version" content=")[^"]*(")', "`${1}$ver`${2}")
      $s = [regex]::Replace($s, '(<span class="ver" id="appVer"[^>]*>)[^<]*(</span>)', "`${1}$ver`${2}")
      [IO.File]::WriteAllText($dest, $s, $utf8)
    } else {
      Copy-Item -LiteralPath $src.FullName -Destination $dest
    }
    if (-not (Test-Path $arch)) { New-Item -ItemType Directory -Path $arch | Out-Null }
    if ($src.Name -match $rx) { Move-Item -LiteralPath $src.FullName -Destination $arch }
    else { Remove-Item -LiteralPath $src.FullName }
    $made += Split-Path $dest -Leaf
  }
}
if (-not $made) { throw 'No RoomOS Control page found to version.' }
# Keep only the 5 newest HTML versions in the archive folder.
if (Test-Path $arch) {
  $arc = @(Get-ChildItem -LiteralPath $arch -File -Filter *.html | Where-Object { $_.Name -match $rx } | Sort-Object { [int]([regex]::Match($_.Name, $rx).Groups[3].Value) } -Descending)
  if ($arc.Count -gt 5) { $arc | Select-Object -Skip 5 | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force; "  removed from archive (limit 5): $($_.Name)" } }
}
"Version $ver saved:"; $made | ForEach-Object { "  $_" }
