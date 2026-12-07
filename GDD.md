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
| Autoapuntar | Mantener clic derecho; sigue disponible sin carga de Ultra Instinto |
| Ultra Instinto | Mantener Shift cuando haya carga |
| Dash | Espacio; usa la última dirección de movimiento |
| Consumir dulce | E |
| Usar onda OVNI (un solo uso por pickup) | R |
| Cambiar arma | Rueda del mouse o teclas 1–9 |
| Curarse | Q |
| Pausar | Escape |

La velocidad diagonal se normaliza para que no supere la velocidad cardinal. El mouse sirve para apuntar independientemente del movimiento. Mantener clic permite repetir ataques al terminar cada enfriamiento.

## Mapa y cámara

- Tamaño nominal: **4,200 × 3,200 unidades**.
- Cuadra: **520 × 520 unidades**.
- Ancho de calle: **132 unidades**.
- Generación actual: **8 columnas × 6 filas = 48 cuadras**; cada cuadra crea dos edificios, dos árboles y dos autos: **96 edificios, 96 árboles y 96 autos**.
- Los edificios miden **132 × 120** o **132 × 112 unidades**. Los árboles usan radio **25** o **23/24** según su ubicación; los autos miden **48 × 25**.
- Los límites transitables se calculan con `streetEnd(size) = max(size, floor((size - 1) / 520) * 520 + 132)`. En la configuración actual dan **4,292 × 3,252 unidades**.
- Las colisiones consideran edificios y autos; los árboles son decorativos y no bloquean el movimiento. El personaje usa radio **13 unidades**; los límites laterales efectivos del protagonista usan márgenes **9 × 13**.
- Al iniciar, se generan tres niños por cada cuadra con casas transitables visibles. Una casa cuenta como visible si su salida queda dentro de la mitad del viewport más **40 unidades** en cada eje. Los niños salen en grupos aleatorios de **2 o 3** alrededor de una casa por grupo, con una separación radial de **14 unidades**; se priorizan casas transitables entre **90 y 1,000 unidades** del jugador y cuadras distintas. Si no hay cuadras visibles válidas, se genera un grupo de respaldo de ocho niños.
- La policía aparece fuera del rectángulo visible: a **100 unidades** más allá de uno de los cuatro lados, con la otra coordenada aleatoria dentro del ancho o alto visible. El algoritmo intenta hasta **100** posiciones válidas y evita edificios y autos. La policía se desplaza hacia el jugador. La alerta comienza con el primer golpe o a los **25 s** de partida.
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
- La energía no se regenera en el mismo paso en que se gasta. Tras gastar energía, espera **0.20 s** si conserva energía; al llegar a **0**, la pausa es de **0.80 s**. Después regenera **15 unidades por segundo**, limitada a 100, o **36** durante el subidón.
- Fórmula de regeneración: tras la pausa de **0.20 s** (o **0.80 s** si se vació), `E_nueva = min(100, E_actual + tasa × Δt)`, con tasa de **15** en estado normal y **36** durante el subidón. Recuperar de cero a 100 tarda aproximadamente **6.67 s** en estado normal, más la pausa tras el último gasto.
- Usar un dulce activa el subidón y restaura la energía al máximo (**100**).
- Los disparos consumen munición, no energía. Un arma de disparo sin munición usa el golpe de puños, que sí cuesta energía.

### Dulces y Subidón

