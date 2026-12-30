# Migración de Umbra a Godot

## Estado

Umbra ya tiene una versión de escritorio en Godot 4.7.2, una sala de pruebas y exportación para Windows. La revisión de paridad visual principal está cerrada; los pendientes restantes de migración están en [ROADMAP.md](../ROADMAP.md). Una revisión posterior encontró una diferencia de comportamiento en la separación entre enemigos, registrada abajo. El prototipo web se conserva como referencia. Las pruebas automatizadas cubren la lógica y las métricas visuales (tamaños, anclas, recortes), pero la equivalencia pixel a pixel no está certificada. La medición de rendimiento en hardware específico queda fuera de esta migración.

### Hito 1: base de escritorio

- Proyecto Godot 4.7.2 con renderizador Compatibility.
- Ciudad de 8 × 6 cuadras, texturas y fachadas del prototipo.
- Ventana 1280 × 720, cámara top-down y movimiento WASD a 243 unidades/s.
- Colisión del jugador contra edificios y bases de farolas.
- Inicio, pausa y reanudación.

### Hito 2: movimiento y energía

- Dash con espacio: 690 unidades/s durante 0.19 s, hasta 23 unidades de energía.
- Regeneración de energía: 15 unidades/s, con las pausas existentes de 0.20 s y 0.80 s al vaciarla.
- Eco visual del jugador durante el dash y lectura de energía en el HUD.

### Hito 3: combate inicial

- Seis policías repartidos por la ciudad, con patrulla dentro de su cuadra.
- Puños con selección del blanco frontal más cercano, 1 de daño, 43 unidades de alcance, costo de 8 y enfriamiento de 0.34 s.
- El primer golpe activa la alerta; la policía cercana persigue al jugador.
- Los oficiales no dañan por contacto; sus disparos sí dañan. Se conservan los 5 puntos de vida, la invulnerabilidad de 1.1 s, la puntuación por bajas y la pantalla de derrota con reinicio.

### Hito 4: niños y rutina de Halloween

- Al iniciar, cada cuadra genera entre 1 y 3 grupos de niños (50%, 35% y 15%); cada grupo contiene 1, 2 o 3 niños (3%, 42% y 55%), alineados frente a la puerta, y conserva las variantes de monstruo. La población inicial conserva la distribución de la versión web.
- Los niños de un mismo grupo comparten el edificio siguiente y caminan juntos entre puertas. Al atacar a un niño visible, el golpe daña al objetivo y los demás niños en pantalla huyen a casa; los lejanos conservan su rutina. Se apartan del jugador y esperan si bloquea la ruta, luego entran por la puerta de su fachada y se desvanecen durante 0.48 segundos.
- Conserva los sprites de monstruo y anima su aparición; las colisiones del mapa consultan solo las cuadras vecinas para sostener la población inicial.
- Los puños pueden derrotar niños por 50 puntos y la agresión activa la alerta policial.

### Hito 5: navaja e inventario inicial

- Los niños derrotados tienen la probabilidad original de 14% de soltar una navaja; el pickup dura 30 segundos y se recoge a menos de 27 píxeles.
- La navaja conserva 2 de daño, 65 de alcance, 0.38 s de enfriamiento, costo de 8 de energía y su animación de corte.
- Se selecciona con `2` o la rueda del mouse; `1` vuelve a los puños. El HUD muestra el arma activa y el reinicio limpia el inventario.

### Hito 6: apuntado, pistola y proyectiles

- El jugador apunta con el mouse; la pistola consume una munición por disparo, causa 2 de daño y dispara a 580 unidades/s con 0.52 s de enfriamiento.
- La bala se detiene contra edificios, enemigos o los bordes del mapa. Las colisiones de edificios usan una consulta por cuadras y detectan impactos entre cuadros.
- Los policías tienen las probabilidades originales de soltar una pistola (28%) y munición (32%); se selecciona con `3` y el inventario muestra las balas restantes.

### Hito 7: población dinámica y cobertura policial

- Los niños derrotados o que vuelven a casa se reponen gradualmente hasta la meta original de `max(2, 7 - floor(bajas / 3))`, apareciendo en edificios cercanos al jugador.
- Las patrullas eliminadas se reponen; los sectores menos cubiertos se rellenan primero, según los umbrales de 1/2/3 policías por cuadra a 2,500/5,000/20,000 puntos.
- Mantiene el objetivo base de seis patrullas y sube a 24 desde 1,500 puntos antes de habilitar la cobertura por cuadra.

### Hito 8: disparos de la policía

- El oficial dispara a 255 unidades/s, con 1 de daño y enfriamiento de 1.45–1.70 s, cuando el jugador está a 52–340 unidades.
- Los proyectiles alcanzan al jugador a menos de 22 unidades, respetan la invulnerabilidad y desaparecen al chocar con edificios o salir del mapa.

### Hito 9: soldado y escopeta

- Desde 1,500 puntos, las patrullas nuevas pueden ser soldados; conserva su sprite oliva, 6 de vida, velocidad de 74 unidades/s y 600 puntos por baja.
- El soldado dispara cinco perdigones a 300 unidades/s; la escopeta del jugador dispara cinco a 500 unidades/s y consume un cartucho por disparo.
- El jugador puede recoger la escopeta y su munición, seleccionarla con `4` o la rueda, y los soldados derrotados pueden dejarla o dejar cartuchos.

### Hito 10: patrulla vehicular

- Desde 4,000 puntos, las patrullas nuevas pueden incluir el vehículo policial según la ponderación original; conserva el sprite, la rotación, 8 de vida, velocidad de 92 y 1,300 puntos por baja.
- El vehículo dispara una bala a 300 unidades/s cada 1.20–1.45 s y usa colisión de vehículo al moverse por la ciudad.
- Puede dejar pistola o escopeta y munición de ambas, con las probabilidades correspondientes a su rango.

### Hito 11: camioneta y ametralladora

- Desde 7,000 puntos, las patrullas nuevas pueden incluir la camioneta con 11 de vida, velocidad de 108 unidades/s, 2,200 puntos y su sprite original.
- La camioneta dispara a 370 unidades/s cada 0.32–0.57 s; puede dejar la ametralladora, que dispara a 610 unidades/s y consume hasta 30 balas a 0.105 s por disparo.
- Mantener el clic dispara de nuevo al terminar el enfriamiento; soltarlo o pausar detiene el fuego.

### Hito 12: bazuca y granadas

