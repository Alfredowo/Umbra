# Arquitectura del prototipo

El juego es un prototipo local para navegador. Está implementado con Canvas y módulos JavaScript, sin un paso de compilación documentado.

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
