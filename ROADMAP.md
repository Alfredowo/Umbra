# Pendientes de Umbral

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Orden sugerido

2. **Aprendizaje de controles:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo.
3. **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
4. **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
7. **Subidón más notorio:** reforzar la señal visual para que su activación y duración se distingan mejor durante el combate.
8. **Efectos de sangre:** añadir efectos visuales al recibir o causar daño, cuidando que no tapen personajes ni proyectiles.
9. **Renovación visual del vecindario según la referencia (pendiente):** transformar la escena actual de tejados cenitales y pixel art para acercarla a la calle otoñal ilustrada de la imagen. El alcance propuesto incluye:
   - Resolver primero la diferencia con la dirección visual vigente: hoy se especifica cámara cenital sin fachadas, mientras que la referencia muestra casas de frente. Acordar cómo representar esas fachadas y conservar la lectura de la calle, los actores y los ataques; después actualizar `art-direction/visual-direction.md` con la decisión.
   - Rediseñar las casas para que miren hacia la calle, con entradas, puertas, pórticos, ventanas iluminadas y variación de siluetas; el tejado ya no sería el único elemento que representa cada casa.
   - Construir banquetas continuas con bordillos, esquinas y transiciones claras entre casas, jardines y pavimento.
   - Añadir árboles otoñales más grandes que enmarquen las esquinas y bordes de la escena, con copas rojizas y anaranjadas, sin ocultar el espacio de combate.
   - Completar la decoración de temporada en casas y jardines: cercas, arbustos, calabazas, hojas caídas y detalles de porches, distribuidos con espacio suficiente para los actores.
   - Mejorar la iluminación de ventanas, entradas, adornos y farolas. Combinar el ambiente azul violeta nocturno con luces cálidas localizadas, transparencias y caída gradual; conservar visible lo que queda bajo cada luz.
   - Rehacer o reemplazar los atlas actuales para que edificios, árboles, pavimento y adornos compartan el estilo ilustrado, la textura y el nivel de detalle de la referencia.
   - Validar el resultado durante el juego con HUD, jugador, enemigos y ataques visibles, y ajustar escala, iluminación y decoración para distintas ventanas sin perder legibilidad.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
