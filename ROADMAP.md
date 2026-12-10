# Pendientes de Umbral

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Orden sugerido

1. **Récords:** conservar las mejores puntuaciones del jugador entre partidas.
2. **Segunda fase:** diseñar y añadir una segunda fase que se active al superar cierto puntaje.
3. **Selector e indicador de armas:** excluir del selector rápido del HUD las armas sin munición y mostrar una señal visual clara al recoger un arma.
4. **Aprendizaje y claridad de interfaz:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo; quitar del HUD las indicaciones de teclas que sobren y mejorar los nombres de objetos y efectos.
5. **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
6. **Subidón más notorio:** reforzar la señal visual para que su activación y duración se distingan mejor durante el combate.
7. **Efectos de sangre:** añadir efectos visuales al recibir o causar daño, cuidando que no tapen personajes ni proyectiles.
8. **Objeto de invisibilidad:** agregar un objeto que permita al jugador hacerse invisible.
9. **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
10. **Rendimiento y migración a Godot:** migrar el juego a Godot y optimizar las etapas avanzadas con muchos enemigos. Investigar si el lag actual proviene de la lógica del juego o del entorno web/escritorio, y comprobar si la migración lo resuelve.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