- La bazuca dispara cohetes a 420 unidades/s, con daño base 10 y explosión de radio 58. Bazuca y granadas siguen volando hasta impactar con actores, edificios o el borde del mapa; los valores 520 y 300 no limitan su vuelo.
- Las granadas avanzan a 360 unidades/s, con daño base 8 y radio 140; igual que la bazuca, siguen volando hasta impactar con actores, edificios o el borde del mapa.
- Ambas armas consumen munición, se integran al inventario y dañan en área con caída proporcional a la distancia; conservan los sprites originales de proyectil y explosión. La munición puede aparecer en drops cuando el jugador posee el arma.

### Hito 13: láser y lanzallamas del jugador

- El láser alcanza el borde del mapa en hasta 0.35 s, consume una carga al iniciar y otra cada 0.3 s, y daña cada objetivo (3 puntos) cada 0.3 s mientras se mantiene el clic.
- El lanzallamas conserva la llamarada animada; crece hasta 130 unidades en 0.12 s, consume combustible y daña 2 puntos cada 0.1 s mientras se mantiene el clic.
- Al soltar el botón o pausar, ambos ataques se detienen. Sin munición, el ataque vuelve a los puños.

### Hito 14: tanque y cohete policial

- Desde 11,000 puntos, las patrullas nuevas pueden incluir al tanque según la ponderación original; conserva 18 de vida, velocidad de 82, 4,200 puntos y su colisión y sprite.
- El tanque ataca con cohetes a 370 unidades/s, daño 2, alcance 520 y explosión de radio 58; atraviesan edificios como en el prototipo.
- El tanque puede soltar bazuca y cohetes; su contacto causa 2 puntos de daño.

### Hito 15: helicóptero

- Aparece automáticamente al llegar a 16,000 puntos; vuela hacia el jugador, se detiene a 210 unidades y evita colisiones con edificios.
- Conserva el fuselaje y rotor animado originales; dispara dos trazadoras de ametralladora y, cada tercer ciclo, fija la posición durante 1.2 s antes de lanzar un cohete explosivo. Durante esa carga muestra una mira pulsante sobre el punto fijado y reproduce el aviso de tres tonos ascendentes.
- Las trazadoras viajan a 410 unidades/s y los cohetes a 330, con daño 2 y radio de explosión 58; el helicóptero no daña por contacto. Puede dejar ametralladora y munición.

### Hito 16: soldado exotraje

- Aparece al alcanzar 24,000 puntos; conserva sus 22 puntos de vida, velocidad de 74, sprite animado y daño de contacto 2.
- Dispara una nube de llama cada 1.25–1.35 s. La llama crece durante 0.15 s hasta 130 unidades, gira hacia el jugador a un máximo de 1.6 rad/s, inflige 1 punto de daño una vez y dura 0.78 s.
- Al derrotarlo siempre deja el lanzallamas con 50 unidades de combustible; conserva además sus drops de rango.

### Hito 17: robot y rayo láser enemigo

- Aparece al llegar a 35,000 puntos después de la llegada del helicóptero. Conserva 34 puntos de vida, velocidad de 62, sprite animado y daño de contacto 2.
- A distancia de 70–900 unidades, carga el rayo durante 0.9 s; sigue al jugador a un máximo de 260 unidades/s durante los primeros 0.7 s y fija el apuntado en los últimos 0.2 s.
- El rayo atraviesa la ciudad, se extiende hasta el borde, inflige 2 puntos de daño y permanece 0.9 s (es el rayo del robot enemigo; el del jugador hace 2). El robot siempre deja el láser del jugador con 25 cargas.

### Hito 18: OVNI y ondas expansivas

- Aparece desde 50,000 puntos después de la llegada del robot. Vuela en ráfagas de 0.36–0.62 s, a 1.7× su velocidad, hacia destinos entre 170 y 410 unidades del jugador.
- Carga una onda durante 0.62 s cada 5 s. La onda expansiva enemiga se expande desde el punto de lanzamiento a 360 unidades/s (antes 430), causa 2 puntos de daño y se puede esquivar con el dash.
- Al derrotarlo deja una carga de onda y puede reaparecer 25 s después. Al recoger la carga, el jugador puede generar una onda con R; se expande a 620 unidades/s y causa 3 puntos de daño a los enemigos.

### Hito 19: tropas alienígenas y proyectiles guiados

- Al derrotar al OVNI aparecen tres tropas alienígenas en formación; conservan el sprite y el escudo verde de protección durante 1 s.
- Cada tropa tiene 6 puntos de vida, no causa daño por contacto y persigue al jugador hasta acercarse a 145 unidades. Dispara dentro de 480 unidades cada 1.1 s.
- Sus proyectiles luminosos giran hacia el jugador hasta 2.4 rad/s, avanzan a 243 unidades/s, infligen 1 punto de daño y duran 3 s. Cada baja otorga 500 puntos.

### Hito 20: espectro intangible

- Se garantiza su primera aparición al alcanzar 70,000 puntos después de que haya aparecido un OVNI. Entra dentro de la vista del jugador, mantiene al menos 0.9 s de emergencia y atraviesa edificios.
- Tiene 1 punto de vida, se mueve a 34 unidades/s, persigue hasta acercarse a 24 unidades y causa 1 punto de daño por contacto cada 1.1 s.
- Es inmune a armas normales; la onda del jugador lo elimina. Conserva el sprite espectral y el efecto de aparición del prototipo.

### Hito 21: botiquines y chalecos

- Los botiquines se guardan y se usan con Q; restauran hasta 2 corazones y no se consumen si la vida ya está completa. Su drop escala de 18% a un máximo de 48% según el rango derrotado.
- El chaleco protege de 3 impactos completos, incluso si el ataque causa más de 1 punto de daño, y conserva la invulnerabilidad de 1.1 s. Al morir se pierden las cargas restantes.
- Si ya tiene las 3 cargas, el jugador deja el chaleco en el suelo; el pickup informa una vez al acercarse y vuelve a informar después de salir de su alcance. Su drop escala de 10% hasta un máximo de 30%.
- El HUD muestra las cargas del chaleco con sus sprites y las curaciones disponibles junto a la tecla Q.

### Hito 22: dulces y frenesí