- El dulce se añade al inventario al tocarlo; se activa manualmente con E.
- Duración: **14 s**. No se puede activar otro dulce mientras el efecto sigue activo. El HUD lo llama **Subidón**.
- Usar un dulce restaura la energía a **100** y activa el subidón durante **14 s**. Mientras dura, la regeneración sube de **15** a **36 unidades/s**.
- El dash cuesta hasta **23** unidades en modo normal y **18.4** durante el subidón. Si queda energía positiva pero menos que el costo, el dash se permite y consume lo disponible hasta dejar la barra en **0**; con energía en cero no se puede usar. Los puños cuestan **8** normalmente (**6.4** con subidón) y la navaja **11** (**8.8** con subidón).
- Durante el subidón, el dash y los ataques que gastan energía cuestan el **80%** de su costo normal. Así se conserva un gasto visible de energía.
- Durante el subidón, la velocidad de movimiento y del dash aumenta **25%**: de **243** a **303.75 unidades/s** al caminar y de **690** a **862.5 unidades/s** durante el dash. El enfriamiento de ataque no cambia.
- El indicador **Subidón** muestra una barra de duración decreciente y un resplandor difuminado en los bordes de la pantalla.
- La animación de puños y disparo dura **0.16 s**; el tajo de navaja dura **0.28 s** y tiene un arco visual distinto. La animación no depende del enfriamiento.

### Ultra Instinto

- Se carga al recoger dulces especiales; cada uno aporta hasta **45** puntos a una barra de **100**. El exceso se descarta cuando la barra está llena. Mantener **Shift** activa el efecto y consume **8 puntos/s**; una barra completa dura **12.5 s**.
- El mundo se actualiza al **35%** de su velocidad normal: enemigos, patrullas, proyectiles enemigos y temporizadores se ralentizan. El movimiento, ataques, proyectiles y regeneración de energía del jugador conservan su velocidad normal.
- El autoapuntado es independiente de este efecto y se activa al mantener **clic derecho**, aunque la barra esté vacía. Selecciona el objetivo visible más cercano y pasa al siguiente cuando el actual cae. Mientras apunta, la velocidad del jugador baja **15%**. El jugador sigue atacando manualmente con clic izquierdo.
- Al recoger un dulce especial, la barra aparece debajo de **Subidón**; se oculta cuando se agota la carga. Mientras Ultra Instinto está activo, añade un resplandor morado difuminado alrededor de los bordes de la pantalla.

## Ataque y armas

El ataque cuerpo a cuerpo selecciona el enemigo más cercano que esté dentro del alcance y delante del personaje. La comprobación direccional actual es `(dirección al objetivo · dirección de mirada) > -0.05`, es decir, permite un arco frontal ligeramente mayor que 180°.

`rate` es el tiempo entre ataques, en segundos. Se mantiene igual durante el subidón.

| Arma | Tipo | Daño | Alcance | Enfriamiento | Energía |
| --- | --- | ---: | ---: | ---: | ---: |
| Puños | Cuerpo a cuerpo | 1 | 43 | 0.34 s | 8 |
| Navaja | Cuerpo a cuerpo | 2 | 65 | 0.38 s | 11 |
| Pistola | Disparo | 2 | 340 | 0.52 s | Sin coste al disparar |
| Escopeta | Disparo disperso, 5 perdigones | 1 por perdigón | 195 | 0.90 s | Sin coste al disparar |
| Bazuca | Explosivo en área | 9 | 520 | 1.05 s | Sin coste al disparar |
| Granadas | Explosivo arrojadizo de un uso (radio 140) | 8 | 300 | 0.75 s | Sin coste al lanzar |
| Ametralladora | Disparo rápido | 2 | 420 | 0.105 s | Sin coste al disparar |
| Rayo láser | Rayo sostenido hasta el borde mientras se mantiene el clic | 12 | Borde del mapa | 1 carga cada 0.90 s | Sin coste al disparar |
| Lanzallamas | Nube cónica continua mientras se mantiene el clic | 2 por impacto | 130 | 1 unidad cada 0.105 s | Sin coste al disparar |

