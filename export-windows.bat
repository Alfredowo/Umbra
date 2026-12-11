@echo off
setlocal
cd /d "%~dp0"

where godot.exe >nul 2>nul
if errorlevel 1 (
  where godot.cmd >nul 2>nul
  if errorlevel 1 (
    echo No se encontro Godot en PATH. Instala Godot 4.7.2 y agrega godot.exe a PATH.
    exit /b 1
  )
)

if not exist builds mkdir builds
godot --headless --path . --export-release "Windows Desktop" "builds/Umbral.exe"
if errorlevel 1 exit /b 1

echo Ejecutable creado en builds\Umbral.exe
