@echo off
setlocal
cd /d "%~dp0"
where py.exe >nul 2>nul
if errorlevel 1 (
  echo No se encontro el lanzador de Python. Instala Python o ejecuta: python -m http.server 8765
  pause
  exit /b 1
)
start "" /b py -3 -m http.server 8765 --bind 127.0.0.1
timeout /t 2 /nobreak >nul
start "" "http://127.0.0.1:8765"
echo Prototipo web de Umbral activo en http://127.0.0.1:8765
echo Cierra esta ventana para detener el servidor local.
pause >nul