Las armas de disparo requieren munición. Pistola, escopeta, bazuca, granadas y ametralladora usan proyectiles; la escopeta lanza cinco perdigones en abanico. La bazuca explota en un radio de **58** y las granadas en un radio de **140**. Mientras se mantiene el clic, el láser del jugador extiende un rayo hasta el borde del mapa durante **0.35 s** y lo conserva hasta soltar el botón o agotar las **5 cargas**. Consume una carga al activarse y otra cada **0.90 s**; golpea a cada enemigo que cruza una vez cada 0.90 s. El lanzallamas mantiene una sola nube de fuego mientras se sostiene el clic; crece durante **0.28 s**, sigue al jugador y a su mira, y conserva su alcance hasta soltar el botón. El extremo ancho de la nube es redondeado. Consume una unidad de combustible cada **0.105 s** (las **60 unidades** duran hasta **6.3 s**). El fuego desaparece al soltar el botón o quedarse sin combustible. El exotraje lanza nubes de **0.78 s** que siguen su movimiento y espera **1.25–1.35 s** antes de la siguiente. Cada granada consume una carga. Al quedarse sin munición, el ataque cambia al golpe de puños: daño 1, alcance 43, coste 8 y enfriamiento de 0.34 s. Los campos de coste 17 para pistola y 24 para escopeta no se cobran al disparar.

El jugador empieza con puños. Recoger una pistola añade **8 balas**, una escopeta **5 cartuchos**, una bazuca **2 cohetes**, granadas **2 cargas**, una ametralladora **30 balas** y un lanzallamas **60 unidades de combustible**. Cada soldado exotraje suelta un lanzallamas; cada robot gigante derrotado suelta siempre un rayo láser con **5 disparos**. Recoger un arma nueva la añade al inventario sin equiparla automáticamente. La rueda cambia entre armas obtenidas; las teclas **1–9** las seleccionan directamente.

Los proyectiles del jugador chocan con un enemigo cuando sus centros quedan a menos de **20 unidades**. Los proyectiles policiales se comprueban contra el segmento recorrido en cada paso y alcanzan al jugador a menos de **22 unidades**. Las balas policiales lentas que no sean de escopeta (velocidad base de hasta **300**) y las balas de ametralladora persisten hasta impactar o salir del mapa. Los perdigones de escopeta y los demás proyectiles se eliminan al salir de los límites transitables o al agotar su alcance.

## Enemigos, puntaje y dificultad

### Niños

- Vida: **1**; velocidad de fuga: **34 unidades/s**; movimiento tranquilo: **25%** de esa velocidad (**8.5 unidades/s**).
- Permanecen en la calle un tiempo aleatorio de **36–56 s** y después regresan a su casa a **1.35×** su velocidad (**45.9 unidades/s**). Al activarse la alerta, huyen del jugador.
- El punto de salida se calcula como el centro horizontal de la casa (`casa.x + ancho/2`) y **12 unidades** más abajo de `casa.y + alto + 17`. Desaparecen al regresar a menos de **16 unidades** de ese punto de retorno. La aparición gradual dura **0.55 s**.
- Puntaje por derrota: **100**.
- Drops independientes: dulce **80%**; si cae, es dulce especial de Ultra Instinto **15%** de las veces; navaja **14%**. No sueltan armas de fuego, munición ni curaciones.
- El sistema intenta mantener una población objetivo `max(2, 7 - floor(kills / 3))`, donde `kills` cuenta niños y policías. Si está bajo el objetivo, cada paso intenta crear un niño con probabilidad `0.65 × Δt`.
- La probabilidad por paso equivale a una tasa esperada de **0.65 intentos/s** mientras falten niños para alcanzar el objetivo (tiempo medio aproximado entre intentos exitosos: `1 / 0.65 = 1.54 s`). El objetivo baja en una unidad por cada tres bajas totales hasta llegar a dos.
- La población de niños sigue reponiéndose hasta alcanzar su objetivo mientras sobreviva el jugador.

### Alerta y refuerzos policiales

