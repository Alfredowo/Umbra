# Umbral — documento de diseño del juego

**Estado:** prototipo jugable para navegador.  
**Última revisión de cifras:** 4 de diciembre de 2026.  
**Destino previsto:** migrar el diseño a Godot y preparar una versión ejecutable para PC y Steam.

Este documento conserva la intención del juego y describe las reglas y cifras que existen actualmente en el código. Los valores de balance son parámetros del prototipo, no valores finales. Si este documento y la implementación difieren, revisar el código y actualizar aquí la decisión acordada.

## Concepto

Juego de acción y supervivencia en una ciudad durante Halloween. El jugador recorre calles en vista top-down, combate con armas que va encontrando y administra vida, energía, munición, curaciones y dulces. Atacar a alguien alerta a la policía; el puntaje hace que aparezcan unidades de mayor rango y vehículos más resistentes.

La presentación busca una identidad propia con gráficos minimalistas y lectura clara de personajes y recursos. Como referencias de tono o presentación se han mencionado *Hollow Knight*, *Celeste*, *Undertale*, *Stardew Valley* y *Blasphemous*; no se pretende copiar sus personajes, arte ni sistemas.

## Historia y tono

La historia ocurre en Halloween. El protagonista vive con esquizofrenia y percibe a los niños disfrazados que salen a pedir dulces como monstruos reales. Los ataca; los niños huyen y las agresiones atraen a la policía. Si los agentes alcanzan al protagonista, termina la partida.

La jugabilidad trata a esos personajes como niños: salen de casas, llevan disfraces, pueden huir y dejar dulces. La diferencia entre lo que el protagonista cree ver y lo que ocurre en las calles sostiene el conflicto narrativo.

## Alcance

### Prototipo actual

- Juego local de un jugador, ejecutado en navegador con Canvas y módulos JavaScript separados.
- Ciudad top-down con cámara que sigue al protagonista, edificios, calles, casas, árboles y autos.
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

## Controles actuales

| Acción | Control |
| --- | --- |
| Moverse | W, A, S, D; diagonales combinando teclas |
| Apuntar | Posición del mouse |
| Atacar / disparar | Mantener clic izquierdo; apunta en la dirección del mouse |
| Dash | Espacio; usa la última dirección de movimiento |
| Consumir dulce | E |
| Cambiar arma | Rueda del mouse o teclas 1–4 |
| Curarse | Q |
| Pausar | Escape |

La velocidad diagonal se normaliza para que no supere la velocidad cardinal. El mouse sirve para apuntar independientemente del movimiento. Mantener clic permite repetir ataques al terminar cada enfriamiento.

## Mapa y cámara

- Tamaño nominal: **4,200 × 3,200 unidades**.
- Cuadra: **520 × 520 unidades**.
- Ancho de calle: **132 unidades**.
- Generación actual: **8 columnas × 6 filas = 48 cuadras**; cada cuadra crea dos edificios, tres árboles y dos autos: **96 edificios, 144 árboles y 96 autos**.
- Los edificios miden **132 × 120** o **132 × 112 unidades**. Los árboles usan radio **25** o **23/24** según su ubicación; los autos miden **48 × 25**.
- Los límites transitables se calculan con `streetEnd(size) = max(size, floor((size - 1) / 520) * 520 + 132)`. En la configuración actual dan **4,292 × 3,252 unidades**.
- Las colisiones consideran edificios, árboles y autos. El personaje usa radio **13 unidades**; los límites laterales efectivos del protagonista usan márgenes **9 × 13**.
- Al iniciar, se puebla cada cuadra visible con tres niños, usando casas transitables. Una casa cuenta como visible si su salida queda dentro de la mitad del viewport más **40 unidades** en cada eje. Si no hay casas visibles válidas, se usa un grupo de respaldo de ocho niños.
- La policía aparece fuera del rectángulo visible: a **100 unidades** más allá de uno de los cuatro lados, con la otra coordenada aleatoria dentro del ancho o alto visible. El algoritmo intenta hasta **100** posiciones válidas y evita edificios, árboles y autos. La policía se desplaza hacia el jugador. No aparece antes de que una agresión conecte.
- Para ubicar salidas de nuevos niños, se prefieren casas entre **150 y 720 unidades** del jugador; si no hay candidatas válidas, se elige entre las casas del mapa.

