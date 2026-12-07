# Umbral — documento de diseño del juego

- **Estado:** prototipo jugable para navegador.
- **Última revisión de cifras:** 6 de diciembre de 2026.
- **Destino previsto:** migrar el diseño a Godot y preparar una versión ejecutable para PC y Steam.

Este documento conserva la intención del juego y describe las reglas y cifras que existen actualmente en el código. Los valores de balance son parámetros del prototipo, no valores finales. Si este documento y la implementación difieren, revisar el código y actualizar aquí la decisión acordada.

## Concepto

Juego de acción y supervivencia en una ciudad durante Halloween. El jugador recorre calles en vista top-down, combate con armas que va encontrando y administra vida, energía, munición, curaciones y dulces. Atacar a alguien alerta a la policía; el puntaje hace que aparezcan unidades de mayor rango y vehículos más resistentes.

La presentación busca una identidad propia con gráficos minimalistas y lectura clara de personajes y recursos. Como referencias de tono o presentación se han mencionado *Hollow Knight*, *Celeste*, *Undertale*, *Stardew Valley*, *Blasphemous*, *Enter the Gungeon*, *Hotline Miami* y *Katana ZERO*; no se pretende copiar sus personajes, arte ni sistemas.

## Historia y tono

La historia ocurre en Halloween. El protagonista vive con esquizofrenia y percibe a los niños disfrazados que salen a pedir dulces como monstruos reales. Los ataca; los niños huyen y las agresiones atraen a la policía. Si los agentes alcanzan al protagonista, termina la partida.

La jugabilidad trata a esos personajes como niños: salen de casas, llevan disfraces, pueden huir y dejar dulces. La diferencia entre lo que el protagonista cree ver y lo que ocurre en las calles sostiene el conflicto narrativo.

## Alcance

### Prototipo actual

- Juego local de un jugador, ejecutado en navegador con Canvas y módulos JavaScript separados.
- Ciudad top-down con cámara que sigue al protagonista, edificios, calles, casas y árboles. El mapa actual no genera autos.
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

- Tamaño nominal: **5,120 × 3,840 unidades**.
- Cuadra: **640 × 640 unidades**.
- Ancho de calle: **132 unidades**.
- Generación actual: **8 columnas × 6 filas = 48 cuadras**; cada cuadra crea cuatro edificios (tres casas y una tienda) y dos árboles: **192 edificios y 96 árboles**. No se generan autos (`cars` queda vacío).
- Los edificios miden **132 × 120** o **132 × 112 unidades**. Los árboles tienen radios de **23** o **24 unidades**.
- Los límites transitables se calculan con `streetEnd(size) = max(size, floor((size - 1) / 640) * 640 + 132)`. En esta configuración quedan en **5,120 × 3,840 unidades**, iguales al tamaño nominal.
- Las colisiones consideran los edificios mediante límites aproximados a partir de la silueta opaca del techo. Los árboles no bloquean el movimiento. El jugador usa radio **9** para colisionar con edificios y radio **13** para los impactos radiales; sus márgenes laterales en los bordes son **9 × 13**. Para el desplazamiento de policías a pie se usa radio **12**, para vehículos comunes **21** y para el tanque **27**.
- Al iniciar, cada cuadra genera entre **1 y 3 grupos** de niños (probabilidades **50%**, **35%** y **15%**). Cada grupo contiene **1**, **2** o **3** niños (probabilidades **3%**, **42%** y **55%**), separados radialmente **14 unidades**. Se eligen edificios de cada cuadra sin limitarse a los que están en pantalla. Cada niño visita edificios, espera **2–5 s** y después se desplaza a uno de hasta **6** edificios cercanos (a no más de **1,280 unidades**), excluyendo el actual y el anterior. Su casa asignada se elige entre las casas situadas a **2–4 cuadras** del edificio inicial; si no hay candidatas, se elige la más lejana disponible. Al activarse la alerta regresa a esa casa. La aparición gradual dura **0.55 s**.
- La policía aparece fuera del rectángulo visible, a **24 unidades** del borde. La dirección de movimiento del jugador determina el lado preferido: **55%** al frente, **20%** a cada flanco y **5%** al lado opuesto; sin movimiento, el lado es aleatorio. Cada punto se valida evitando edificios. El sistema intenta hasta **100** posiciones por punto y hasta **32** puntos para separar a los actores; si no encuentra espacio libre, conserva el mejor candidato. La alerta se activa con el primer golpe que conecta; no se activa automáticamente por tiempo.
- Para ubicar salidas de nuevos niños, se prefieren edificios entre **150 y 720 unidades** del jugador; si no hay candidatas válidas, se elige entre todos los edificios.

