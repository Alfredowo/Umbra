# Arquitectura del juego

La versión principal es el juego nativo de escritorio en Godot 4.7.2. El prototipo web Canvas se conserva como referencia para revisar reglas, arte y comportamiento durante la validación de paridad; se inicia por separado con `start-web-prototype.bat`.

En Godot, las colisiones entre personajes consultan el índice espacial. Las comprobaciones de ocupación recorren los candidatos sin ordenarlos. La separación mantiene el orden de los personajes que se solapan y el movimiento solo ordena las direcciones alternativas cuando necesita resolver una obstrucción o un solapamiento.

Esta tabla describe la arquitectura del prototipo web de referencia:

| Archivo | Responsabilidad |
| --- | --- |
| index.html | Estructura del juego, HUD y pantallas. |
| styles.css | Disposición, tipografía, colores y efectos de interfaz. |
| js/main.js | Entrada, cámara y viewport, HUD y ciclo de cuadros. |
| js/game.js | Reglas, atributos, puntaje, combate, drops y progresión. |
| js/world.js | Dimensiones, creación del mapa, casas y colisiones. |
| js/renderer.js | Dibujo del mundo, personajes, objetos y barras de vida. |
| js/audio.js | Música y efectos sintetizados. |

El detalle de diseño está en [GDD.md](../GDD.md) y sus documentos enlazados. Para ejecutar el prototipo, consulta el [README](../README.md).

En Godot, `scripts/audio_manager.gd` concentra los ajustes persistentes (volúmenes, efectos visuales, rendimiento, teclas e indicaciones vistas), `scripts/records.gd` guarda los récords en un archivo aparte, `scripts/explosion_effect.gd` dibuja las explosiones con partículas y `shaders/edge_fog.gdshader` pinta la niebla de los bordes.

La [sala de pruebas](test-room.md) es una herramienta de desarrollo integrada al menú; usa el mismo mundo y lógica de combate, pero desactiva los spawns y la progresión automáticos.