## Jugador y recursos

Al comenzar una partida, el jugador aparece en `(MAP.width / 2, MAP.height / 2)`, es decir, **(2,100; 1,600)** unidades; tiene **5/5 de vida**, **100/100 de energía**, **0 puntos**, **0 dulces**, **0 curaciones**, **0 munición** y solo los puños.

### Vida

- Vida inicial y máxima: **5 unidades**, presentadas como corazones.
- Los golpes reducen la vida; una vez recibido daño, el jugador obtiene **1.1 s** de invulnerabilidad.
- La partida termina al llegar a **0** de vida. La ficción y la pantalla final lo presentan como que la policía alcanzó al protagonista.
- Un botiquín guardado restaura hasta **2 unidades**. La curación real es `min(2, vida máxima - vida actual)`, así que no puede superar cinco corazones.
- Los botiquines se acumulan y solo se consumen al pulsar Q cuando falta vida.
- Policía y proyectiles hacen normalmente **1** de daño; camioneta hace **2** por proyectil y tanque **2** por contacto y por proyectil. Vehículos policiales usan radio de colisión **21**; tanque, **27**; agentes a pie, **12**. La comprobación de contacto del jugador se hace a menos de **52 unidades**.

### Energía

- Energía inicial y máxima: **100**.
- Después de gastar energía, espera **0.55 s**; luego regenera **12 unidades por segundo**, limitada a 100.
- Fórmula de regeneración cuando terminó la espera: `E_nueva = min(100, E_actual + 12 × Δt)`.
- Usar un dulce añade **55** de energía, limitada también a 100, y deja **0.2 s** antes de la regeneración automática.
- Los disparos consumen munición, no energía. Un arma de disparo sin munición usa el golpe de puños, que sí cuesta energía.

### Dulces e Instinto

- El dulce se añade al inventario al tocarlo; se activa manualmente con E.
- Duración: **14 s**. No se puede activar otro dulce mientras el efecto sigue activo.
- Velocidad normal: **184 unidades/s**. Dash normal: **690 unidades/s**. Durante Instinto ambos se multiplican por **1.32**: **242.88** y **910.8 unidades/s**, respectivamente.
- El coste de energía de las acciones que gastan energía se multiplica por **0.38** durante el efecto (reducción del **62%**). Puños cuestan `8 × 0.38 = 3.04`, navaja `11 × 0.38 = 4.18` y dash `23 × 0.38 = 8.74` unidades.
- El enfriamiento de ataque se multiplica por **0.62** (38% menos espera; equivale a aproximadamente **1.61×** la cadencia si se mantiene el ataque).
- El indicador muestra una barra de duración decreciente y un resplandor difuminado en los bordes de la pantalla.
- La animación visual de ataque dura **0.16 s** y no depende del enfriamiento; el enfriamiento solo determina cuándo puede empezar el siguiente golpe o disparo.

## Ataque y armas

El ataque cuerpo a cuerpo selecciona el enemigo más cercano que esté dentro del alcance y delante del personaje. La comprobación direccional actual es `(dirección al objetivo · dirección de mirada) > -0.05`, es decir, permite un arco frontal ligeramente mayor que 180°.

`rate` es el tiempo base entre ataques, en segundos. Con Instinto, el tiempo es `rate × 0.62`.

| Arma | Tipo | Daño | Alcance | Enfriamiento base | Con Instinto | Energía |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Puños | Cuerpo a cuerpo | 1 | 43 | 0.34 s | 0.2108 s | 8 (3.04) |
| Navaja | Cuerpo a cuerpo | 2 | 65 | 0.38 s | 0.2356 s | 11 (4.18) |
| Pistola | Disparo | 2 | 340 | 0.52 s | 0.3224 s | Sin coste al disparar |
| Escopeta | Disparo | 4 | 170 | 0.80 s | 0.496 s | Sin coste al disparar |

Las armas de disparo requieren munición. Cada disparo del jugador viaja a **500 unidades/s**. Al quedarse sin balas, el ataque cambia al golpe de puños: daño 1, alcance 43, coste 8 y enfriamiento de 0.34 s (o 0.2108 s durante Instinto). Los campos de coste 17 para pistola y 24 para escopeta no se cobran al disparar en la implementación actual.

