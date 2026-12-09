# Umbral — dirección visual

**Estado:** dirección visual aprobada; la renovación ilustrada del vecindario conserva la cámara cenital y requiere revisión de legibilidad en juego.

![Escena conceptual cenital de combate para Umbral](umbral-combat-concept-draft.png)

## Intención

Dar a Umbral una identidad nocturna y melancólica con ilustración 2D texturizada, color y luz ambiental, sin llenar de decoración el espacio donde se esquivan proyectiles. La escena de combate es la prioridad visual.

## Cámara y composición

- Cámara cenital ortográfica para el movimiento y el combate; el juego sigue siendo 2D.
- Las casas se presentan como fachadas ilustradas en perspectiva elevada, con puertas y pórticos orientados hacia el mismo lado. Se ordenan en una cuadrícula de 2×2 por cuadra; no se rotan las casas ni se cambia la proyección cenital de actores, proyectiles o calles.
- Las fachadas, jardines y árboles respetan las colisiones y el espacio de combate; su escala no debe tapar actores ni trayectorias.
- El suelo usa adoquín/asfalto azul violáceo oscuro con grietas y variación de bajo contraste. Hojas pequeñas en tonos cobre, calabaza y ocre aparecen de forma escasa en las calles; el centro conserva suficiente pavimento despejado para leer el combate.
- La textura y los adornos se concentran cerca del perímetro; el centro conserva aire para leer jugador, enemigos y trayectorias.
- Banquetas con textura propia de losas de concreto y bordillos recorren ambos lados de las calles, siempre fuera del asfalto; sprites de esquina redondean las cuatro curvas en cada intersección. Césped texturizado cubre los jardines de las casas y árboles otoñales los enmarcan dentro de las cuadras, fuera de las calles.
- Árboles de copa rojiza, naranja, cobre y ocre enmarcan los bordes de las cuadras. La profundidad se resuelve con ilustración 2D, iluminación y sombras suaves; sin polígonos 3D visibles.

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
| Lámparas y ventanas | Ámbar y naranja | #d99b53 |
| Bala común clara | Crema mate | #e7d6ae |
| Bala común oscura | Cobre mate | #c77955 |
| Láser del robot | Cian blanco | #8deaff / #ffffff |
| Láser del jugador | Turquesa claro | #72d7c4 / #ffffff |
| Onda del OVNI | Centro blanco y borde violeta | #ffffff / #b994e8 |
| Onda del jugador | Centro blanco y borde violeta cálido | #ffffff / #c18fe8 |
| Proyectiles de tropas alienígenas | Verde pálido luminoso, acento localizado | #a4ff88 / #f4ffd9 |

Los tonos de balas comunes deben contrastar con el suelo, pero no emitir luz ni dejar estelas. Solo los proyectiles de las tropas alienígenas usan un brillo verde pálido localizado para distinguirlos de las balas comunes. Durante el segundo de protección inicial, cada tropa queda dentro de un escudo circular verde pálido, con relleno translúcido; pulsa y se desvanece al terminar. El cuerpo de la tropa no brilla. Evitar una paleta cyberpunk dominante; el cian queda reservado al láser y como acento muy pequeño.

## Jerarquía de efectos

1. **Balas comunes:** formas sólidas, bordes definidos, sin bloom ni estela. Los proyectiles de las tropas alienígenas son la excepción: puntos verdes pequeños con halo corto.
2. **Destello de disparo:** breve, pequeño y de borde duro; sin halo persistente.
3. **Láser:** rayo brillante con núcleo blanco y resplandor concentrado; el robot usa cian, el jugador turquesa, y la carga del robot se indica con una línea punteada.
4. **Ondas expansivas:** la del OVNI y la del jugador comparten grosor, núcleo blanco y nivel de resplandor; cambia ligeramente el tono violeta del borde.
5. **Iluminación ambiental:** faroles opacos proyectan un resplandor ámbar dorado concentrado en el centro y muy translúcido hacia afuera; el color se disuelve antes del borde, sin cuadros ni bloques brillantes. Las calabazas y ventanas pueden aportar puntos cálidos menores. Las luces ambientales no cubren actores ni trayectorias.

## Recursos ya integrados

El render usa imágenes locales en `assets/sprites/`: texturas de asfalto, césped y banquetas, fachadas, árboles otoñales, props de ciudad, coche civil, vehículos enemigos, pickups, hoja animada del protagonista y hojas de policía, soldado, exotraje abierto con el humano visible, niños, alienígena y espectro. El fuselaje del helicóptero se dibuja separado de las palas, que giran continuamente. Los personajes animados tienen cuatro cuadros de movimiento; las filas de cada atlas se documentan en `assets/sprites/README.md`.

La cámara y las reglas de combate siguen siendo top-down 2D aunque las casas muestren sus fachadas. Las hojas caídas se generan en una cuadrícula determinista para que no cambien al moverse la cámara. Las balas ordinarias no emiten luz; el brillo fuerte se reserva para los rayos láser y la onda del OVNI. Las ventanas y farolas aportan luz ámbar concentrada que se desvanece gradualmente.

### Cierre del mapa

El último tramo transitable termina en una guarnición baja de concreto, visible como una línea continua con reflectores ámbar espaciados. Al acercarse al límite, la cámara deja de seguir al jugador y mantiene la guarnición al **75%** de la pantalla en los lados derecho e inferior (al **25%** en los lados opuestos), dejando visible el exterior. La cuadrícula de cuadras y calles conserva su tamaño y alineación hasta este perímetro rectangular. La calle existente se prolonga por fuera de los lados derecho e inferior; arriba e izquierda, la primera calle de la cuadrícula ya llega al límite y no se duplica. Después continúa el pavimento exterior. Se eliminan las azoteas añadidas más allá del mapa. Una niebla azul grisácea visible entra desde los bordes de la pantalla y se refuerza en el lado cuyo límite del mapa está más cerca; se dibuja sobre el escenario y debajo del HUD, sin cubrir al jugador ni los ataques.

## Prueba de legibilidad pendiente

Validar en la ventana real del juego con un bloque de ciudad, el protagonista, dos policías, el robot y el OVNI; añadir balas comunes, el láser y la onda a la vez. La prueba debe mantener separables las trayectorias y siluetas cuando aumenta la densidad de combate.

## Hoja conceptual del protagonista

![Protagonista con hoodie y cubrebocas en ocho orientaciones](umbral-hero-directions-draft.png)

Concepto de silueta en ocho direcciones: hoodie negro con gorro, cubrebocas sencillo y pocos detalles. Es una referencia para revisar el diseño; todavía requiere limpieza y prueba a la escala real del juego antes de convertirse en un spritesheet de producción.