- Al iniciar la partida aparecen **20 patrullas** en sectores elegidos al azar de una cuadrícula de **6 × 4 sectores**; el sistema completa gradualmente la cobertura inicial hasta **24**. El objetivo sube a **2 patrullas por sector** desde 50,000 puntos, **3** desde 100,000 y **4** desde 150,000 (96 en toda la ciudad). Si falta cobertura, se repone primero el sector menos poblado; el intervalo baja con el puntaje hasta **0.5 s**.
- Las patrullas recorren puntos transitables dentro de su sector para mantener cobertura en toda la ciudad. Antes de la alerta no atacan al jugador; con alerta, mantienen su ruta si el jugador está a más de **520 unidades** y se suman a la persecución al acercarse.
- La alerta se activa al conectar el primer golpe contra un enemigo. Si el jugador no inicia el combate, la policía no activa la persecución automáticamente.
- Al activarse la alerta por el primer ataque del jugador, aparece una primera oleada y comienza un temporizador de **3.5 s**.
- El intervalo base de refuerzos es `max(0.4, 4.5 / (1 + log1p(elapsed / 40) × 0.5 + score / 20,000 + kills / 20))`. El ritmo aumenta con el tiempo, el puntaje y las bajas, sin depender del movimiento del jugador.
- Cada oleada regular intenta traer `min(16, 1 + floor(elapsed / 120) + floor(kills / 5) + floor(score / 12,000))` policías, respetando el límite de unidades activas. La primera oleada usa ese mismo tamaño.
- El límite de policías que persiguen al jugador es `min(60, 10 + floor(sqrt((elapsed + score / 75) / 15)) + floor(kills / 6) + floor(score / 20,000))`. Las bajas también aceleran las oleadas mediante el término `kills / 20` del intervalo; las patrullas distribuidas por la ciudad tienen un objetivo y reposición independientes.
- Los refuerzos aparecen a **24 unidades** del borde visible, priorizando el frente de movimiento del jugador (**55%**) y sus dos flancos (**20% cada uno**); el lado opuesto tiene **5%**. Si no hay dirección de movimiento, el lado es aleatorio. El punto se elige con separación de los actores existentes para reducir apariciones amontonadas.
- El HUD muestra la cantidad actual de policías activos. Los niños no se incluyen en ese contador.
- El rango disponible depende del puntaje actual. Entre los rangos habilitados, la selección es aleatoria ponderada según el rango y su frecuencia definida más abajo.

| Unidad | Puntaje mínimo para aparecer | Vida | Velocidad | Puntos al derrotarla | Intervalo de disparo | Velocidad del proyectil | Daño del proyectil | Daño de contacto |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Policía | 0 | 3 | 58 | 250 | 1.45 s | 255 | 1 | 1 |
| Sargento | 250 | 4 | 66 | 450 | 1.25 s | 275 | 1 | 1 |
| Soldado | 700 | 6 | 74 | 800 | 1.05 s | 300 | 1 por perdigón | 1 |
| Patrulla | 1,200 | 8 | 92 | 1,300 | 1.20 s | 300 | 1 por perdigón | 1 |
| Camioneta | 2,000 | 11 | 108 | 2,200 | 0.32 s | 370 | 1 | 1 |
| Tanque | 3,200 | 18 | 82 | 4,200 | 1.65 s | 370 | 2 en área | 2 |
| Helicóptero | 4,500 | 16 | 96 | 7,000 | 0.24 s más 0.72 s de aviso | 410 | 1 | 1 |
| Soldado exotraje | 7,000 | 22 | 74 | 9,000 | 1.25–1.35 s | — | 1 por nube de llama | 2 |
| Robot | 11,000 | 34 | 62 | 14,000 | 2.10 s más 0.90 s de aviso | 780 | 2 | 2 |
| OVNI | 18,000 | 30 | 250 en ráfagas | 20,000 | 5 s; onda expansiva | — | 2 al jugador | — |
| Espectro | 30,000 | Intangible | 34 | 0 | Contacto cada 1.10 s | — | — | 1 |

