# Pendientes de Umbra

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Pendientes por área

### Progresión y contenido

- **Récords:** conservar las mejores puntuaciones del jugador entre partidas.
- **Segunda fase:** diseñar y añadir una segunda fase que se active al superar cierto puntaje.

### Combate y objetos

- **Selector e indicador de armas:** excluir del selector rápido del HUD las armas sin munición y mostrar una señal visual clara al recoger un arma.
- **Ataques con energía restante:** permitir seguir atacando con puños o navaja mientras quede energía, consumiéndola gradualmente hasta llegar a cero, como el dash.
- **Objeto de invisibilidad:** agregar un objeto que permita al jugador hacerse invisible.
- **Enemigos contra niños:** hacer que los enemigos maten a los niños cuando se crucen en su camino.
- **Pickup de onda:** comparar y alinear con el prototipo el ancla visual del pickup de carga de onda.
- **Explosión:** acercar el efecto de Godot a las 22 partículas del prototipo, que actualmente usa un sprite expandido.
- **Dirección de ataque con autoapuntado:** evitar que la animación del jugador cambie abruptamente hacia el cursor al derrotar al objetivo cuando el mouse está en el lado opuesto.
- **Enemigos fuera del campo visual:** hacer que los enemigos aparezcan fuera de la vista del jugador, como en la versión web; los fantasmas son la excepción y pueden aparecer dentro de ella.
- **Balas al reiniciar:** eliminar los proyectiles enemigos activos al reiniciar una partida para que no dañen al jugador recién aparecido.

### Interfaz y controles

- **Aprendizaje y claridad de interfaz:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo; quitar del HUD las indicaciones de teclas que sobren y mejorar los nombres de objetos y efectos.
- **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
- **Configuración de teclas:** habilitar la configuración de teclas.
- **Bordes de botones:** agregar bordes visibles a los botones de los menús.
- **Menú de pausa y efectos:** dar transparencia al fondo del menú de pausa y conservar durante la pausa los efectos visuales activos, como Subidón y Ultra Instinto.

### Presentación audiovisual

- **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
- **Volumen del glitch:** bajar considerablemente el volumen del efecto de glitch de Godot para equilibrarlo con los demás efectos de sonido.
- **Subidón más notorio:** reforzar la señal visual para que su activación y duración se distingan mejor durante el combate y agregar efecto visual al jugador.
- **Efectos de sangre:** añadir efectos visuales al recibir o causar daño, cuidando que no tapen personajes ni proyectiles.
- **Sprites y animaciones:** mejorar de forma general los sprites y las animaciones de todo el juego.
- **Fondo y atmósfera:** portar las hojas de otoño dispersas y la niebla de los bordes que aparecen en la versión web.
- **Adornos aleatorios:** generar aleatoriamente los adornos del escenario en Godot, como en la versión web.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
