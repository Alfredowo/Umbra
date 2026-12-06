# Umbral — dirección visual (borrador)

**Estado:** concepto para revisión; aún no implementado en el juego.

![Escena conceptual cenital de combate para Umbral](umbral-combat-concept-draft.png)

## Intención

Dar a Umbral una identidad nocturna y melancólica con pixel art cuidado, color y luz ambiental, sin llenar de decoración el espacio donde se esquivan proyectiles. La escena de combate es la prioridad visual.

## Cámara y composición

- Cámara cenital ortográfica, vista desde arriba; el juego sigue siendo 2D.
- Sin perspectiva de calles, horizonte ni paredes o fachadas que tapen actores.
- El suelo puede tener textura de adoquín/asfalto, grietas y variación de color de bajo contraste.
- La textura y los adornos se concentran cerca del perímetro; el centro conserva aire para leer jugador, enemigos y trayectorias.
- Profundidad solo con iluminación, sombras de contacto cortas y oclusión local sutil; sin polígonos 3D visibles.

## Protagonista

- Hoodie o suéter negro con gorro y cubrebocas sencillo; sin rasgos faciales ni logos.
- Silueta compacta y legible a tamaño de juego, con costuras y accesorios mínimos.
- Separación del fondo mediante bordes y luces gris-oliva discretos, no con un halo luminoso.

## Paleta provisional

| Uso | Muestra | Hex aproximado |
| --- | --- | --- |
| Sombra profunda | Azul noche | #171a2a |
| Suelo base | Azul pizarra | #29293b |
| Variación cálida | Borgoña apagado | #49313a |
| Acento orgánico | Oliva grisáceo | #59604d |
| Lámparas y ventanas | Ámbar | #d99b53 |
| Bala común clara | Crema mate | #e7d6ae |
| Bala común oscura | Cobre mate | #c77955 |
| Láser del robot | Cian blanco | #9beaff |
| Onda del OVNI | Ámbar-violeta | #e6a65e / #bd8ee8 |

Los tonos de balas comunes deben contrastar con el suelo, pero no emitir luz ni dejar estelas. Evitar una paleta cyberpunk dominante; el cian queda reservado al láser y como acento muy pequeño.

## Jerarquía de efectos

1. **Balas comunes:** formas sólidas, bordes definidos, sin bloom ni estela.
2. **Destello de disparo:** breve, pequeño y de borde duro; sin halo persistente.
3. **Láser del robot:** único rayo brillante con resplandor concentrado.
4. **Onda del OVNI:** anillo expansivo luminoso; glow limitado al borde de la onda.
5. **Iluminación ambiental:** lámparas y ventanas pueden proyectar charcos suaves de luz sobre el suelo.

## Prueba de legibilidad pendiente

Validar en la ventana real del juego con un bloque de ciudad, el protagonista, dos policías, el robot y el OVNI; añadir balas comunes, el láser y la onda a la vez. La prueba debe mantener separables las trayectorias y siluetas cuando aumenta la densidad de combate.

## Hoja conceptual del protagonista

![Protagonista con hoodie y cubrebocas en ocho orientaciones](umbral-hero-directions-draft.png)

Concepto de silueta en ocho direcciones: hoodie negro con gorro, cubrebocas sencillo y pocos detalles. Es una referencia para revisar el diseño; todavía requiere limpieza y prueba a la escala real del juego antes de convertirse en un spritesheet de producción.