- Los dulces se guardan al recogerlos y se usan con E. Activarlos restaura la energía a 100 y concede 14 s de frenesí; no se consume otro mientras el efecto está activo y aún queda energía.
- Durante el frenesí, la regeneración sube de 15 a 40 unidades/s; caminar y hacer dash aceleran 25%, y los puños, la navaja y el dash cuestan 20% menos energía.
- Los drops conservan las reglas del prototipo: los niños tienen 80% de dejar dulce; las unidades a pie escalan de 12% a 65% según rango; los vehículos dejan uno y pueden dejar un segundo, con probabilidad de 10% a 40% desde Patrulla.
- El HUD muestra el inventario de dulces y la duración del frenesí.

### Hito 23: carga y ralentización de Ultra Instinto

- Los dulces especiales se cargan en el medidor hasta 100 puntos; cada uno añade hasta 45. Si el medidor está lleno, el objeto permanece en el suelo y el aviso se repite al volver a entrar en alcance.
- Mantener Shift consume 8 puntos/s. La carga obtenida mientras no está activo exige soltar Shift antes de poder activarlo.
- Con Ultra Instinto, enemigos, niños, proyectiles enemigos, llamas, rayos, ondas enemigas, pickups y temporizadores de progresión avanzan al 35%; el jugador conserva el control y su velocidad normal. La duración del frenesí también usa tiempo de mundo.
- Los drops especiales conservan las probabilidades del prototipo: 15% entre los dulces de niños; para vehículos, `min(30%, 15% + 2.5% × rango)`.
- El HUD muestra la carga disponible.

### Hito 24: brillo y estelas de Ultra Instinto

- Al activar Ultra Instinto aparece un resplandor violeta pulsante en los bordes de la pantalla.
- Al caminar o hacer dash aparecen siluetas completas cian, azules, violetas y magenta cada 0.07 s; permanecen hasta 1 s y se desvanecen.
- Las estelas solo cambian el dibujo del personaje y no afectan movimiento, colisiones ni daño.
- El destello de realidad está portado en el Hito 28; el autoapuntar se detalla en el Hito 25.

### Hito 25: autoapuntar

- Mantener clic derecho selecciona el enemigo válido más cercano dentro de la vista; cambia al siguiente al derrotarlo y sigue funcionando sin carga de Ultra Instinto.
- El autoapuntar orienta los ataques manuales con clic izquierdo y reduce 15% la velocidad de caminar y del dash. El jugador puede seguir moviéndose y atacando.
- Soltar clic derecho devuelve el apuntado al mouse; al pausar o terminar la partida se libera el objetivo.

### Hito 26: base de progresión y granadas de vehículos

- Los enemigos con vehículo pueden dejar granadas con la probabilidad del prototipo, `min(50%, 18% + 4% × rango)`; el pickup desbloquea el arma y entrega 2 cargas.
- Se agregaron funciones para calcular el límite activo y sortear rangos ponderados.

### Hito 27: refuerzos por puntaje

- La alerta no genera una oleada; una baja que supera el umbral llama a un refuerzo y mueve el siguiente umbral 500 puntos desde el puntaje de esa llamada.
- Los refuerzos respetan el límite activo, aparecen fuera de la vista con separación de actores y usan los rangos ponderados habilitados por puntaje.
- Las primeras apariciones de helicóptero, robot, OVNI y espectro siguen sus requisitos de progresión; el OVNI reaparece después de 25 segundos cuando una llamada posterior encuentra disponible el cupo.

### Hito 28: destello de realidad

- Al mantener Ultra Instinto, existe una probabilidad del 50% de programar un destello al azar dentro del gasto de carga actual.
- El destello dura 0.75 s y solo se activa cuando al menos el 75% de los actores de la zona central son niños y queda carga suficiente para completar el efecto. La zona central cubre el 60% del ancho y el 60% de la altura de la vista.
- Una selección aleatoria de todos los niños dentro de la vista revela como mínimo el 75% (redondeando hacia arriba) y puede incluirlos a todos; el filtro de pantalla aplica separación de color, desplazamiento de líneas, doble exposición y pulso de exposición.
- El efecto es visual, se pausa junto con la partida y no cambia colisiones, daño ni movimiento.

### Hito 29: sala de pruebas

- El menú de escritorio abre una sala sin enemigos automáticos ni progresión, también en la compilación de Windows.
- El jugador comienza con todas las armas, 99 unidades de munición, 3 cargas de chaleco, 99 consumibles y Ultra Instinto cargado.
- Se pueden generar de 1 a 8 niños o enemigos de cualquier rango cerca del jugador, reiniciar la sala y volver al menú.
- Los enemigos conservan su comportamiento y pueden derrotar al jugador; la pantalla de fin permite reintentar la sala.

### Hito 30: HUD de escritorio

- El HUD muestra vida, chaleco, energía, consumibles, carga y duración de efectos, armas desbloqueadas y munición.
- Se agregan puntaje con separador de miles, reloj de la noche y guía de controles en pantalla.

### Hito 31: audio y ajustes

- La música conserva el tema en bucle; el destello usa su efecto de sonido original y los eventos de combate, impactos, pickups y llegadas usan efectos sintetizados.
- El menú de ajustes controla música, efectos y volumen general; los valores se guardan en la configuración local del usuario.

### Hito 32: cierre de partida

- La pantalla de derrota muestra el tiempo sobrevivido y el puntaje final, y permite reintentar o volver al menú desde la partida normal o la sala de pruebas.
- El prototipo es de supervivencia sin condición de victoria; Godot conserva ese comportamiento.

### Hito 33: compilación para Windows

- Se agrega un preset x86_64 para Windows que incluye los recursos necesarios del juego en un ejecutable autocontenido.
- `export-windows.bat` genera `builds/Umbra.exe`; la carpeta de compilaciones queda fuera de Git.

### Hito 34: feedback de recursos completos

- Cuando se acerca a un chaleco o dulce especial con el recurso al máximo, el icono del chaleco o la barra de Ultra Instinto emiten dos pulsos suaves junto con el aviso textual.
- El feedback solo cambia el color, no el espacio del HUD ni las reglas del recurso.

### Hito 35: jerarquía visual del HUD

- La vida conserva cinco corazones con estados activo e inactivo; los contadores de curaciones, dulces y ondas se ocultan cuando están en cero.
- El aviso de pickup queda separado de los indicadores permanentes y la guía de controles se distribuye en dos filas como en la versión web.

### Hito 36: lanzamiento de escritorio como predeterminado

- `start-game.bat` abre la compilación nativa `builds/Umbra.exe` y muestra cómo generarla si todavía no existe.
- El prototipo web se conserva como referencia y se inicia con `start-web-prototype.bat`.

