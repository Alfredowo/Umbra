# Arte de Umbral

Sprites y atlas creados para la dirección visual aprobada: cámara cenital 2D, noche azul pizarra, borgoña y oliva, luces ámbar localizadas y siluetas legibles durante el combate.

## Hojas y orden de celdas

- `hero-walk-sheet.png`: atlas 4×4. Filas: frente, izquierda, derecha y espalda. Cada fila contiene cuatro cuadros de caminata; las diagonales usan la fila lateral correspondiente, sin rotar el sprite.
- `npc-walk-atlas.png`: atlas 4×4. Filas: policía, niño, alienígena y espectro; cuatro cuadros de animación por fila.
- `soldier-walk-sheet.png`: fila de cuatro cuadros de caminata del soldado con uniforme oliva y escopeta; su silueta es distinta a la del policía.
- `exosuit-walk-sheet.png`: fila de cuatro cuadros orientados al frente; el soldado visible dentro del armazón abierto avanza con brazos robóticos y piernas mecánicas articuladas.
- `monster-walk-atlas.png`: atlas 4×4 para los niños que aparecen durante la partida: duende, calabaza con tentáculos, araña de un ojo y criatura cosida, en ese orden por filas, con cuatro cuadros de caminata cada uno. La variante se asigna por niño y no se repite dentro de un mismo grupo; se dibujan como criaturas reales, aunque conservan el comportamiento de los niños.
- `vehicles-atlas.png`: atlas 2×3, leído por filas: patrulla y camioneta; tanque y helicóptero; robot y OVNI.
- `helicopter-body-sheet.png`: atlas 2×2 del fuselaje del helicóptero sin las palas del rotor; el juego dibuja el rotor en Canvas con giro continuo y desenfoque.
- `autumn-house-atlas.png`: atlas 2×2, leído por filas: tres casas con variación de silueta y una tienda; fachadas, pórticos, ventanas, jardines y adornos de Halloween integrados. Se orientan todas hacia el mismo lado y se ordenan en una cuadrícula de 2×2 por cuadra.
- `autumn-tree-atlas.png`: atlas anterior de copas de arce y roble, conservado como recurso de referencia.
- `autumn-sidewalk-tile.png`: textura repetible de losas de concreto para las banquetas que bordean las calles.
- `autumn-sidewalk-corner-atlas.png`: atlas 2×2 con cuatro esquinas de bordillo de radio uniforme; cada curva enlaza de forma tangente con los tramos rectos de la banqueta.
- `autumn-garden-grass-tile.png`: textura repetible de césped oscuro con hojas otoñales escasas para las parcelas de jardín.
- `autumn-garden-tree-atlas.png`: atlas 2×2 de arces y robles otoñales para distribuir árboles en los patios.
- `rooftop-atlas.png`: atlas cenital anterior, conservado como recurso heredado; ya no se dibuja en el vecindario renovado.
- `city-props-atlas.png`: atlas 2×2, leído por filas: reja, farol, calabazas y arbustos otoñales.
- `pickup-atlas.png`: atlas 4×4 con dulces, curación, chaleco, armas y munición en orden de lectura.
- `flamethrower-fire-atlas.png`: atlas 4×4 con 16 cuadros de una llamarada cónica animada; se orienta según el ataque y escala con su alcance.
- `civilian-car.png`: sprite cenital conservado como recurso; los autos civiles estacionados se quitaron del mapa.
- `autumn-asphalt-tile.png`: textura repetible de asfalto azul violáceo nocturno, con grietas finas y hojas mínimas; se dibuja bajo calles, jardines, casas y actores.
- `night-paving-tile.png`: textura anterior de adoquín, conservada como recurso heredado; ya no se dibuja en el vecindario renovado.
- `combat-effects-atlas.png`: atlas 4×4, leído por filas. Contiene proyectiles mates de jugador y enemigos, perdigones, trazadoras, cohetes, granada, láser del robot, láser del jugador, onda expansiva del OVNI, corte de navaja, golpe, chispa y explosión. El renderer recorta el espacio transparente de cada celda antes de escalar el sprite.
- `game-ui-atlas.png`: atlas 4×4 para sombra de sprites, luz ámbar, humo, destello, onda del OVNI y viñeta. La mira, los corazones y las barras del HUD conservan el estilo dibujado en CSS/Canvas.
- `street-markings-atlas.png`: atlas 2×2 para pavimento, luz, raya de carril y paso peatonal; las marcas de carril y cruces no se muestran en el mapa.

Los atlas transparentes se dibujan con celdas iguales. Las fuentes PNG de fachadas, árboles, banquetas, asfalto y césped se conservan en `assets/sprites/`; el renderer carga sus versiones reducidas desde `assets/sprites/optimized/` para limitar el peso de descarga. Las hojas del soldado, exotraje y fuselaje del helicóptero también se cargan como PNG; las demás hojas optimizadas usan WebP. Los actores, pickups, proyectiles, avisos de ataque, golpes, cortes y partículas requieren sus sprites; el renderer informa en consola si un archivo no carga y ya no vuelve a dibujarlos con formas de respaldo. El HTML y CSS aún ordenan los paneles y textos del HUD.
