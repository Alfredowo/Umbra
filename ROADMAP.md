# Pendientes de Umbral

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Orden sugerido

1. **Investigar la muerte con chaleco restante:** corregir el caso observado en que el jugador murió mientras aún mostraba una carga de chaleco. La reproducción todavía es desconocida.
2. **Recuperación de enemigos atorados:** permitir que los enemigos sorteen obstáculos o recuperen su ruta cuando dejan de avanzar.
3. **Dulces con energía agotada:** permitir volver a usar un dulce cuando la energía llegue a cero.
4. **Selección rápida de armas:** excluir del selector del HUD las armas que ya no tienen munición.
5. **Indicador de arma obtenida:** añadir una señal visual clara cuando se recoge un arma.
6. **Iconos de objetos aún no obtenidos:** ocultar al inicio el icono de onda OVNI en el HUD y evaluar el mismo tratamiento para otros objetos que el jugador todavía no haya conseguido.
7. **Guardado de récords:** conservar los récords del jugador entre partidas.
8. **Segunda fase:** diseñar y añadir una segunda fase que se active al superar cierto puntaje.
9. **Dulce morado:** reemplazar su aspecto por una jeringa con líquido morado.
10. **Aprendizaje y claridad de interfaz:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo; quitar del HUD las indicaciones de teclas que sobren y mejorar los nombres de objetos y efectos.
11. **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
12. **Subidón más notorio:** reforzar la señal visual para que su activación y duración se distingan mejor durante el combate.
13. **Efectos de sangre:** añadir efectos visuales al recibir o causar daño, cuidando que no tapen personajes ni proyectiles.
14. **Objeto de invisibilidad:** agregar un objeto que permita al jugador hacerse invisible.
15. **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
16. **Rendimiento y migración a Godot:** migrar el juego a Godot y optimizar las etapas avanzadas con muchos enemigos. Investigar si el lag actual proviene de la lógica del juego o del entorno web/escritorio, y comprobar si la migración lo resuelve.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