### Hito 37: medición opcional de FPS

- F3 u O muestra y oculta un contador de FPS para evaluar el rendimiento en equipos de prueba; permanece oculto durante el juego normal.
- La lectura se actualiza cuatro veces por segundo y no cambia las reglas ni el renderizado del juego cuando está oculta.

### Hito 38: ajustes de paridad visual y controles

- La dirección visual del jugador sigue el movimiento de teclado; el mouse conserva su función independiente de apuntado y aparece una mira propia de 30 × 30 unidades. Al autoapuntar, la mira se mueve al enemigo seleccionado y vuelve al mouse al soltar clic derecho.
- Las esquinas redondeadas usan las cuatro regiones del mismo atlas y las mismas coordenadas que el prototipo web; los tramos rectos se recortan solo para unir sus extremos con las curvas.
- Se muestran farolas con su sprite, se aclara el mundo sin cambiar luces individuales y se recupera el brillo animado del frenesí.
- El HUD muestra corazones y chalecos ampliados, la barra de energía inmediatamente debajo y los iconos de consumibles después de ella; las barras de frenesí y Ultra Instinto están centradas arriba.
- `P` y `Escape` alternan pausa. El menú de pausa permite reiniciar la partida y conserva si estaba activo el modo normal o la sala de pruebas.
- El menú de inicio usa el nombre **Umbra**, omite subtítulo y textos de controles, y conserva el acceso a la sala de pruebas en el ejecutable de escritorio.

### Hito 39: cierre de paridad visual

- **Pantalla completa:** el proyecto ya no usa franjas negras: sin escalado fijo, el área visible crece con la ventana igual que en la versión web (zoom 1.7). La ventana mínima es 1280 × 720; desde 1080p la interfaz y el mundo se escalan por pasos de 0.25 para que 4K no muestre un área desproporcionada. Desde el Hito 49, por debajo de 1080p la escala baja con suavidad (raíz cuadrada de la proporción, en pasos de 0.05, mínimo 0.7): 1600 × 900 usa 0.9 y 1280 × 720 usa 0.8 (antes 0.75 y 0.5). F11 alterna pantalla completa.
- **Fondo exterior:** la cámara puede asomarse un cuarto de la vista fuera del mapa (hasta 640 unidades). Fuera del mapa el piso usa el adoquín de piedra de la primera versión (`night-paving-tile.webp`, a 150 unidades por tile para verse como los 256 px de la primera versión, que no tenía zoom); las calles terminales de los bordes derecho e inferior (dentro del mapa) usan el mismo asfalto y capa translúcida que las calles interiores y, desde el Hito 48, ya no hay otra calle exterior después del límite; se marca el límite con una línea de reflectores; las banquetas que quedaban fuera del mapa ya no se dibujan. Se añadió también el tinte oliva de las cuadras. El dibujo de texturas repetidas escala cada imagen completa al tamaño de su tile, incluidas las losas de banqueta, el atlas de esquinas y el adoquín exterior; al recortar los bordes visibles conserva la proporción de la textura. En los cruces, las franjas de asfalto se dividen para que la transparencia del tinte se aplique una sola vez y el centro conserve el mismo color que el resto de la calle.
- **Profundidad de casas:** la fachada tapa a los actores terrestres cuando sus pies entran 10 unidades en la franja del tejado, hasta la colisión; el umbral coincide con la web. El movimiento de los peatones conserva el margen de colisión que los mantiene fuera de las fachadas y los postes.
- **Soldado y sprites:** soldado, vehículos, jugador y niños usan las anclas y tamaños del renderizador web (centro vertical −2, sombras centradas en y = 8, tanque de 77 × 93, sin balanceo del robot). Todos los actores muestran la barra de vida del prototipo (31 unidades para peatones) incluso con vida completa.
- **Proyectiles y efectos:** los recortes del atlas de combate usaban bordes del web como posición y tamaño y mostraban una zona casi vacía de la celda; ahora se convierten correctamente. Los disparos enemigos usan sus propios sprites sin teñir, el cuchillo usa su recorte y el golpe de puños dibuja el arco de tres trazos del prototipo. La explosión se ajusta a su radio.
- **Pickups y colisiones:** los pickups se dibujaban desde su esquina superior izquierda y quedaban a unos 27 píxeles del punto donde se recogen; ahora se centran en ese punto, con 42 × 34 (armas y munición) o 34 × 34 (resto) y los iconos de munición de láser y lanzallamas. Los radios de colisión y de daño coinciden con los del prototipo.
- **Golpes y navaja:** puños y navaja dan un golpe por clic en web y Godot; el tajo de la navaja en Godot se dibuja 1.8 veces más grande y 26 unidades por delante del jugador.
- **HUD más grande y legible:** todo el HUD de partida (vida, energía, consumibles, armas, puntaje, reloj, guía y panel de la sala de pruebas) se dibuja 1.25 veces más grande. Solo se muestran los chalecos que se tienen, el icono del botiquín sale del atlas de pickups como en la web (antes salía otro sprite) y el icono de ondas expansivas se dibuja con sus arcos.
- **HUD izquierdo:** corazones, energía, consumibles y armas suben 28 píxeles sin solaparse entre sí ni con la guía de controles.
- **Estelas de Ultra Instinto:** se dibujan con un sombreador de silueta luminosa. Desde el Hito 49 el sombreador parte del tinte puro (color de vértice) y no del sprite oscuro del héroe, que las dejaba apagadas; la opacidad inicial es 28 %, igual que la versión web (antes 62 %, luego 45 %, que seguían siendo excesivas), con brillo base 0.45 y ganancia de luminancia 1.6. Duración (1 s) e intervalo (0.07 s) ya coincidían con la web.
- **Población al inicio:** la pantalla de título muestra seis niños cerca del jugador, como la web; al empezar, ese grupo se reemplaza por niños distribuidos por las 48 cuadras con la misma probabilidad por grupo y tamaño. Los indicadores de borde agrupan niños y enemigos fuera de cámara como en la web.

### Hito 40: récords

- Las partidas normales guardan las **5 mejores** (puntaje, tiempo y bajas) en `user://umbral-records.cfg`, independiente de los ajustes. Se ordenan por puntaje y, a igualdad, por tiempo resistido; una partida sin puntos no entra.
- La pantalla de derrota muestra **MEJORES PARTIDAS** (es el único lugar donde se ve la lista: el menú principal no la muestra ni tiene botón de récords); la derrota marca la partida recién terminada con `▶` y avisa **¡NUEVO RÉCORD!** o **Récord n.º N**. La sala de pruebas no registra récords.
- Implementación en `scripts/records.gd`; sin pantalla (pruebas) usa una ruta vacía para no tocar los récords reales.

