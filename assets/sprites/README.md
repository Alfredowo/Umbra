# Arte de Umbral

Sprites y atlas creados para la dirección visual aprobada: cámara cenital 2D, noche azul pizarra, borgoña y oliva, luces ámbar localizadas y siluetas legibles durante el combate.

## Hojas y orden de celdas

- `hero-walk-sheet.png`: atlas 4×4. Filas: frente, izquierda, derecha y espalda. Cada fila contiene cuatro cuadros de caminata; las diagonales usan la fila lateral correspondiente, sin rotar el sprite.
- `npc-walk-atlas.png`: atlas 4×4. Filas: policía, niño, alienígena y espectro; cuatro cuadros de animación por fila.
- `monster-walk-atlas.png`: atlas 4×4 para los niños que aparecen durante la partida: cuatro monstruos sobrenaturales distintos con cuatro cuadros de caminata cada uno. El juego los dibuja como criaturas reales, aunque conservan su comportamiento actual.
- `vehicles-atlas.png`: atlas 2×3, leído por filas: patrulla y camioneta; tanque y helicóptero; robot y OVNI.
- `rooftop-atlas.png`: atlas 2×2, leído por filas: techo borgoña, techo azul pizarra, azotea oliva y tienda.
- `city-props-atlas.png`: atlas 2×2, leído por filas: reja, farol, calabazas y arbustos otoñales.
- `pickup-atlas.png`: atlas 4×4 con dulces, curación, chaleco, armas y munición en orden de lectura.
- `flamethrower-fire-atlas.png`: atlas 4×4 con 16 cuadros de una llamarada cónica animada; se orienta según el ataque y escala con su alcance.
- `civilian-car.png`: coche civil cenital para los vehículos estacionados.
- `night-paving-tile.png`: textura repetible de adoquín y asfalto; se dibuja bajo calles, edificios y actores.

Los atlas transparentes se dibujan con celdas iguales. La iluminación de faroles, el rayo del robot y la onda del OVNI se componen en Canvas sobre las imágenes.