Los tiempos de disparo de la tabla son base por rango; cada disparo añade un aleatorio de **0–0.25 s** y la cadencia puede aumentar hasta **25%** mediante el factor `1 + min(0.25, log1p(elapsed / 120) × 0.06 + score / 90,000)`. La primera espera de cada policía es aleatoria entre **0.4 y 1.4 s**. Las unidades estándar disparan a **52–430 unidades**; el helicóptero ataca a **160–620** y el robot prepara el láser a **70–900**. El láser del robot se extiende desde su posición hasta el borde del mapa y permanece activo brevemente; todo el tramo puede golpear al jugador. Por debajo de 52 puede haber daño de contacto, con enfriamiento de **0.85 s**. El daño recibido activa la invulnerabilidad de 1.1 s del jugador.

La velocidad base de desplazamiento y la de los proyectiles permanecen fijas por rango. El movimiento y la frecuencia de disparo de los policías pueden aumentar hasta **25%**; la velocidad de sus proyectiles puede aumentar hasta `sqrt(1.25)` (aproximadamente **12%**), según el factor de dificultad anterior. Los tres aumentos tienen límite. El aumento principal de dificultad viene de la cantidad de enemigos que aparecen. Los enemigos terrestres no se superponen entre sí; los aéreos mantienen separación entre sí y pueden cruzarse con unidades terrestres. El helicóptero ignora edificios y vehículos, avisa su disparo con una marca en el suelo y debe atacarse a distancia. Los policías usan el arma que pueden soltar: policía y sargento llevan pistola; soldado y patrulla, escopeta; camioneta y helicóptero, ametralladora; soldado exotraje, lanzallamas; tanque, bazuca. Los soldados exotraje aparecen desde **7,000 puntos**; el robot gigante se desbloquea desde **11,000** y apunta un rayo láser durante **0.90 s** antes de disparar. Desde **18,000 puntos**, después de aparecer un robot, se desbloquean los ovnis: hacen ráfagas rápidas con frenadas bruscas y su único ataque es una onda expansiva. Solo puede haber un OVNI activo a la vez. La onda de ataque se expande por el mapa, empuja a otros enemigos y daña y empuja al jugador; el dash permite esquivarla. Al ser derrotado, cada OVNI deja un pickup garantizado de onda expansiva. Al recogerlo, el jugador puede activar una onda desde su posición con **R**; cada pickup permite un solo uso; la onda del jugador daña a todos los enemigos que alcanza, incluidos los niños, elimina espectros y no los empuja. Desde **30,000 puntos**, después de aparecer un ovni, se desbloquean los espectros: aparecen dentro del campo de visión y emergen del suelo; son lentos e intangibles a ataques normales, pero la onda del jugador los elimina. Persiguen y dañan por contacto, sin atacar a distancia. La selección ponderada conserva rangos anteriores tras desbloquear otros.

Las unidades más fuertes aparecen con menor frecuencia. Los pesos de selección aleatoria son: Policía **2.4**, Sargento **2.0**, Soldado **1.7**, Patrulla **1.4**, Camioneta **1.2**, Tanque **1.0**, Helicóptero **0.8**, Soldado exotraje **0.6**, Robot **0.4** y Espectro **0.2**. El primer helicóptero se garantiza al superar **4,500 puntos**; después pueden aparecer más por selección ponderada. El primer robot se garantiza desde **11,000 puntos** tras aparecer un helicóptero; los siguientes entran al sorteo mientras las apariciones acumuladas de helicópteros superen a las de robots, por lo que nunca aparecen más robots que helicópteros. El primer OVNI se garantiza desde **18,000 puntos** después de aparecer un robot; cuando lo destruyen, se programa otro **25 s** después, si ya se alcanzó el puntaje mínimo. Solo puede haber uno activo. El primer espectro aparece desde **30,000 puntos** después de aparecer un OVNI. Ninguno de estos dos tipos suelta armas para el jugador.

La llama del soldado exotraje ajusta su dirección a un máximo de **2.1 rad/s** (aproximadamente **120° por segundo**), para que no siga al jugador de forma instantánea.

