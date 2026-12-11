@echo off
setlocal
cd /d "%~dp0"
set "GAME_EXE=%~dp0builds\Umbra.exe"

if not exist "%GAME_EXE%" (
  echo No se encontro builds\Umbra.exe.
  echo Ejecuta export-windows.bat para generarlo primero.
  pause
  exit /b 1
)

start "" "%GAME_EXE%"
