# Builds the Windows release, installs it to a fixed folder and puts a
# "TV Watcher" shortcut on the desktop. The shortcut opens the built app
# directly: no Flutter, no build, no console window.
#
#   powershell -ExecutionPolicy Bypass -File tools\install_windows.ps1
#
# Rerun (or double-click update_tv_watcher.cmd) to update the installed copy
# after source changes. Pass -SkipBuild to reinstall the last release build.
#
# Install folder: %LOCALAPPDATA%\Programs\TV Watcher
# The repo's .env (TMDB token) is copied next to the exe so posters work.
param([switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\TV Watcher'
$release = 'build\windows\x64\runner\Release'
$exeName = 'tv_watcher.exe'

# A running installed or release copy locks its files; a debug run is fine.
$releaseFull = (Join-Path (Get-Location) $release)
$locked = Get-Process -Name 'tv_watcher' -ErrorAction SilentlyContinue | Where-Object {
  $_.Path -and ($_.Path.StartsWith($installDir, 'OrdinalIgnoreCase') -or $_.Path.StartsWith($releaseFull, 'OrdinalIgnoreCase'))
}
if ($locked) { throw 'TV Watcher (installed copy) is running. Close it, then run this again.' }

if (-not $SkipBuild) {
  flutter pub get
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw 'flutter build failed' }
}
if (-not (Test-Path "$release\$exeName")) { throw "$exeName not found in $release" }

# Replace the installed app files; keep a .env the user put there.
New-Item -ItemType Directory -Force $installDir | Out-Null
robocopy $release $installDir /MIR /XF .env *.sqlite *.db /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "copy to $installDir failed (robocopy $LASTEXITCODE)" }
$global:LASTEXITCODE = 0

if (Test-Path '.env') { Copy-Item '.env' (Join-Path $installDir '.env') -Force }

$exe = Join-Path $installDir $exeName
$desktop = [Environment]::GetFolderPath('Desktop')
$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut((Join-Path $desktop 'TV Watcher.lnk'))
$lnk.TargetPath = $exe
$lnk.WorkingDirectory = $installDir
$lnk.IconLocation = "$exe,0"
$lnk.Description = 'TV Watcher'
$lnk.Save()

Write-Host "Installed to $installDir"
Write-Host "Desktop shortcut: $(Join-Path $desktop 'TV Watcher.lnk')"
