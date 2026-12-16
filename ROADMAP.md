# Pendientes de Umbra

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Trabajo activo

- **Cierre de la migración a Godot:** la lista de paridad visual está resuelta (hito 39). Falta revisar a mano `builds/Umbra.exe` (ya regenerado); las diferencias aceptadas están en [Diferencias conocidas](docs/godot-port.md#diferencias-conocidas).

## Orden sugerido

1. **Récords:** conservar las mejores puntuaciones del jugador entre partidas.
2. **Segunda fase:** diseñar y añadir una segunda fase que se active al superar cierto puntaje.
3. **Selector e indicador de armas:** excluir del selector rápido del HUD las armas sin munición y mostrar una señal visual clara al recoger un arma.
4. **Aprendizaje y claridad de interfaz:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo; quitar del HUD las indicaciones de teclas que sobren y mejorar los nombres de objetos y efectos.
5. **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
6. **Subidón más notorio:** reforzar la señal visual para que su activación y duración se distingan mejor durante el combate y agregar efecto visual al jugador.
7. **Efectos de sangre:** añadir efectos visuales al recibir o causar daño, cuidando que no tapen personajes ni proyectiles.
8. **Objeto de invisibilidad:** agregar un objeto que permita al jugador hacerse invisible.
9. **Enemigos contra niños:** hacer que los enemigos maten a los niños cuando se crucen en su camino.
10. **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
11. **Configuración de teclas:** habilitar la configuración de teclas.
12. **Zoom del fondo:** bajar el zoom del fondo más allá del límite del mapa.
13. **Zoom de banquetas y esquinas:** corregir el zoom de banquetas y esquinas.
14. **Intersecciones de calles:** corregir el cuadro diferente que aparece en las intersecciones.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
