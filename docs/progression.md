# Progresión, enemigos y recompensas

Los umbrales y probabilidades de este documento describen el prototipo y pueden cambiar durante el balanceo.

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
| Patrulla | 1,200 | 8 | 92 | 1,300 | 1.20 s | 300 | 1 | 1 |
| Camioneta | 2,000 | 11 | 108 | 2,200 | 0.32 s | 370 | 1 | 1 |
| Tanque | 3,200 | 18 | 82 | 4,200 | 1.65 s | 370 | 2 en área | 2 |
| Helicóptero | 4,500 | 16 | 96 | 7,000 | ametralladora cada 0.96–1.21 s; cada cuarto ciclo usa cohete con 1.20 s de aviso | 410 (ametralladora); 330 (cohete) | 1; 2 en explosión | — |
| Soldado exotraje | 7,000 | 22 | 74 | 9,000 | 1.25–1.35 s | — | 1 por nube de llama | 2 |
| Robot | 11,000 | 34 | 62 | 14,000 | 2.10 s más 0.90 s de aviso | 780 | 2 | 2 |
| OVNI | 18,000 | 30 | 250 en ráfagas | 20,000 | 5 s; onda expansiva | — | 2 al jugador | — |
| Espectro | 30,000 | 1 (intangible) | 34 | 0 | Contacto cada 1.10 s | — | — | 1 |

Los tiempos de disparo de la tabla son base por rango; cada disparo de armas convencionales añade un aleatorio de **0–0.25 s** y la cadencia puede aumentar hasta **25%** mediante el factor `1 + min(0.25, log1p(elapsed / 120) × 0.06 + score / 90,000)`. La llama del exotraje añade **0–0.1 s**. La primera espera de cada policía es aleatoria entre **0.4 y 1.4 s**. Las unidades estándar disparan a **52–430 unidades**; el helicóptero ataca a menos de **620** y el robot prepara el láser a **70–900**. El láser del robot se extiende hasta el borde del mapa, tarda **0.90 s** en cargarse y permanece activo **0.90 s**; todo el tramo puede golpear al jugador. Por debajo de **52 unidades** puede haber daño de contacto, con enfriamiento de **0.85 s**. El daño recibido activa la invulnerabilidad de **1.1 s** del jugador.

La velocidad base de desplazamiento y la de los proyectiles permanecen fijas por rango. El movimiento y la frecuencia de disparo de policías, patrullas y OVNI pueden aumentar hasta **25%**; la velocidad de sus proyectiles puede aumentar hasta `sqrt(1.25)` (aproximadamente **12%**), según el factor de dificultad anterior. El aumento principal de dificultad viene de la cantidad de enemigos que aparecen. Los enemigos terrestres no se superponen entre sí; los aéreos mantienen separación entre sí y pueden cruzarse con unidades terrestres. El helicóptero ignora edificios, se aproxima cuando está a más de **210 unidades**, no retrocede al acercarse y gira gradualmente hacia el jugador. Ataca dentro de su rango vigente de **0–620 unidades**: usa un único temporizador para escoger entre una bala de ametralladora sin apuntador y, cada tercer ciclo, un cohete apuntado; en ese ciclo no dispara la bala normal. El cohete marca la posición del jugador, espera **1.20 s**, viaja a **330 unidades/s** y explota al llegar al punto con **2 puntos** de daño en un radio de **58 unidades**. La bala de ametralladora viaja a **410 unidades/s**. La patrulla dispara balas de pistola; policía y sargento también llevan pistola; el soldado lleva escopeta; camioneta y helicóptero, ametralladora; soldado exotraje, lanzallamas; tanque, bazuca. Los soldados exotraje aparecen desde **7,000 puntos**; el robot gigante se desbloquea desde **11,000** y apunta un rayo láser durante **0.90 s** antes de disparar. Durante la carga, la línea punteada persigue al jugador a un máximo de **260 unidades/s** de tiempo de mundo y se fija **0.20 s** antes del disparo; el rayo conserva esa dirección al dispararse y su origen sigue el movimiento del robot durante los **0.90 s** que permanece activo. Desde **18,000 puntos**, después de aparecer un robot, se desbloquean los ovnis: se desplazan en ráfagas y su único ataque es una onda expansiva. La carga dura **0.62 s**; la onda se expande a **430 unidades/s** y daña al jugador con **2 puntos** si lo alcanza (el dash la esquiva), sin empujar a ningún enemigo. Cada OVNI derrotado deja una carga de onda expansiva. Al recogerla, el jugador puede activar una onda desde su posición con **R**; cada pickup permite un solo uso. La onda del jugador se expande a **620 unidades/s**, daña con **2 puntos** a los enemigos que alcanza, incluidos los niños, elimina espectros y no los empuja. Desde **30,000 puntos**, después de aparecer un OVNI, se desbloquean los espectros: aparecen dentro del campo de visión, emergen durante **0.9 s** y son intangibles a ataques normales; la onda del jugador los elimina. Persiguen y dañan por contacto, sin atacar a distancia. La selección ponderada conserva rangos anteriores tras desbloquear otros.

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