### Hito 41: selector e indicador de armas

- La rueda del mouse y las teclas `1`–`9` excluyen las armas de fuego sin munición; puños y navaja siempre están disponibles. Desde el Hito 48 el panel sigue mostrando las armas vacías (nombre atenuado, munición en rojo), solo que no se pueden elegir.
- Al recoger un arma o munición, su fila parpadea 2.2 s, también cuando el arma vuelve al selector tras haberse quedado vacía. Desde el Hito 51 ya no se muestran los textos **¡NUEVA!** ni **+N**.

### Hito 42: aprendizaje y claridad de interfaz

- Indicaciones contextuales breves (6 s, máximo 3 en cola) aparecen sobre la guía de controles la primera vez que surge una mecánica: dash, autoapuntado, cambio de arma, dulce, botiquín, chaleco, Ultra Instinto, onda expansiva, arma sin munición y energía agotada. Usar la mecánica antes de que aparezca el aviso la da por aprendida. Las indicaciones vistas se guardan en los ajustes; se pueden desactivar o reiniciar en **CONTROLES**. La sala de pruebas no las muestra.
- La guía permanente de controles queda en una línea: mover, atacar, autoapuntar, dash y pausa, con las teclas vigentes. El resto se enseña de forma contextual.
- Nombres más claros: **Botiquín** (antes «curación»), **Resplandor de Ultra Instinto**, **Resplandor de Frenesí**, **Hojas de otoño**, **Salpicaduras de sangre**; las descripciones del HUD incluyen la tecla.

### Hito 43: configuración de teclas

- En **AJUSTES → CONTROLES** se reasignan mover (cuatro direcciones), dash, dulce, curarse, onda expansiva, Ultra Instinto y pausa. Si la tecla elegida la usa otra acción, ambas intercambian teclas. Están reservadas `Esc`, `Enter`, `F3`, `O`, `F11` y `1`–`9`. **RESTABLECER TECLAS** vuelve a las predeterminadas.
- Se guardan en la sección `controls` del archivo de ajustes; un archivo antiguo, dañado o con teclas repetidas vuelve a las predeterminadas.

### Hito 44: explosión con partículas

- La explosión dibuja **22 partículas** como el prototipo web (velocidad 30–180, vida 0.3–0.6 s, sprite pequeño de 8 × 8 mientras les queda más de 0.42 s y grande de 16 × 16 después, opacidad `min(1, vida × 3)`). Avanzan en tiempo de mundo, así que Ultra Instinto las ralentiza. El ajuste **Explosiones con partículas** (activo por defecto) puede devolver el sprite expandido anterior.

### Hito 45: aura de Frenesí en el jugador

- Mientras dura el Frenesí, el jugador muestra un halo ámbar pulsante bajo los pies, siete chispas de azúcar que suben y un leve tinte cálido. Es independiente del resplandor de pantalla; el ajuste **Aura de Frenesí en el jugador** controla su visibilidad y el aura conserva su opacidad original.

### Hito 46: niebla de los bordes (retirada)

- La niebla gris que aparecía al acercarse a los límites del mapa y su ajuste **Niebla de los bordes** se retiraron. Los demás efectos visuales conservan su comportamiento; los paneles translúcidos del HUD mantienen su apariencia original.

### Hito 47: pickup de onda alineado y resplandor en pausa

- El pickup de carga de onda se compara con el prototipo. En la web los arcos se dibujaban en (17, 17) respecto al punto de recogida, mientras el resto de pickups se centra en él; era un resto del dibujo desde la esquina superior izquierda. La web ahora centra el icono en (0, 0) (`WAVE_CHARGE_ICON` en `js/renderer.js`) y Godot, que ya estaba centrado desde el Hito 39, lo mantiene.
- Godot añade el resplandor lila del prototipo (`shadowBlur` 9) con arcos translúcidos más anchos tras los arcos nítidos, y la opacidad deja de pulsar para coincidir con la web.
- Se restaura el comportamiento del resplandor de Ultra Instinto: permanece visible mientras la partida está en pausa, como el resto de la escena congelada. La prueba `godot_focus_visual_test` pedía lo contrario y se corrigió para describir este comportamiento.

### Hito 48: bordes, armas vacías, onda expansiva, golpe y HUD

- **Bordes inferior y derecho:** el límite del mapa termina en la calle terminal y después solo hay piso, igual que arriba e izquierda. Se elimina la calle exterior que se dibujaba después del límite y producía dos calles juntas (`exterior_street_rects` y su borde); el asfalto cubre solo el mapa.
- **Armas sin munición:** permanecen en el panel de armas (nombre atenuado y munición en rojo); solo dejan de poder elegirse con la rueda o los números.
- **Onda expansiva:** «onda OVNI» pasa a llamarse «onda expansiva» en el juego, los ajustes, las indicaciones y la documentación.
- **Velocidad:** la onda que lanza el OVNI se expande a 360 unidades/s (antes 430); la del jugador sigue en 620. La constante es `UFO_WAVE_SPEED` (Godot y web).
- **Golpe de puños:** el arco usa la misma curva de tres capas y barrido que `drawPunchArc` de la web.
- **HUD:** pasa de escala 1.0 a 1.15 (1.3 desde el Hito 49) y el panel de armas se estrecha (226 en lugar de 262) para acercar el nombre del arma y su munición.

### Hito 49: menú como la web, récords en botón, HUD y estelas