### Puntaje y drops policiales

- Puntaje total: `score_nuevo = score_actual + recompensa_del_enemigo`.
- Al derrotar un policía, las probabilidades independientes crecen con el rango: arma `min(52%, 28% + 3.5% × rango)`, munición `min(72%, 32% + 5.5% × rango)` y botiquín `min(48%, 18% + 4% × rango)`. Si cae un arma, corresponde al arma que usaba esa unidad.
- También puede caer un chaleco con probabilidad `min(30%, 10% + 2.5% × rango)`. Al recogerlo, el jugador obtiene **3 cargas**; cada impacto consume una carga y reduce en **1 punto** el daño recibido. Si el daño queda en cero, el impacto activa la misma invulnerabilidad temporal de **1.1 s**.
- Los vehículos pueden soltar granadas con probabilidad `min(50%, 18% + 4% × rango)`. Recogerlas desbloquea el arma si aún no se posee y añade **2 cargas**.
- Cada vehículo suelta al menos un dulce; puede ser especial de Ultra Instinto con probabilidad `min(30%, 15% + 2.5% × rango)`. Los rangos de vehículo **4 o superior** pueden soltar un segundo dulce con **40%** de probabilidad.
- La munición que cae corresponde aleatoriamente a una de las armas de disparo que ya posee el jugador. Si aún no posee ninguna, se elige pistola **75%** o escopeta **25%**.
- Cada drop de munición da **8 balas** para pistola, **5 cartuchos** para escopeta, **2 cohetes**, **2 granadas** o **30 balas** para ametralladora. Los policías que no son vehículos pueden soltar un dulce con una probabilidad creciente según su rango.
- Los drops duran **30 s** y se recogen automáticamente a menos de **27 unidades** del jugador. Las probabilidades de drops policiales son independientes: pueden aparecer más de un tipo en una baja.

## Música y sonido

La música y los efectos se sintetizan localmente con **Web Audio**; no dependen de una canción descargada. La secuencia frenética avanza cada **0.125 s** (pulso de 120 BPM con subdivisión rápida), usa una melodía de **16 pasos** y recorre **4 grupos de acordes**. Un ciclo de acordes completo dura `16 × 4 × 0.125 = 8 s`; la melodía de 16 pasos se repite cada **2 s**. Percusión de ruido filtrado y golpes graves marcan el pulso. Los efectos sintetizados distinguen puños, navaja, pistola, escopeta, ametralladora, bazuca, granadas, lanzallamas, disparos enemigos, impactos, bajas, explosiones, cambios y recolecciones de objetos, curación, dash, alerta, fijado del helicóptero, llegada del exotraje y carga/disparo del láser del robot.

Frecuencias de los cuatro grupos de pads, en Hz: `[55, 65.41, 82.41]`, `[46.25, 55, 69.3]`, `[49, 58.27, 73.42]` y `[41.2, 49, 61.74]`. La melodía de 16 pasos, en Hz, es `[293.66, 349.23, 392, 466.16, 523.25, 466.16, 392, 349.23, 311.13, 349.23, 392, 466.16, 523.25, 587.33, 523.25, 466.16]`.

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
- Los policías aparecen tras la primera agresión conectada y entran desde fuera de cámara.
- Los niños salen de casas y la población se repone mientras el jugador siga vivo.
- Vida por unidades tipo corazones y energía regenerable tipo barra de acción.
- Dulces y curaciones se guardan y se usan a decisión del jugador; la munición se muestra.
- La partida es de supervivencia sin límite de tiempo ni condición de victoria. La dificultad escala indefinidamente por tiempo, puntaje y bajas, sin depender de si el jugador se mueve.
- La versión web es un prototipo para PC; el diseño debe poder trasladarse a Godot sin convertir la experiencia en una web informativa.

Los números anteriores describen el estado actual del prototipo; cualquier cambio de balance debe actualizar tanto el código como este documento.
