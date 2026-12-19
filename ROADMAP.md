# Pendientes de Umbra

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Pendientes por área

### Progresión y contenido

- **Segunda fase:** diseñar y añadir una segunda fase que se active al superar cierto puntaje.

### Combate y objetos

- **Objeto de invisibilidad:** agregar un objeto que permita al jugador hacerse invisible.

### Interfaz y controles

- **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
- **Tutorial:** diseñar algún tipo de tutorial que enseñe los controles y las mecánicas principales más allá de las indicaciones contextuales actuales.

### Rendimiento

- **Revisión de optimización:** volver a medir y revisar el rendimiento del juego (FPS, picos con población avanzada y consumo de memoria) con el ejecutable exportado, y corregir los cuellos de botella que aparezcan. Ver `docs/performance.md`.

### Presentación audiovisual

- **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
- **Volumen del glitch (implementado, pendiente de probar):** bajar considerablemente el volumen del efecto de glitch de Godot para equilibrarlo con los demás efectos de sonido.
- **Sprites y animaciones:** mejorar de forma general los sprites y las animaciones de todo el juego.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
