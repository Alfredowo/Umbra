# Sala de pruebas

Herramienta de desarrollo para inspeccionar enemigos y personajes sin desbloquearlos en una partida normal.

## Uso

En la versión web, la sala solo está disponible desde `localhost`, `127.0.0.1` o `::1`; el botón no aparece en despliegues como Vercel. En Godot de escritorio, está disponible desde el menú principal, incluida la compilación de Windows.

1. En el menú principal local, elige **Sala de pruebas**.
2. Selecciona un personaje o enemigo y una cantidad de **1 a 8**.
3. Pulsa **Generar** para colocarlos cerca del jugador.
4. Usa **Reiniciar sala** para limpiar la escena y restablecer la partida de prueba, o **Volver al menú** para salir.

WASD, mouse, espacio y las demás acciones funcionan igual que en la partida normal. En Godot, la sala inicia con las armas disponibles, **99** unidades de munición para cada arma de fuego, **99** cargas de camuflaje (invisibilidad), **3 cargas de chaleco**, **99** dulces, **99** ondas expansivas y **99** curaciones. Ultra Instinto empieza cargado al **100%** y se activa al mantener **Shift**. Los demás recursos se consumen con sus controles normales.

## Reglas de este modo

- No aparecen niños, patrullas ni refuerzos automáticamente; la dificultad no escala con el tiempo o el puntaje.
- Los personajes generados usan su comportamiento, ataques, colisiones y drops habituales.
- Los enemigos terrestres aparecen en espacios transitables cerca del jugador; los aéreos pueden aparecer sobre edificios.
- El jugador conserva su vida normal y puede perder la prueba. La pantalla de fin permite reintentar o volver al menú.
- La sala usa el mismo mapa y renderer que la partida normal. No altera las reglas del modo de supervivencia.
- En Godot, la sala no registra récords ni muestra indicaciones contextuales; el selector de armas funciona igual (con 99 de munición todas aparecen).

## Godot de escritorio

El menú de escritorio muestra **Sala de pruebas** en la compilación de Windows. La sala ofrece los mismos enemigos y personajes, cantidades de 1 a 8, reinicio y regreso al menú. Comienza con todas las armas, munición, 99 cargas de camuflaje, consumibles, chaleco completo y Ultra Instinto al 100%; no genera enemigos ni progresión automáticamente.
