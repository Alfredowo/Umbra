# Pendientes de Umbral

Registro de herramientas de desarrollo y propuestas pendientes. Las propuestas no cambian por sí solas las decisiones vigentes del GDD.

## Herramientas de desarrollo

- **Sala de pruebas (implementada):** entorno separado de la partida normal para elegir enemigos y generarlos bajo demanda. Permite reiniciar la escena para revisar comportamientos, sprites, ataques y efectos sin desbloquearlos durante una partida. Es una herramienta de desarrollo, no contenido de la versión final.

## Orden sugerido

1. **Legibilidad del combate:** revisar contraste de jugador, enemigos, ítems y escenario en una escena de juego con varios efectos simultáneos.
2. **Progresión:** hacer más gradual el inicio y conservar el aumento de intensidad en etapas posteriores.
3. **Aprendizaje de controles:** introducir indicaciones breves y contextuales a medida que aparecen mecánicas, sin detener el ritmo.
4. **Límites del mapa:** diseñar un cierre visual coherente que evite que el borde parezca un espacio vacío.
5. **Tipografía:** definir estilos con identidad propia y mantener legibles los datos del HUD.
6. **Audio:** ampliar la variedad musical y sustituir o complementar sonidos provisionales con recursos de mayor calidad.
7. **Onda expansiva:** revisar en juego su brillo y legibilidad; la dirección visual ya la define como un anillo luminoso.
8. **Ataque alienígena:** al destruir un OVNI, hacer que libere tropas que persigan al jugador. Sus proyectiles pueden brillar y deben desaparecer tras un tiempo definido. Mantenerlos visualmente distintos de las balas comunes, que la dirección visual actual define como mates.
9. **Destellos de realidad:** explorar interrupciones visuales breves en las que los niños se distingan como tales. Probarlas como recurso narrativo y comprobar que no dificulten la lectura ni el control.

## Hallazgos de las pruebas de enemigos

### Armas y efectos

- Aumentar la velocidad con la que sale el fuego del lanzallamas del jugador.
- Reducir el giro visual de la navaja para que apenas se note.
- Ajustar el disparo de escopeta para distinguir sus perdigones y evitar que parezcan una nube.
- Hacer que los proyectiles de tanque y bazuca exploten en vez de desaparecer sin explosión.
- Evitar que las balas de ametralladora desaparezcan.
- Aumentar la velocidad a la que se consume la munición del láser.
- Aumentar la legibilidad de la onda expansiva del OVNI con un centro blanco y borde morado más brillante; el efecto actual no destaca lo suficiente.
- Recuperar en el láser la mira punteada y el aspecto anterior a su sprite propio, y añadir o conservar el brillo.
- Cambiar la patrulla para que dispare un proyectil normal en vez de usar la escopeta.

### Enemigos y progresión

- Quitar al sargento por su similitud con el policía y revisar la progresión para compensar el cambio.
- Revisar el giro y el ataque del helicóptero cuando el jugador se acerca; mantener presente su distancia de ataque actual.
- Hacer que las hélices del helicóptero se perciban girando de forma continua, sin distinguir las cuatro palas por separado.
- Hacer que el láser del robot acompañe el movimiento del robot después de iniciar el disparo, en vez de quedarse en la posición original.
- Dar al helicóptero dos ataques: conservar su disparo actual sin apuntador y añadir un proyectil explosivo dirigido a su apuntador actual, con más tiempo de aviso.

### Sprites y animación

- Crear un sprite propio para el soldado, distinto del policía.
- Diseñar para el soldado con exotraje un sprite de persona dentro de un traje mecánico humanoide con brazos y piernas articulados; usar la referencia cinematográfica de la película de Avatar como inspiración general, sin copiar un diseño concreto ni reutilizar el sprite del robot.
- Suavizar la rotación de los sprites para que no cambien de dirección de forma instantánea cuando el jugador pasa de un lado del enemigo al otro.

## Criterio para cerrar un pendiente

Anotar la decisión acordada, actualizar el documento de diseño correspondiente y validar el resultado en el juego cuando el cambio afecte la experiencia visual o el balance.
