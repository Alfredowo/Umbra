$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$desktopLauncher = Get-Content (Join-Path $root "start-game.bat") -Raw
$webLauncherPath = Join-Path $root "start-web-prototype.bat"

if ($desktopLauncher -notmatch 'set "GAME_EXE=%~dp0builds\\Umbral\.exe"' -or $desktopLauncher -notmatch 'start "" "%GAME_EXE%"') {
	throw "El lanzador principal debe abrir el ejecutable de Godot."
}
if ($desktopLauncher -match 'http\.server|py -3') {
	throw "El lanzador principal todavía debe estar separado del servidor web."
}
if (-not (Test-Path $webLauncherPath)) {
	throw "Debe conservarse un lanzador explícito para el prototipo web."
}

$webLauncher = Get-Content $webLauncherPath -Raw
if ($webLauncher -notmatch 'py -3 -m http\.server 8765 --bind 127\.0\.0\.1') {
	throw "El lanzador del prototipo debe conservar el servidor local."
}

Write-Output "Desktop launcher tests passed"