El jugador empieza con puños. Recoger una pistola añade **8 balas** y recoger una escopeta **5 cartuchos**. La rueda cambia entre armas obtenidas; 1–4 selecciona el índice de arma correspondiente.

Las balas del jugador chocan con un enemigo cuando sus centros quedan a menos de **20 unidades**. Las balas policiales se comprueban contra el segmento recorrido en cada paso y alcanzan al jugador a menos de **22 unidades**. Los proyectiles se eliminan al salir de los límites transitables. La implementación actual representa la escopeta con **un proyectil por disparo**, no con varios perdigones.

## Enemigos, puntaje y dificultad

### Niños

- Vida: **1**; velocidad de fuga: **34 unidades/s**; movimiento tranquilo: **25%** de esa velocidad (**8.5 unidades/s**).
- Permanecen en la calle un tiempo aleatorio de **36–56 s** y después regresan a su casa a **1.35×** su velocidad (**45.9 unidades/s**). Al activarse la alerta, huyen del jugador.
- El punto de salida se calcula como el centro horizontal de la casa (`casa.x + ancho/2`) y **12 unidades** más abajo de `casa.y + alto + 17`. Desaparecen al regresar a menos de **16 unidades** de ese punto de retorno. La aparición gradual dura **0.55 s**.
- Puntaje por derrota: **100**.
- Drops independientes: dulce **80%**; navaja **14%**. No sueltan armas de fuego, munición ni curaciones.
- Mientras se hayan generado menos de cuatro policías, el sistema intenta mantener una población objetivo `max(2, 7 - floor(kills / 3))`, donde `kills` cuenta niños y policías. Si está bajo el objetivo, cada paso intenta crear un niño con probabilidad `0.65 × Δt`.
- La probabilidad por paso equivale a una tasa esperada de **0.65 intentos/s** mientras falten niños para alcanzar el objetivo (tiempo medio aproximado entre intentos exitosos: `1 / 0.65 = 1.54 s`). El objetivo baja en una unidad por cada tres bajas totales hasta llegar a dos.
- Después de generar **4 policías**, no aparecen niños nuevos. Los que ya están en la calle no desaparecen juntos; regresan individualmente al acabar su temporizador.

### Alerta y refuerzos policiales

- La alerta se activa al conectar el primer golpe contra un enemigo, no al iniciar la partida.
- En ese momento aparece una unidad policial fuera de cámara y comienza un temporizador de **3.5 s**.
- Después, los refuerzos aparecen cada `max(4.5, 8 - score / 500)` segundos. Ejemplos: con 0 puntos, **8 s**; con 1,000 puntos, **6 s**; con 1,750 puntos o más, mínimo **4.5 s**.
- El rango disponible depende del puntaje actual. Entre los rangos habilitados, la selección es aleatoria ponderada; los pesos son Policía **1.0**, Sargento **1.2**, Soldado **1.4**, Patrulla **1.6**, Camioneta **1.8**, Tanque **2.0**.

| Unidad | Puntaje mínimo para aparecer | Vida | Velocidad | Puntos al derrotarla | Intervalo de disparo | Velocidad del proyectil | Daño del proyectil | Daño de contacto |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Policía | 0 | 3 | 42 | 250 | 1.60 s | 235 | 1 | 1 |
| Sargento | 250 | 4 | 48 | 450 | 1.35 s | 260 | 1 | 1 |
| Soldado | 700 | 6 | 53 | 800 | 1.15 s | 285 | 1 | 1 |
| Patrulla | 1,200 | 8 | 62 | 1,300 | 1.30 s | 285 | 1 | 1 |
| Camioneta | 2,000 | 11 | 48 | 2,200 | 1.15 s | 310 | 2 | 1 |
| Tanque | 3,200 | 18 | 34 | 4,200 | 1.80 s | 360 | 2 | 2 |

Los tiempos de disparo de la tabla son base: el intervalo real añade un aleatorio de **0–0.35 s**. La primera espera de cada policía es aleatoria entre **0.4 y 1.4 s**. La unidad ataca a distancia si el jugador está a **52–430 unidades**; por debajo de 52 puede hacer daño de contacto, con enfriamiento de **0.85 s**. El daño recibido activa la invulnerabilidad de 1.1 s del jugador.