- **Menú inicial:** título `UMBRA` en Arial espaciado (112 px, `#ede3d0`) y botones de 320 × 58 con esquinas rectas y los colores de `.start-button` (principal) y `.menu-button` (secundario) de la web; separación de 14 px; foco con contorno separado 3 px; fondo con degradado radial (`shaders/menu_backdrop.gdshader`). Pausa y derrota usan los mismos botones, con título de 70 px y velo plano. El botón principal dice **COMENZAR**, como la web.
- **Récords:** el menú inicial ya no muestra la lista. Se probó un botón **RÉCORDS** con su propia pantalla, pero se retiró: los récords solo se ven al morir.
- **HUD:** escala 1.3 (antes 1.15).
- **Ventana:** menos reducción por debajo de 1080p (ver Pantalla completa).
- **Texto del HUD nítido:** la escala 1.3 del HUD estiraba el texto ya rasterizado y lo dejaba borroso incluso al 100 % de resolución. Ahora el HUD usa una fuente de sistema (Arial, como la web) con sobremuestreo igual a los píxeles reales por unidad del HUD (`hud_font_oversampling`), de modo que los glifos se rasterizan a su tamaño final.
- **Panel de armas más angosto:** ancho mínimo 190 (antes 226), separación de columnas 5, columna del atajo 16 y de avisos 40; con todas las armas mide 229 (antes 248).
- **Paneles más transparentes:** los paneles del HUD (armas, puntos) usan el fondo de la web `#1117254d` (30 % de opacidad; antes 78 %) y su borde superior `#d9c49a25`. Para conservar la legibilidad, el texto del HUD lleva una sombra negra desplazada 2 px (como `text-shadow: 0 2px 8px #000`, sin desenfoque). Las indicaciones contextuales conservan más fondo (`#11172580`).
- **HUD más cercano a la web:** los paneles del HUD (vitales, armas y puntos) desenfocan lo que tienen detrás con `shaders/hud_blur.gdshader`, equivalente al `backdrop-filter: blur(4px)` de la web; es lo que hace que el texto se distinga sobre el mapa. Corazones, chalecos, barra de energía y recursos van ahora dentro de un panel de vitales propio (`vitals_panel`, 240 de ancho, 8 px por encima del panel de armas). La barra de energía usa pista `#252b39`, 5 px de alto y extremos rectos. Los títulos "ARMAS" y "PUNTOS" usan el estilo `.eyebrow` (14 px, letras espaciadas, `#f0ece2`) y cada atajo de arma va en una caja de 22 px con borde `#ffffff55` (la del arma elegida, `#c79657` con texto `#f5d393`). No se copió el degradado de 135° del fondo ni la sombra de caja; el desenfoque es una aproximación de 9 muestras.
- **Viñeta (bordes oscuros):** la web oscurece los bordes con `.shade` (`radial-gradient(ellipse at center, transparent 47%, #070912c7 100%)`), y por eso el pasto y el HUD se distinguen mejor. Godot no tenía ese efecto. Ahora `shaders/vignette.gdshader` lo reproduce en un `ColorRect` a pantalla completa (`Vignette`) por debajo de la niebla y del HUD; los paneles desenfocan el mundo ya oscurecido. Tiene su propio ajuste persistente `vignette` ("Bordes oscuros (viñeta)", activo por defecto) en la sección de efectos visuales.
- **Frenesí (antes «Subidón»):** el efecto del dulce se llama ahora **Frenesí** en el juego, los ajustes, las indicaciones, la web y los documentos. Las claves guardadas (`boost_glow`, `boost_aura`) no cambian, así que los ajustes antiguos siguen funcionando.
- **Indicadores centrales:** Frenesí y Ultra Instinto son ahora paneles de 250 px arriba al centro, con fondo desenfocado, título espaciado y una barra de 5 px (la de Frenesí redondeada). Solo muestran su título: se quitó de Godot y de la web el porcentaje de Ultra Instinto y sus textos de estado («RECOGE DULCE ESPECIAL», «MANTÉN SHIFT», «ULTRA INSTINTO ACTIVO»). Con Ultra Instinto activo el título y la barra pasan a lila claro.
- **Vibración de recurso lleno:** al intentar recoger un chaleco o un dulce especial con el medidor lleno, los chalecos y el panel de Ultra Instinto vibran 0.48 s con los fotogramas de `full-resource-shake` de la web, con una amplitud 3 veces mayor (2.1 px y 1.5°) para que se note con el HUD escalado. El pulso de color anterior se conserva.
- **Pausa y derrota:** la pausa muestra «NOCHE EN PAUSA» en ámbar, «Pulsa ESC o P para continuar» (con la tecla de pausa vigente) y el velo `rgba(12, 15, 22, .16)`. La derrota usa el degradado radial rojizo de la web y el recuadro «PUNTAJE FINAL» con líneas ámbar y cifra de 40 px.
- **Ajustes, sala de pruebas, controles y reloj:** los ajustes y la sala de pruebas tienen borde ámbar `#74634d` y fondo translúcido con desenfoque; la sala añade «HERRAMIENTA DE DESARROLLO» y su descripción. La barra inferior de controles muestra las teclas en ámbar sobre un degradado oscuro, y el reloj mide 18 px con letras espaciadas. No se copiaron el degradado de 135° de los paneles ni su sombra de caja.
- **Corazones como la web:** los corazones del HUD ya no son el carácter `♥`; se dibujan con la misma construcción que `.heart` (cuadrado de 13 px girado 45° y dos círculos de 13 px, `HeartIcon` en `scripts/main.gd`), en rojo `#a64b50` o gris `#44434a` cuando se pierden.
- **Chalecos más juntos:** los iconos de chaleco del HUD van en su propio contenedor con separación −7 (antes +3 en la fila de vida), de modo que casi se tocan sin taparse.
- **Sangre más notoria:** 18 partículas (antes 12), radios 2.2–4.6 (antes 1.5–3.5), velocidad 30–110 y duración 0.5 s (antes 0.38 s), más una mancha breve en el punto del impacto.
- **Estelas de Ultra Instinto:** más brillo (ver Estelas de Ultra Instinto). Además se corrige un defecto: al volver al menú tras una derrota el fondo conservaba el tinte rojo.

### Hito 50: bordes, apariciones, niños atascados, drops y glitch

- **Borde del mapa:** la colisión contra el borde usa los pies (círculo de 5 unidades, 12 por debajo del centro) en lugar del centro del sprite; antes el jugador, los niños y los policías podían salirse por abajo. La cuadrícula de navegación de los niños marca como sólidas las celdas cuyos pies quedarían fuera, y los enemigos aéreos y el espectro se mantienen dentro del mapa (`move_enemy_with_collision`).
- **Apariciones fuera de la vista:** las patrullas iniciales y de reposición, y los niños nuevos, se descartan si su punto cae dentro de la vista de la cámara más 24 unidades (`camera_view_rect()`, `position_is_inside_view()`). Antes solo se exigía una distancia mínima de 520 unidades, un círculo que cabe en gran parte dentro del rectángulo visible.
- **Niños amontonados:** el niño amontonado ya no pierde su turno de espera en casa, cuenta como llegado a 30 unidades de su puerta si otro la ocupa y retoma su rutina si no puede separarse; si pasa 1 s sin alejarse 8 unidades de un punto, atraviesa a los demás niños 1.5 s (dos niños cara a cara en un pasillo se bloqueaban en vaivén). El bug era que la rama de separación evitaba que llegaran, esperaran o salieran.
- **Drops de armas de policías:** la probabilidad sube 10 puntos por cada arma que no cae (`weapon_drop_chance`), garantizada tras 8 fallos.
- **Glitch:** atenuación de −30 dB (antes −24), probabilidad de aparición según los niños del centro y reparto de revelados hasta todos los niños, favoreciendo más niños afectados.
- **Daño de armas:** lanzallamas 2 por impacto (20 por segundo) y láser 3 por impacto (10 por segundo).

