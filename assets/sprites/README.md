# Arte de Umbral

Sprites y atlas creados para la dirección visual aprobada: cámara cenital 2D, noche azul pizarra, borgoña y oliva, luces ámbar localizadas y siluetas legibles durante el combate.

## Hojas y orden de celdas

- `hero-walk-sheet.webp`: atlas 4×4. Filas: frente, izquierda, derecha y espalda. Cada fila contiene cuatro cuadros de caminata; las diagonales usan la fila lateral correspondiente, sin rotar el sprite.
- `npc-walk-atlas.webp`: atlas 4×4. Filas: policía, niño, alienígena y espectro; cuatro cuadros de animación por fila.
- `soldier-walk-sheet.webp`: fila de cuatro cuadros de caminata del soldado con uniforme oliva y escopeta; su silueta es distinta a la del policía.
- `exosuit-walk-sheet.webp`: fila de cuatro cuadros orientados al frente; el soldado visible dentro del armazón abierto avanza con brazos robóticos y piernas mecánicas articuladas.
- `monster-walk-atlas.webp`: atlas 4×4 para los niños que aparecen durante la partida: duende, calabaza con tentáculos, araña de un ojo y criatura cosida, en ese orden por filas, con cuatro cuadros de caminata cada uno. La variante se asigna por niño y no se repite dentro de un mismo grupo; se dibujan como criaturas reales, aunque conservan el comportamiento de los niños.
- `vehicles-atlas.webp`: atlas 2×3, leído por filas: patrulla y camioneta; tanque y helicóptero; robot y OVNI.
- `helicopter-body-sheet.webp`: atlas 2×2 del fuselaje del helicóptero sin las palas del rotor; el juego dibuja el rotor en Canvas con giro continuo y desenfoque.
- `autumn-house-atlas.webp`: atlas 2×2 anterior de fachadas; se conserva como referencia y ya no se dibuja en el vecindario.
- `autumn-tree-atlas.webp`: atlas anterior de copas de arce y roble, conservado como recurso de referencia.
- `autumn-sidewalk-tile.webp`: textura repetible de losas de concreto para las banquetas que bordean las calles.
- `autumn-sidewalk-corner-atlas.webp`: atlas 2×2 con cuatro esquinas de bordillo de radio uniforme; cada curva enlaza de forma tangente con los tramos rectos de la banqueta.
- `autumn-garden-grass-tile.webp`: textura repetible de césped oscuro con hojas otoñales escasas para las parcelas de jardín.
- `autumn-garden-tree-atlas.webp`: atlas 2×2 anterior de arces y robles; se conserva como referencia y ya no se dibuja en el mapa.
- rooftop-atlas.webp: atlas cenital anterior, conservado como referencia; ya no se dibuja en el vecindario.
- autumn-house-facade-atlas.webp: atlas 2x2 de las fachadas otoñales suministradas; leído por filas para las tres casas y la tienda.
- `city-props-atlas.webp`: atlas 2×2, leído por filas: reja, farol, calabazas y arbustos otoñales.
- `pickup-atlas.webp`: atlas 4×4 con dulce, jeringa de líquido morado (dulce especial), curación, chaleco, armas y munición en orden de lectura.
- `flamethrower-fire-atlas.webp`: atlas 4×4 con 16 cuadros de una llamarada cónica animada; se orienta según el ataque y escala con su alcance.
- `civilian-car.webp`: sprite cenital conservado como recurso; los autos civiles estacionados se quitaron del mapa.
- `autumn-asphalt-tile.webp`: textura repetible de asfalto azul violáceo nocturno, con grietas finas y hojas mínimas; se dibuja bajo calles, jardines, edificios y actores.
- `night-paving-tile.webp`: textura anterior de adoquín, conservada como recurso heredado; ya no se dibuja en el vecindario renovado.
- `combat-effects-atlas.webp`: atlas 4×4, leído por filas. Contiene proyectiles mates de jugador y enemigos, perdigones, trazadoras, cohetes, granada, láser del robot, láser del jugador, onda expansiva del OVNI, corte de navaja, golpe, chispa y explosión. El renderer recorta el espacio transparente de cada celda antes de escalar el sprite.
- `game-ui-atlas.webp`: atlas 4×4 para sombra de sprites, luz ámbar, humo, destello, onda del OVNI y viñeta. La mira, los corazones y las barras del HUD conservan el estilo dibujado en CSS/Canvas.
- `street-markings-atlas.webp`: atlas 2×2 para pavimento, luz, raya de carril y paso peatonal; las marcas de carril y cruces no se muestran en el mapa.

Los atlas transparentes se dibujan con celdas iguales. autumn-house-facade-atlas.webp es el nuevo atlas 2x2 de fachadas y reemplaza los tejados cenitales en el vecindario. Todos los sprites de producción están directamente en assets/sprites/; las fuentes de mayor resolución que tenían una versión de producción se conservaron convertidas a WebP en assets/sprites/source/. La carpeta optimized/ se eliminó. Los actores, pickups, proyectiles, avisos de ataque, golpes, cortes y partículas requieren sus sprites; el renderer informa en consola si un archivo no carga y ya no vuelve a dibujarlos con formas de respaldo. El HTML y CSS aún ordenan los paneles y textos del HUD.