## Jugador y recursos

Al comenzar una partida, el jugador aparece en `(MAP.width / 2, MAP.height / 2)`, es decir, **(2,560; 1,920)** unidades; tiene **5/5 de vida**, **100/100 de energía**, **0 puntos**, **0 dulces**, **0 curaciones**, **0 munición** y solo los puños.

### Vida

- Vida inicial y máxima: **5 unidades**, presentadas como corazones.
- Los golpes reducen la vida. El jugador no recibe daño durante el dash (**0.19 s**) ni durante **1.1 s** después de recibir un golpe.
- La partida termina al llegar a **0** de vida. La ficción y la pantalla final lo presentan como que la policía alcanzó al protagonista.
- Un botiquín guardado restaura hasta **2 unidades**. La curación real es `min(2, vida máxima - vida actual)`, así que no puede superar cinco corazones.
- Los botiquines se acumulan y solo se consumen al pulsar Q cuando falta vida.
- Policía y proyectiles hacen normalmente **1** de daño; camioneta hace **1** por proyectil y tanque **2** por contacto y por proyectil. El contacto de policías y vehículos comunes se comprueba a menos de **52 unidades**, con enfriamiento de **0.85 s**; el espectro daña a menos de **35 unidades** cada **1.1 s**. El OVNI ataca con su onda, que hace **2** de daño.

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
| Rayo láser | Rayo sostenido hasta el borde mientras se mantiene el clic | 6 | Borde del mapa | 1 carga cada 0.90 s | Sin coste al disparar |
| Lanzallamas | Nube cónica continua mientras se mantiene el clic | 2 por impacto | 130 | 1 unidad cada 0.105 s | Sin coste al disparar |

Las armas de disparo y arrojadizas requieren munición; solo puños y navaja gastan energía al atacar. Pistola, escopeta, bazuca, granadas y ametralladora usan proyectiles; la escopeta lanza cinco perdigones en un abanico de **0.24 rad**. La bazuca explota en un radio de **58** y las granadas en un radio de **140** tras una mecha de **0.8 s**. Las explosiones del jugador dañan a los enemigos dentro del radio con `max(1, round(daño × (1 - distancia / radio)))`.

Mientras se mantiene el clic, el láser del jugador extiende un rayo hasta el borde del mapa durante **0.35 s** y lo conserva hasta soltar el botón o agotar las **5 cargas**. Consume una carga al activarse y otra cada **0.90 s**; cada enemigo alcanzado recibe daño como máximo una vez cada **0.90 s**. El lanzallamas mantiene una sola nube de fuego mientras se sostiene el clic; crece durante **0.28 s**, sigue al jugador y a su mira, y alcanza hasta **130 unidades**. Consume una unidad de combustible cada **0.105 s** (las **60 unidades** duran hasta **6.3 s**) y desaparece al soltar el botón o quedarse sin combustible. El exotraje lanza nubes de **0.78 s** que siguen su movimiento y espera **1.25–1.35 s** antes de la siguiente. Al quedarse sin munición, el siguiente ataque usa los puños: daño **1**, alcance **43**, coste **8** y enfriamiento de **0.34 s**.

El jugador empieza con puños. Recoger una pistola añade **8 balas**, una escopeta **5 cartuchos**, una bazuca **2 cohetes**, granadas **2 cargas**, una ametralladora **30 balas** y un lanzallamas **60 unidades de combustible**. Cada soldado exotraje suelta un lanzallamas; cada robot gigante derrotado suelta siempre un rayo láser con **5 disparos**. Los drops de munición eligen al azar entre los tipos de munición de las armas que ya posee el jugador, excepto el láser. Si aún no posee ninguno de esos tipos, se elige pistola o escopeta con **50%** de probabilidad cada una. Las cantidades son las indicadas arriba. Recoger un arma nueva la añade al inventario sin equiparla automáticamente. La rueda cambia entre armas obtenidas; las teclas **1–9** las seleccionan directamente.

Los proyectiles comunes del jugador chocan con un enemigo cuando sus centros quedan a menos de **20 unidades**; los rayos y disparos láser comprueban la distancia al segmento del rayo con radios de **26 unidades** para enemigos y **22** para el jugador. Los proyectiles policiales se comprueban contra el segmento recorrido en cada paso: alcanzan al jugador a menos de **22 unidades**, o **30** para cohetes. Las balas policiales lentas que no sean de escopeta (velocidad base de hasta **300**) y las balas de ametralladora persisten hasta impactar o salir del mapa. Los perdigones de escopeta y los demás proyectiles se eliminan al salir de los límites transitables o al agotar su alcance. La pistola del jugador no tiene alcance máximo de proyectil y sus balas persisten hasta impactar o salir del mapa; los **340** de la tabla son el alcance al que dispara la policía con pistola.