### Hito 51: espectros opacos, HUD en la derrota, casas ocupadas y pity de armas

- **Espectros:** se dibujan opacos (`specter_alpha` devuelve 1.0; antes entre 12% y 60%); la onda de emergencia se mantiene. Su peso de selección sube de 0.2 a 0.4.
- **Pantalla de derrota:** el HUD de juego (armas, vida, puntaje, reloj) ya no se oculta; solo desaparece la mira. Los corazones se refrescan para mostrar la vida final.
- **Panel de armas:** se elimina la columna de textos a la derecha (**¡NUEVA!**, **+N**); la fila solo parpadea.
- **Niños y casas ocupadas:** un niño o grupo que llega a menos de 140 unidades de una casa donde espera otro niño ajeno busca la casa libre más cercana; si no hay, sigue a la ocupada. El contador de espera del grupo corre aunque su líder esté amontonado (`_tick_group_wait`).
- **Pity de armas:** el empuje de 10 puntos por fallo solo cuenta mientras el jugador no tiene ningún arma de fuego (`player_has_firearm`, `weapon_drop_pity`); con una arma de fuego el contador no avanza.
- **Glitch:** se corrige la cifra del promedio de niños revelados (cerca de 83%–89%, no tres cuartas partes).

### Hito 52: revisión de puertas ocupadas y destello de realidad

- Si un niño o grupo se acerca a una puerta ocupada, vuelve a buscar otra casa libre, incluso más lejos. Si todas están ocupadas, sigue caminando hacia otra puerta y vuelve a comprobar al acercarse; no espera en una casa ocupada. Los spawns nuevos excluyen puertas donde ya espera otro niño.
- El umbral del destello conserva su programación original del 50% y el sonido queda atenuado a -30 dB. Se conserva la condición de que el 75% de los actores de la zona central sean niños; cuando se activa, revela como mínimo al 75% de todos los niños dentro de la vista y puede revelar más.
- Si no hay armas elegibles en el inventario para los drops de munición, el enemigo entrega un arma con su carga inicial en vez de munición para un arma que todavía no se posee.
- Se retiró la corrección temporal para niños atascados por empujones; ese comportamiento vuelve a quedar pendiente en `ROADMAP.md`.

### Revisión posterior: colisiones entre enemigos

- Los enemigos evitan superponerse con otros de su grupo de movimiento: terrestres con terrestres y aéreos con aéreos. La separación usa el radio de cada actor e incluye policías, vehículos, tropas alienígenas, espectros y niños; los dos grupos no se bloquean entre sí.
- El movimiento conserva las colisiones terrestres con edificios y farolas. Los enemigos aéreos y los espectros siguen atravesando el entorno como antes.

### Hito 53: población inicial y combate

- **Niños al inicio:** cada cuadra genera al menos dos grupos; el primero de la primera cuadra tiene tres niños. La diferencia frente a la distribución de la web es intencional.
- **Glitch:** dura 2 s y muestra los disfraces durante 1.4 s, con transiciones al entrar y salir. Hay una sola tirada del 50% por cada 100 puntos de carga consumidos; si la supera, el punto de activación se elige dentro del tramo que deja carga para completar el efecto. Al cruzarlo, Ultra Instinto debe seguir activo y la zona central debe tener al menos un actor, con 75% o más de sus actores como niños. Revela al menos 75% de los niños visibles elegidos por el efecto. El sonido del glitch se atenúa a −50 dB.
- **Farolas:** ya no tienen hitbox; jugador, peatones y vehículos las atraviesan. La navegación de niños también las ignora.
- **Armas y vehículos:** la llamarada del jugador aparece con alcance completo y puede dañar desde el primer frame. Las granadas y bazucas del jugador, y los cohetes explosivos enemigos, siguen volando al superar su alcance; explotan al tocar actores, edificios o el borde del mapa. El empuje de los ataques del jugador ya no cambia el giro de los vehículos.
- **Diferencias esperadas respecto a la versión web:** cantidad inicial de niños y ausencia de colisión con farolas; estos cambios solo se implementan en Godot.

### Revisión posterior: lectura del dash y del daño

- El dash normal dibuja tres siluetas tras el jugador, con opacidades de 24%, 37% y 50%.
- Al recibir daño, el sprite parpadea con un ciclo de 0.3 s durante la invulnerabilidad de 1.1 s. El selector persistente **Avisos de daño al jugador** en **EFECTOS VISUALES** ofrece tres niveles para los avisos adicionales: **Apagados** oculta el pulso rojo de los bordes, el pulso de corazones o chalecos y la sacudida; **Reducidos** mantiene los pulsos al 45 % y quita la sacudida; **Normales** muestra los pulsos completos y la sacudida leve. El parpadeo del sprite se mantiene incluso con los avisos apagados. **Reducir brillos y transparencias** ya no modifica los efectos de daño.

### Validación ejecutada hasta ahora

- Las 58 pruebas de Godot y las 124 pruebas del prototipo web pasan (las pruebas sin pantalla no leen ni escriben los ajustes ni los récords reales del jugador); también pasan la importación del proyecto y las pruebas del lanzador de escritorio. Esto no certifica paridad visual completa.
- El preset `Windows Desktop` genera `builds/Umbra.exe`. La revisión visual se hizo con capturas a 1280 × 720 de la partida, la sala de pruebas y todas las familias de enemigos; `builds/Umbra.exe` se regeneró tras la revisión de colisiones entre enemigos sin errores, pero no se abrió a mano.

### Medición de rendimiento posterior a la migración

Este procedimiento no es un criterio de término de la migración.

