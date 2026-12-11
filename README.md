# Umbral

Juego de acción y supervivencia en Halloween con vista cenital, ahora como juego nativo de escritorio en Godot 4.7.2. El prototipo web se conserva como referencia de la migración.

## Iniciar el juego en Windows

Ejecuta `start-game.bat` para abrir `builds/Umbral.exe`. Si aún no existe, genera el ejecutable con `export-windows.bat`.

## Desarrollo con Godot

Abre esta carpeta en Godot 4.7.2 o ejecuta `godot --path .`. Consulta [el estado de portabilidad](docs/godot-port.md) para conocer lo validado y los pendientes.

## Exportar para Windows

Instala las plantillas de exportación de Godot 4.7.2 y ejecuta `export-windows.bat`. El ejecutable x86_64 se crea en `builds/Umbral.exe` con los datos del juego incluidos; esa carpeta no se sube a Git. También puedes ejecutar el preset `Windows Desktop` desde Godot o usar `godot --headless --path . --export-release "Windows Desktop" "builds/Umbral.exe"`.

## Prototipo web de referencia

La versión web ya no es el lanzamiento principal. Para abrirla durante la comparación de paridad, ejecuta `start-web-prototype.bat`.

## Documentación

- [GDD — visión y decisiones de diseño](GDD.md)
- [Pendientes priorizados](ROADMAP.md)
- [Sala de pruebas](docs/test-room.md)
- [Arquitectura del prototipo web de referencia](docs/architecture.md)
- [Reglas, controles y balance](docs/gameplay-and-balance.md)
- [Progresión, enemigos y recompensas](docs/progression.md)
- [Música y sonido](docs/audio.md)
- [Dirección visual](art-direction/visual-direction.md)
- [Sprites y atlas](assets/sprites/README.md)
- [Estado y etapas de migración a Godot](docs/godot-port.md)
