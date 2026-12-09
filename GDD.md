# Umbral — documento de diseño (GDD)

**Estado:** documento central de visión y decisiones de diseño.
**Última revisión:** 7 de diciembre de 2026.

Este GDD resume la intención de Umbral y enlaza los documentos especializados. Los valores y reglas detallados viven junto a su tema para que puedan actualizarse sin duplicar el diseño.

## Visión del juego

Juego de acción y supervivencia en una ciudad durante Halloween. El jugador recorre calles en vista top-down, combate con armas que va encontrando y administra vida, energía, munición, curaciones y dulces. Atacar a alguien alerta a la policía; el puntaje hace que aparezcan unidades de mayor rango y vehículos más resistentes.

La presentación busca una identidad propia con ilustración 2D texturizada y lectura clara de personajes y recursos. Como referencias de tono o presentación se han mencionado *Hollow Knight*, *Celeste*, *Undertale*, *Stardew Valley*, *Blasphemous*, *Enter the Gungeon*, *Hotline Miami* y *Katana ZERO*; no se pretende copiar sus personajes, arte ni sistemas.

## Historia y tono

La historia ocurre en Halloween. El protagonista vive con esquizofrenia y percibe a los niños disfrazados que salen a pedir dulces como monstruos reales. Los ataca; los niños huyen y las agresiones atraen a la policía. Si los agentes alcanzan al protagonista, termina la partida.

La jugabilidad trata a esos personajes como niños: salen de casas, llevan disfraces, pueden huir y dejar dulces. La diferencia entre lo que el protagonista cree ver y lo que ocurre en las calles sostiene el conflicto narrativo.

## Alcance

### Prototipo actual

- Juego local de un jugador, ejecutado en navegador con Canvas y módulos JavaScript separados.
- Ciudad top-down con cámara que sigue al protagonista, calles y tejados cenitales. El mapa actual no genera árboles ni autos.
- Movimiento en ocho direcciones, apuntado con el mouse, combate, dash, armas, puntaje, enemigos, drops, recursos, música y efectos de sonido.
- Interfaz de juego integrada a la pantalla; no es una página informativa ni usa un botón de pantalla completa.

### Destino previsto

La intención es llevar el juego a Godot y distribuirlo como ejecutable de PC, con Steam como destino posterior. La migración, empaquetado, publicación, guardado, opciones, accesibilidad y contenido final todavía no están definidos en este prototipo. No se deben considerar implementados hasta acordarlos y construirlos.

## Ciclo de juego

1. Recorrer las calles y localizar personajes, armas, munición y recursos.
2. Apuntar y atacar; el primer golpe que conecta alerta a la policía.
3. Obtener puntos al derrotar enemigos y prepararse para refuerzos de rango creciente.
4. Recoger automáticamente los objetos al tocarlos; decidir cuándo gastar dulces y curaciones.
5. Sobrevivir hasta que la vida llegue a cero. La pantalla final muestra el puntaje.

## Documentos de diseño

- [Controles, mundo, sistemas y balance](docs/gameplay-and-balance.md)
- [Progresión, enemigos y recompensas](docs/progression.md)
- [Música y sonido](docs/audio.md)
- [Dirección visual](art-direction/visual-direction.md)
- [Inventario de sprites y atlas](assets/sprites/README.md)
- [Arquitectura del prototipo](docs/architecture.md)
- [Pendientes priorizados](ROADMAP.md)

## Decisiones que deben preservarse

- Movimiento top-down con cámara que acompaña al jugador y movimiento en ocho direcciones.
- Seis policías a pie recorren la ciudad desde el inicio. La alerta hace perseguir al jugador a los policías cercanos; la cobertura crece hasta tres policías por cuadra conforme aumenta el puntaje.
- Los niños salen de casas y la población se repone mientras el jugador siga vivo.
- Vida por unidades tipo corazones y energía regenerable tipo barra de acción.
- Dulces y curaciones se guardan y se usan a decisión del jugador; la munición se muestra.
- La partida es de supervivencia sin límite de tiempo ni condición de victoria. La dificultad escala indefinidamente por tiempo, puntaje y bajas, sin depender de si el jugador se mueve.
- La versión web es un prototipo para PC; el diseño debe poder trasladarse a Godot sin convertir la experiencia en una web informativa.

Los valores detallados en los documentos temáticos describen el estado actual del prototipo; cualquier cambio de balance debe actualizar tanto el código como el documento correspondiente.