Los niños siguen caminando en toda la ciudad. Las áreas de colisión gestionan el contacto entre ellos y aplican un impulso de 4 unidades para que sigan caminando. La cuadrícula compartida marca las celdas que pueden contener obstáculos. Para elegir un recorrido directo se conservan las comprobaciones de colisión cada 8 unidades y se omiten los tramos que no pueden tocar obstáculos.

Los ajustes permiten ocultar los indicadores fuera de cámara y activar por separado el resplandor de Ultra Instinto, el resplandor y el aura de Frenesí, el destello de realidad, las hojas de otoño, los bordes oscuros (viñeta), la sangre y las explosiones con partículas. El brillo de las farolas tiene un control independiente de 0 % a 100 %; su tamaño se mantiene en 164 × 164. El aura de Frenesí conserva su opacidad original. Los niveles de los avisos de daño se configuran por separado. También se puede elegir la escala de resolución (100 %, 75 % o 50 %) y limitar los FPS (sin límite, 30, 60, 90, 120 o 144). Estas opciones se guardan en el archivo de ajustes. El indicador de FPS se dibuja por encima del panel de la sala de pruebas. La escala menor renderiza la vista 2D mediante el modo Viewport y la amplía a la ventana; la cámara reduce su zoom en la misma proporción para conservar el área visible del juego. El HUD conserva su tamaño en pantalla, mientras que los menús se escalan según el tamaño de la ventana para mantener una proporción similar en ventana y pantalla completa.

La ciudad dibuja los sectores de 640 × 640 unidades que tocan el área visible más un margen de 128 unidades. Actualiza el conjunto cuando cambia la cobertura de la cámara. Jardines, farolas, fachadas y aceras fuera de los sectores cubiertos quedan fuera del dibujo.

Los indicadores agrupan actores sin etiquetas numéricas ni sombras. Las colisiones, los proyectiles y las explosiones consultan una cuadrícula espacial de actores. Las áreas de colisión estáticas de casas y farolas se calculan al crear la ciudad. Solo se comprueba la oclusión de los techos que intersectan la vista.

Los niños que siguen su rutina y las patrullas sin alerta se actualizan cada cinco pasos de física cuando están a más de 320 unidades del borde de la vista. Cada actor acumula el tiempo transcurrido y tiene asignado uno de los cinco turnos. Al acercarse a la vista retoma la frecuencia normal.

1. Ejecutar `builds/Umbra.exe` a su resolución predeterminada de 1280 × 720, iniciar una partida normal y pulsar F3 u O.
2. Tras 15 segundos de juego, anotar los FPS del HUD y el porcentaje de **3D** en Administrador de tareas → Rendimiento → GPU.
3. Repetir la lectura durante un combate con más enemigos, después de unos minutos de partida.

Registrar también el nombre de la GPU que muestra Windows. La lectura del menú no sustituye la medición durante la partida.

## Equivalencias de la implementación

| Prototipo web | Proyecto Godot |
| --- | --- |
| `js/world.js` | `scripts/city_world.gd` |
| Movimiento y cámara en `js/main.js` | `scripts/player.gd`, `scenes/main.tscn` |
| Dash y energía de `js/game.js` | `scripts/player.gd`, `scripts/main.gd` |
| Primer combate y policía de `js/game.js` | `scripts/player.gd`, `scripts/police.gd`, `scripts/main.gd` |
| Niños y rutina de casas de `js/game.js` | `scripts/trick_or_treater.gd`, `scripts/main.gd` |
| Navaja, pistola y pickups de `js/game.js` | `scripts/player.gd`, `scripts/weapon_pickup.gd`, `scripts/player_projectile.gd`, `scripts/main.gd` |
| Armas explosivas y efectos de `js/game.js` | `scripts/player_projectile.gd`, `scripts/explosion_effect.gd`, `scripts/main.gd` |
| Láser y lanzallamas sostenidos | `scripts/player_laser.gd`, `scripts/player_flame.gd`, `scripts/main.gd` |
| Tanque y cohetes policiales | `scripts/police.gd`, `scripts/enemy_projectile.gd`, `scripts/main.gd` |
| Llegada y vuelo del helicóptero | `scripts/police.gd`, `scripts/main.gd`, `assets/sprites/helicopter-body-sheet.webp` |
| Soldado exotraje y nube de llama | `scripts/police.gd`, `scripts/enemy_flame.gd`, `scripts/main.gd`, `assets/sprites/exosuit-walk-sheet.webp` |
| Robot y rayo enemigo | `scripts/police.gd`, `scripts/enemy_laser.gd`, `scripts/main.gd`, `assets/sprites/robot-walk-sheet.webp` |
| OVNI, ondas y carga activable | `scripts/police.gd`, `scripts/ufo_wave.gd`, `scripts/weapon_pickup.gd`, `scripts/main.gd` |
| Tropas alienígenas y proyectiles guiados | `scripts/police.gd`, `scripts/alien_bolt.gd`, `scripts/main.gd` |
| Espectro y onda que lo elimina | `scripts/police.gd`, `scripts/ufo_wave.gd`, `scripts/main.gd` |
| Inicio y pausa de `js/main.js` | `scripts/main.gd` |
| `assets/sprites/` | Reutilizados desde el proyecto raíz |

En Godot, actores y objetos que cruzan una casa se ordenan detrás de su fachada mientras su profundidad visual siga dentro del techo. La versión web conserva su orden de dibujo existente, por lo que esta diferencia es esperada.

Una tropa alienígena por cada OVNI deja un camuflaje de un uso, con un cristal celeste dibujado por código y distinto de la jeringa. El HUD muestra las cargas disponibles y, durante el efecto, una barra con el tiempo restante. Se activa con F, dura 8 s y oculta al jugador de los enemigos; un aro gris tenue y fijo de radio 27 lo identifica mientras está oculto. Atacar durante el efecto hace que los enemigos disparen durante 2.4 s al punto del ataque. Los policías mantienen sus rutas de patrulla; tropas y refuerzos sin ruta deambulan cerca de donde quedaron mientras no detectan al jugador. Esta mecánica solo está implementada en Godot; la diferencia respecto a la versión web es esperada.

## Validación

Ejecutar `godot --headless --path . --editor --quit` para importar recursos y comprobar scripts; correr cada prueba con `godot --headless --path . --script res://tests/<nombre>.gd` para todos los archivos `tests/godot_*_test.gd`. Abrir el proyecto de escritorio con `godot --path .` y compilar Windows con `export-windows.bat`.