## Enemigos, puntaje y dificultad

### Niños

- Vida: **1**; velocidad de movimiento entre edificios: **34 unidades/s**. En cada edificio esperan un tiempo aleatorio de **2–5 s** antes de dirigirse a otro edificio cercano. Al activarse la alerta, regresan a la casa asignada a **1.35×** su velocidad (**45.9 unidades/s**).
- El punto de salida se calcula como el centro horizontal del edificio (`edificio.x + ancho/2`) y **12 unidades** más abajo de `edificio.y + alto + 17`. Desaparecen al regresar a menos de **16 unidades** del punto de retorno de su casa asignada. La aparición gradual dura **0.55 s**.
- Puntaje por derrota: **100**.
- Drops independientes: dulce **80%**; si cae, es dulce especial de Ultra Instinto **15%** de las veces; navaja **14%**. No sueltan armas de fuego, munición ni curaciones.
- El sistema intenta mantener una población objetivo `max(2, 7 - floor(kills / 3))`, donde `kills` cuenta todas las unidades derrotadas. Si está bajo el objetivo, cada paso intenta crear un niño con probabilidad `0.65 × Δt`, usando el tiempo de mundo.
- La probabilidad por paso equivale a una tasa esperada de **0.65 intentos/s** mientras falten niños para alcanzar el objetivo (tiempo medio aproximado entre intentos exitosos: `1 / 0.65 = 1.54 s`). El objetivo baja en una unidad por cada tres bajas totales hasta llegar a dos.
- La población de niños sigue reponiéndose hasta alcanzar su objetivo mientras sobreviva el jugador.

### Alerta y refuerzos policiales

- Al iniciar la partida aparecen hasta **16 patrullas** en sectores elegidos al azar de una cuadrícula de **6 × 4 sectores**; el sistema completa gradualmente la cobertura inicial hasta **24**. El objetivo sube a **2 patrullas por sector** desde 50,000 puntos, **3** desde 100,000 y **4** desde 150,000 (96 en toda la ciudad). Si falta cobertura, se repone primero uno de los sectores menos poblados; el intervalo de reposición es `max(0.5, 2.5 / (1 + score / 50,000))` segundos.
- Las patrullas recorren puntos transitables dentro de su sector para mantener cobertura en toda la ciudad. Antes de la alerta no atacan al jugador; con alerta, mantienen su ruta si el jugador está a más de **520 unidades** y se suman a la persecución al acercarse.
- La alerta se activa al conectar el primer golpe contra un enemigo. Si el jugador no inicia el combate, la policía no activa la persecución automáticamente.
- Al activarse la alerta por el primer ataque del jugador, aparece una primera oleada y comienza un temporizador de **3.5 s**.
- El intervalo base de refuerzos es `max(0.4, 4.5 / (1 + log1p(elapsed / 40) × 0.5 + score / 20,000 + kills / 20))`. El ritmo aumenta con el tiempo, el puntaje y las bajas, sin depender del movimiento del jugador.
- Cada oleada regular intenta traer `min(16, 1 + floor(elapsed / 120) + floor(kills / 5) + floor(score / 12,000))` policías, respetando el límite de unidades activas. La primera oleada usa ese mismo tamaño.
- El límite de policías que persiguen al jugador es `min(60, 10 + floor(sqrt((elapsed + score / 75) / 15)) + floor(kills / 6) + floor(score / 20,000))`; no cuenta las patrullas distribuidas por la ciudad. Las bajas de cualquier tipo aceleran las oleadas mediante el término `kills / 20` del intervalo; las patrullas tienen un objetivo y reposición independientes.
- Los refuerzos aparecen a **24 unidades** del borde visible, priorizando el frente de movimiento del jugador (**55%**) y sus dos flancos (**20% cada uno**); el lado opuesto tiene **5%**. Si no hay dirección de movimiento, el lado es aleatorio. El punto se elige con separación de los actores existentes para reducir apariciones amontonadas.
- El rango disponible depende del puntaje actual. Entre los rangos habilitados, la selección es aleatoria ponderada según el rango y su frecuencia definida más abajo.