Los policías a pie tienen radio de colisión **12**, los vehículos **21** y el tanque **27**. Si su distancia al jugador supera **36 unidades**, avanzan hacia él. La selección ponderada se calcula filtrando primero los rangos cuyo `minScore` ya se alcanzó, sumando sus pesos, eligiendo un número aleatorio dentro de esa suma y restando los pesos hasta encontrar el rango seleccionado. Así los rangos anteriores siguen pudiendo aparecer tras desbloquear otros.

### Puntaje y drops policiales

- Puntaje total: `score_nuevo = score_actual + recompensa_del_enemigo`.
- Al derrotar un policía, las probabilidades se evalúan de forma independiente: arma **34%**, munición **38%**, botiquín **28%**. Si cae un arma, es pistola **76%** o escopeta **24%**.
- La munición que cae corresponde aleatoriamente a una de las armas de disparo que ya posee el jugador. Si aún no posee ninguna, se elige pistola **75%** o escopeta **25%**.
- Cada drop de munición da **8 balas** para pistola o **5 cartuchos** para escopeta. Los policías no sueltan dulces.
- Los drops duran **30 s** y se recogen automáticamente a menos de **27 unidades** del jugador. Las probabilidades de drops policiales son independientes: pueden aparecer más de un tipo en una baja.

## Música y sonido

La música y los efectos se sintetizan localmente con **Web Audio**; no dependen de una canción descargada. La secuencia musical avanza cada **0.3 s**, usa una melodía de **16 pasos** y recorre **4 grupos de acordes**. Un ciclo de acordes completo dura `16 × 4 × 0.3 = 19.2 s`; la melodía de 16 pasos se repite cada **4.8 s**. Los efectos de ataque, dash, recolección, dulce, daño, curación y alerta también se generan con osciladores o ruido filtrado.

Frecuencias de los cuatro grupos de pads, en Hz: `[55, 65.41, 82.41]`, `[43.65, 58.27, 73.42]`, `[49, 58.27, 73.42]` y `[41.2, 49, 61.74]`. La melodía de 16 pasos, también en Hz y donde `0` significa silencio, es `[220, 0, 261.63, 293.66, 0, 261.63, 196, 0, 220, 0, 164.81, 196, 0, 261.63, 220, 0]`.

## Reloj y actualización

- El reloj de la interfaz inicia a las **23:47** del **31 de octubre**.
- Avanza **un minuto de juego por cada segundo transcurrido**: `total = 47 + floor(elapsed)`, `minuto = total mod 60`, `hora = (23 + floor(total / 60)) mod 24`.
- El ciclo de actualización limita cada `Δt` a **0.04 s**: `Δt = min(0.04, (ahora - anterior) / 1000)`. Si un cuadro tarda más de 40 ms, el tiempo excedente no se añade a esa actualización.

## Presentación y archivos principales

- `index.html`: estructura del HUD, pantallas y controles.
- `styles.css`: disposición, tipografía, colores y efectos de interfaz.
- `js/main.js`: entrada, cámara/viewport, HUD y ciclo de cuadros.
- `js/game.js`: reglas, atributos, puntaje, combate, drops y progresión.
- `js/world.js`: dimensiones, creación del mapa, casas y colisiones.
- `js/renderer.js`: dibujo del mundo, personajes, objetos y barras de vida.
- `js/audio.js`: música y efectos sintetizados.

## Decisiones que deben preservarse

- Movimiento top-down con cámara que acompaña al jugador y movimiento en ocho direcciones.
- Los policías no aparecen antes de la primera agresión conectada y entran desde fuera de cámara.
- Los niños salen de casas; la generación nueva se detiene con el avance de la respuesta policial.
- Vida por unidades tipo corazones y energía regenerable tipo barra de acción.
- Dulces y curaciones se guardan y se usan a decisión del jugador; la munición se muestra.
- La dificultad escala por puntaje y rango policial. La partida concluye cuando los agentes alcanzan al protagonista.
- La versión web es un prototipo para PC; el diseño debe poder trasladarse a Godot sin convertir la experiencia en una web informativa.

Los números anteriores describen el estado actual del prototipo; cualquier cambio de balance debe actualizar tanto el código como este documento.