| Unidad | Puntaje mínimo para aparecer | Vida | Velocidad | Puntos al derrotarla | Intervalo de disparo | Velocidad del proyectil | Daño del proyectil | Daño de contacto |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Policía | 0 | 3 | 58 | 250 | 1.45 s | 255 | 1 | 1 |
| Sargento | 250 | 4 | 66 | 450 | 1.25 s | 275 | 1 | 1 |
| Soldado | 700 | 6 | 74 | 800 | 1.05 s | 300 | 1 por perdigón | 1 |
| Patrulla | 1,200 | 8 | 92 | 1,300 | 1.20 s | 300 | 1 por perdigón | 1 |
| Camioneta | 2,000 | 11 | 108 | 2,200 | 0.32 s | 370 | 1 | 1 |
| Tanque | 3,200 | 18 | 82 | 4,200 | 1.65 s | 370 | 2 en área | 2 |
| Helicóptero | 4,500 | 16 | 96 | 7,000 | 0.24 s más 0.72 s de aviso | 410 | 1 | — |
| Soldado exotraje | 7,000 | 22 | 74 | 9,000 | 1.25–1.35 s | — | 1 por nube de llama | 2 |
| Robot | 11,000 | 34 | 62 | 14,000 | 2.10 s más 0.90 s de aviso | 780 | 2 | 2 |
| OVNI | 18,000 | 30 | 250 en ráfagas | 20,000 | 5 s; onda expansiva | — | 2 al jugador | — |
| Espectro | 30,000 | 1 (intangible) | 34 | 0 | Contacto cada 1.10 s | — | — | 1 |

Los tiempos de disparo de la tabla son base por rango; cada disparo de armas convencionales añade un aleatorio de **0–0.25 s** y la cadencia puede aumentar hasta **25%** mediante el factor `1 + min(0.25, log1p(elapsed / 120) × 0.06 + score / 90,000)`. La llama del exotraje añade **0–0.1 s**. La primera espera de cada policía es aleatoria entre **0.4 y 1.4 s**. Las unidades estándar disparan a **52–430 unidades**; el helicóptero ataca a **160–620** y el robot prepara el láser a **70–900**. El láser del robot se extiende hasta el borde del mapa, tarda **0.90 s** en cargarse y permanece activo **0.90 s**; todo el tramo puede golpear al jugador. Por debajo de **52 unidades** puede haber daño de contacto, con enfriamiento de **0.85 s**. El daño recibido activa la invulnerabilidad de **1.1 s** del jugador.

La velocidad base de desplazamiento y la de los proyectiles permanecen fijas por rango. El movimiento y la frecuencia de disparo de policías, patrullas y OVNI pueden aumentar hasta **25%**; la velocidad de sus proyectiles puede aumentar hasta `sqrt(1.25)` (aproximadamente **12%**), según el factor de dificultad anterior. El aumento principal de dificultad viene de la cantidad de enemigos que aparecen. Los enemigos terrestres no se superponen entre sí; los aéreos mantienen separación entre sí y pueden cruzarse con unidades terrestres. El helicóptero ignora edificios, avisa su disparo con una marca en el suelo y debe atacarse a distancia. Los policías usan el arma que pueden soltar: policía y sargento llevan pistola; soldado y patrulla, escopeta; camioneta y helicóptero, ametralladora; soldado exotraje, lanzallamas; tanque, bazuca. Los soldados exotraje aparecen desde **7,000 puntos**; el robot gigante se desbloquea desde **11,000** y apunta un rayo láser durante **0.90 s** antes de disparar. Desde **18,000 puntos**, después de aparecer un robot, se desbloquean los ovnis: se desplazan en ráfagas y su único ataque es una onda expansiva. La carga dura **0.62 s**; la onda se expande a **430 unidades/s**, daña al jugador con **2 puntos** si lo alcanza (el dash la esquiva) y empuja a los demás enemigos **48 unidades**, excepto a los niños. Cada OVNI derrotado deja una carga de onda expansiva. Al recogerla, el jugador puede activar una onda desde su posición con **R**; cada pickup permite un solo uso. La onda del jugador se expande a **620 unidades/s**, daña con **2 puntos** a los enemigos que alcanza, incluidos los niños, elimina espectros y no los empuja. Desde **30,000 puntos**, después de aparecer un OVNI, se desbloquean los espectros: aparecen dentro del campo de visión, emergen durante **0.9 s** y son intangibles a ataques normales; la onda del jugador los elimina. Persiguen y dañan por contacto, sin atacar a distancia. La selección ponderada conserva rangos anteriores tras desbloquear otros.

Las unidades más fuertes aparecen con menor frecuencia. Los pesos de selección aleatoria son: Policía **2.4**, Sargento **2.0**, Soldado **1.7**, Patrulla **1.4**, Camioneta **1.2**, Tanque **1.0**, Helicóptero **0.8**, Soldado exotraje **0.6**, Robot **0.4** y Espectro **0.2**. El primer helicóptero se garantiza al alcanzar **4,500 puntos**; después pueden aparecer más por selección ponderada. El primer robot se garantiza desde **11,000 puntos** tras aparecer un helicóptero; los siguientes entran al sorteo mientras las apariciones acumuladas de helicópteros superen a las de robots, con un máximo de **3 robots activos**. El primer OVNI se garantiza desde **18,000 puntos** después de aparecer un robot; cuando lo destruyen, se programa otro **25 s** después, si ya se alcanzó el puntaje mínimo. Solo puede haber uno activo. El primer espectro aparece desde **30,000 puntos** después de aparecer un OVNI. El OVNI y el espectro no sueltan armas; cada robot derrotado siempre deja un láser con **5 disparos**.

La llama del soldado exotraje ajusta su dirección a un máximo de **2.1 rad/s** (aproximadamente **120° por segundo**), para que no siga al jugador de forma instantánea.

### Puntaje y drops de enemigos

- Puntaje total: `score_nuevo = score_actual + recompensa_del_enemigo`.
- Al derrotar una unidad que no sea niño, las probabilidades independientes usan su rango en la lista de enemigos (Policía = **0**) y son: arma `min(52%, 28% + 3.5% × rango)`, munición `min(72%, 32% + 5.5% × rango)`, botiquín `min(48%, 18% + 4% × rango)` y chaleco `min(30%, 10% + 2.5% × rango)`. El arma corresponde a la unidad derrotada si esta tiene una; el exotraje siempre deja lanzallamas y el robot siempre deja láser.
- Al recoger el chaleco, el jugador obtiene **3 cargas**; cada impacto consume una carga y reduce en **1 punto** el daño recibido. Si el daño queda en cero, el impacto activa la misma invulnerabilidad temporal de **1.1 s**.
- Las unidades con lógica de drops de vehículo (vehículos, OVNI y espectro) pueden soltar granadas con probabilidad `min(50%, 18% + 4% × rango)`. Recogerlas desbloquea el arma si aún no se posee y añade **2 cargas**.
- Los enemigos con lógica de drops de vehículo (vehículos, OVNI y espectro) dejan un dulce; puede ser especial de Ultra Instinto con probabilidad `min(30%, 15% + 2.5% × rango)`. Los rangos **4 o superior** pueden soltar un segundo dulce con **40%** de probabilidad.
- La munición que cae corresponde aleatoriamente a un arma que el jugador ya posee: pistola, escopeta, bazuca, granadas, ametralladora o lanzallamas. El láser no se elige para esos drops. Si aún no posee ninguna de esas armas, se elige pistola o escopeta con **50%** de probabilidad cada una.
- Cada drop de munición da **8 balas** para pistola, **5 cartuchos** para escopeta, **2 cohetes**, **2 granadas**, **30 balas** para ametralladora o **60 unidades de combustible** para lanzallamas. Las unidades terrestres a pie pueden soltar un dulce con probabilidad `min(65%, 12% + 9% × rango)`.
- Los drops duran **30 s** y se recogen automáticamente a menos de **27 unidades** del jugador. Las probabilidades son independientes: pueden aparecer varios tipos en una baja.

## Música y sonido

La música principal carga en bucle `assets/audio/umbral-loop.mp3`. Si no se puede cargar, se usa una alternativa sintetizada con **Web Audio**. En esa alternativa, cada paso dura aproximadamente **0.3846 s**; la melodía tiene **16 pasos** y se repite cada **6.15 s**. Los acordes cambian cada 16 pasos y recorren **4 grupos** en aproximadamente **24.61 s**. Las frecuencias de esos grupos, en Hz, son `[55, 65.41, 82.41]`, `[43.65, 55, 65.41]`, `[36.71, 43.65, 55]` y `[41.2, 49, 61.74]`; la melodía es `[220, silencio, 261.63, silencio, 293.66, silencio, 329.63, silencio, 392, silencio, 329.63, silencio, 293.66, silencio, 261.63, silencio]`. Los efectos se sintetizan con Web Audio e incluyen combate, disparos, explosiones, cambios y recolecciones de objetos, curación, dash, alerta, avisos de ataques y llegada de enemigos especiales.

## Reloj y actualización

- El reloj de la interfaz inicia a las **23:47** del **31 de octubre**.
- Avanza **un minuto de juego por cada segundo del tiempo de mundo**: `total = 47 + floor(elapsed)`, `minuto = total mod 60`, `hora = (23 + floor(total / 60)) mod 24`. El tiempo de mundo se ralentiza al **35%** mientras Ultra Instinto está activo.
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
