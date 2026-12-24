# Progresión, enemigos y recompensas

Los umbrales y probabilidades de este documento describen el prototipo y pueden cambiar durante el balanceo.

## Enemigos, puntaje y dificultad

### Niños

- Vida: **1**; velocidad de movimiento entre edificios: **34 unidades/s**. En cada edificio esperan un tiempo aleatorio de **2–5 s** antes de dirigirse a otro edificio cercano. Al atacar a un niño visible, el golpe daña al objetivo y hace huir a los demás niños visibles. Los grupos no asustados comparten destino y recorren juntos las puertas. Los niños asustados se alejan primero del jugador y, si este bloquea el camino, esperan a que se aparte; después regresan a **1.35×** su velocidad (**45.9 unidades/s**) y desaparecen con un desvanecido de **0.48 s** al alcanzar la entrada.
- El punto de salida se calcula como el centro horizontal del edificio (`edificio.x + ancho/2`) y **29 unidades** más abajo de `edificio.y`. Al huir, se desvanecen durante **0.48 s** al llegar a un radio de **4 unidades** de la puerta de su casa asignada. La aparición gradual dura **0.55 s**.
- Puntaje por derrota: **50**.
- Al tocar al jugador muestran el destello rojo de daño, sin reducir su vida.
- Drops independientes: dulce normal **68%** o inyección de Ultra Instinto **12%** (**80%** total; la inyección representa el **15%** de los drops de dulce); navaja **14%**. No sueltan armas de fuego, munición ni curaciones.
- El sistema intenta mantener una población objetivo `max(2, 7 - floor(kills / 3))`, donde `kills` cuenta todas las unidades derrotadas. Si está bajo el objetivo, cada paso intenta crear un niño con probabilidad `0.65 × Δt`, usando el tiempo de mundo.
- La probabilidad por paso equivale a una tasa esperada de **0.65 intentos/s** mientras falten niños para alcanzar el objetivo (tiempo medio aproximado entre intentos exitosos: `1 / 0.65 = 1.54 s`). El objetivo baja en una unidad por cada tres bajas totales hasta llegar a dos.
- La población de niños sigue reponiéndose hasta alcanzar su objetivo mientras sobreviva el jugador.

### Alerta y refuerzos policiales

- Al iniciar aparecen **6 policías a pie**, distribuidos por la cuadrícula de **8 × 6 cuadras**. Desde **1,500 puntos** la cobertura objetivo sube a **24**; desde **2,500** y hasta **4,999** se asegura **1 policía por cuadra** (**48**); desde **5,000** y hasta **19,999**, **2 por cuadra** (**96**); y desde **20,000**, el máximo de **3 por cuadra** (**144**), que se mantiene también desde **50,000 puntos**. La reposición rellena primero las cuadras menos cubiertas, con un intervalo de `max(0.45, 1.5 / (1 + score / 15,000))` segundos.
- Antes de la alerta, estos policías recorren rutas dentro de su cuadra y no atacan al jugador. Al conectarse el primer ataque, los policías que ya están en el mapa entran en persecución si el jugador está a menos de **2 cuadras**. Cualquier policía que entre a ese radio también lo persigue; al alejarse más de **3 cuadras**, abandona la persecución y vuelve a patrullar su cuadra asignada. No aparece una oleada por activar la alerta.
- La alerta se activa al conectar el primer golpe contra un enemigo. Si el jugador no inicia el combate, la policía no activa la persecución automáticamente.
- Los refuerzos se llaman por puntaje, no por tiempo: el primero aparece cuando el puntaje llega a **500** y cada siguiente llamado requiere **500 puntos adicionales** desde el puntaje del llamado anterior. Un mismo aumento de puntaje genera como máximo un llamado, para evitar oleadas repentinas tras derrotar una unidad de alto valor.
- Cada llamado trae **1 unidad**. El límite de refuerzos activos es `min(60, 6 + floor(score / 500))`; no cuenta los policías asignados a la cobertura de cuadras. Tanto los llamados como el límite dependen del puntaje, no del tiempo ni de las bajas por sí solas.
- Los refuerzos aparecen a **24 unidades** del borde visible, priorizando el frente de movimiento del jugador (**55%**) y sus dos flancos (**20% cada uno**); el lado opuesto tiene **5%**. Si no hay dirección de movimiento, el lado es aleatorio. El punto se elige con separación de los actores existentes para reducir apariciones amontonadas. Las patrullas de cobertura (inicial y reposición) y los niños nuevos tampoco aparecen dentro del rectángulo visible (margen de **24 unidades**; ver Mapa y población en el documento de balance).
- El rango disponible depende del puntaje actual. Entre los rangos habilitados, la selección es aleatoria ponderada según el rango y su frecuencia definida más abajo.

Los desbloqueos se evalúan en cada llamada de refuerzo; alcanzar un umbral habilita el rango para esa llamada, pero no genera una aparición inmediata por sí sola. Si el límite activo impide la llamada, se vuelve a intentar al derrotar otra unidad que mantenga alcanzado el puntaje requerido.

| Unidad | Puntaje mínimo para aparecer | Vida | Velocidad | Puntos al derrotarla | Intervalo de disparo | Velocidad del proyectil | Daño del proyectil | Daño de contacto |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Niño disfrazado | Desde el inicio | 1 | 34 | 50 | — | — | — | — |
| Policía | 0 | 3 | 58 | 250 | 1.45 s | 255 | 1 | 0 |
| Soldado | 1,500 | 6 | 74 | 600 | 1.05 s | 300 | 1 por perdigón | 1 |
| Patrulla | 4,000 | 8 | 92 | 1,300 | 1.20 s | 300 | 1 | 1 |
| Camioneta | 7,000 | 11 | 108 | 2,200 | 0.32 s | 370 | 1 | 1 |
| Tanque | 11,000 | 18 | 82 | 4,200 | 1.65 s | 370 | 2 en área | 2 |
| Helicóptero | 16,000 | 16 | 96 | 7,000 | ametralladora cada 0.96–1.21 s; cada cuarto ciclo usa cohete con 1.20 s de aviso | 410 (ametralladora); 330 (cohete) | 1; 2 en explosión | — |
| Soldado exotraje | 24,000 | 22 | 74 | 9,000 | 1.25–1.35 s | — | 1 por nube de llama | 2 |
| Robot | 35,000 | 34 | 62 | 14,000 | 2.10 s más 0.90 s de aviso | 780 | 2 | 2 |
| OVNI | 50,000 | 30 | 250 en ráfagas | 20,000 | 5 s; onda expansiva | — | 2 al jugador | — |
| Espectro | 70,000 | 1 (intangible) | 34 | 0 | Contacto cada 1.10 s | — | — | 1 |

Las ráfagas del OVNI duran **0.36–0.62 s**, se mueven a **1.7 veces su velocidad base** (**425 unidades/s** antes del ajuste de dificultad) y apuntan a puntos situados a una distancia nominal de **170–410 unidades** del jugador, limitada por los bordes del mapa.

Los tiempos de disparo de la tabla son base por rango; cada disparo de armas convencionales añade un aleatorio de **0–0.25 s** y la cadencia puede aumentar hasta **25%** mediante el factor `1 + min(0.25, log1p(elapsed / 120) × 0.06 + score / 90,000)`. La llama del exotraje añade **0–0.1 s**. La primera espera de cada policía es aleatoria entre **0.4 y 1.4 s**. Las unidades estándar disparan a **52–430 unidades**; el helicóptero ataca a menos de **620** y el robot prepara el láser a **70–900**. El láser del robot se extiende hasta el borde del mapa, tarda **0.90 s** en cargarse y permanece activo **0.90 s**; todo el tramo puede golpear al jugador. Soldados y unidades terrestres pesadas pueden causar daño de contacto a menos de **52 unidades**, con enfriamiento independiente de **0.85 s**; los policías normales y el helicóptero no dañan por contacto. Los ataques de contacto y los disparos pueden ocurrir durante el mismo acercamiento. El espectro daña a menos de **35 unidades** cada **1.1 s**. El daño recibido activa la invulnerabilidad de **1.1 s** del jugador.

La velocidad base de desplazamiento y la de los proyectiles permanecen fijas por rango. El movimiento y la frecuencia de disparo de policías, patrullas y OVNI pueden aumentar hasta **25%**; la velocidad de sus proyectiles puede aumentar hasta `sqrt(1.25)` (aproximadamente **12%**), según el factor de dificultad anterior. El aumento principal de dificultad viene de la cantidad de enemigos que aparecen. Las unidades terrestres con colisión sortean edificios y bases de faroles al ir hacia su objetivo y no se superponen entre sí; los aéreos mantienen separación entre sí y pueden cruzarse con unidades terrestres. El helicóptero ignora edificios, se aproxima cuando está a más de **210 unidades**, no retrocede al acercarse y gira gradualmente hacia el jugador. Ataca dentro de su rango vigente de **0–620 unidades**: usa un único temporizador para escoger entre una bala de ametralladora sin apuntador y, cada tercer ciclo, un cohete apuntado; en ese ciclo no dispara la bala normal. El cohete marca la posición del jugador, espera **1.20 s**, viaja a **330 unidades/s** y explota al llegar al punto con **2 puntos** de daño en un radio de **58 unidades**. La bala de ametralladora viaja a **410 unidades/s**. La patrulla dispara balas de pistola; policía lleva pistola; el soldado lleva escopeta; camioneta y helicóptero, ametralladora; soldado exotraje, lanzallamas; tanque, bazuca. El soldado exotraje aparece desde **24,000 puntos**; el robot gigante se desbloquea desde **35,000** y apunta un rayo láser durante **0.90 s** antes de disparar. Durante la carga, la línea punteada persigue al jugador a un máximo de **260 unidades/s** de tiempo de mundo y se fija **0.20 s** antes del disparo; el rayo conserva esa dirección al dispararse y su origen sigue el movimiento del robot durante los **0.90 s** que permanece activo. Desde **50,000 puntos**, después de aparecer un robot, se desbloquean los ovnis: se desplazan en ráfagas y su único ataque es una onda expansiva. La carga dura **0.62 s**; la onda se expande a **430 unidades/s** y daña al jugador con **2 puntos** si lo alcanza (el dash la esquiva), sin empujar a ningún enemigo. Cada OVNI derrotado deja una carga de onda expansiva. Al recogerla, el jugador puede activar una onda desde su posición con **R**; cada pickup permite un solo uso. La onda del jugador se expande a **620 unidades/s**, daña con **3 puntos** a los enemigos que alcanza, incluidos los niños, elimina espectros y no los empuja. Desde **70,000 puntos**, después de aparecer un OVNI, se desbloquean los espectros: aparecen dentro del campo de visión, emergen durante **0.9 s** y son intangibles a ataques normales; la onda del jugador los elimina. Persiguen y dañan por contacto, sin atacar a distancia. La selección ponderada conserva rangos anteriores tras desbloquear otros.

Las unidades más fuertes aparecen con menor frecuencia. Los pesos de selección aleatoria son: Policía **2.4**, Soldado **1.7**, Patrulla **1.4**, Camioneta **1.2**, Tanque **1.0**, Helicóptero **0.8**, Soldado exotraje **0.6**, Robot **0.4** y Espectro **0.4**. Los rangos se habilitan de forma escalonada según la tabla y los anteriores siguen disponibles en el sorteo. El primer helicóptero se garantiza al alcanzar **16,000 puntos**; después pueden aparecer más por selección ponderada. El primer robot se garantiza desde **35,000 puntos** tras aparecer un helicóptero; los siguientes entran al sorteo mientras las apariciones acumuladas de helicópteros superen a las de robots, con un máximo de **3 robots activos**. El primer OVNI se garantiza desde **50,000 puntos** después de aparecer un robot; tras destruirlo, otro queda habilitado **25 s** después y llega con la siguiente llamada de refuerzo por puntaje, si ya se alcanzó el umbral y no hay uno activo. Solo puede haber uno activo. Al destruirlo libera **3 tropas alienígenas** en el lugar: tienen **6 de vida**, igual que el soldado, una protección inicial contra daño de **1 s** y el mismo cooldown de disparo; persiguen al jugador hasta acercarse a **145 unidades** y disparan a menos de **480 unidades** cada **1.1 s**. Sus proyectiles luminosos persiguen al jugador girando hasta **2.4 rad/s**, viajan a **243 unidades/s** (la velocidad normal del jugador), hacen **1 punto** de daño y desaparecen a los **3 s**. Las tropas permanecen hasta ser derrotadas. Cada tropa derrotada da **500 puntos**. El primer espectro aparece desde **70,000 puntos** después de aparecer un OVNI. El OVNI y el espectro no sueltan armas; cada robot derrotado siempre deja un láser con **15 disparos**.

La llama del soldado exotraje ajusta su dirección a un máximo de **1.6 rad/s** (aproximadamente **92° por segundo**), para que no siga al jugador de forma instantánea. Este ajuste solo cambia el giro de la llama al seguir al jugador; conserva la cadencia de aparición (**1.25–1.35 s**) y la velocidad al caminar (**74 unidades/s**).

### Puntaje y drops de enemigos

- Puntaje total: `score_nuevo = score_actual + recompensa_del_enemigo`.
- El **rango** es el nivel numérico asignado a cada enemigo en la progresión (Policía = **0**, Soldado = **1**, Patrulla = **2**, y así sucesivamente). Las probabilidades normales son independientes y se calculan con ese nivel. La tabla muestra los porcentajes base; el drop de arma puede subir **10 puntos porcentuales por cada fallo consecutivo**, hasta **100%** tras 8 fallos. Ese aumento solo se aplica a enemigos con arma propia y mientras el jugador no posea armas de fuego; el cuchillo no cuenta. El contador se reinicia al caer un arma o al empezar la partida.

| Enemigo (rango) | Drop de arma | Munición o fallback si no hay arma elegible | Botiquín | Chaleco |
| --- | --- | --- | ---: | ---: |
| Niño | Navaja **14%** | — | — | — |
| Policía (**0**) | Pistola **28%** | **32%**; si no hay elegibles, pistola | **18%** | **10%** |
| Soldado (**1**) | Escopeta **31.5%** | **37.5%**; si no hay elegibles, escopeta | **22%** | **12.5%** |
| Patrulla (**2**) | **35%**; si cae, **50%** pistola / **50%** escopeta | **43%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **26%** | **15%** |
| Camioneta (**3**) | Ametralladora **38.5%** | **48.5%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **30%** | **17.5%** |
| Tanque (**4**) | Bazuca **42%** | **54%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **34%** | **20%** |
| Helicóptero (**5**) | Ametralladora **45.5%** | **59.5%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **38%** | **22.5%** |
| Soldado exotraje (**6**) | Lanzallamas **100%** | **65%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **42%** | **25%** |
| Robot (**7**) | Láser **100%** | **70.5%**; si no hay elegibles, pistola o escopeta al **50%** cada una | **46%** | **27.5%** |
| OVNI (**8**) | — | — | — | — |
| Espectro (**9**) | — | — | — | — |
| Tropa alienígena (**0**) | — | — | — | — |

- El drop de munición solo puede elegir armas que ya posee el jugador: pistola, escopeta, bazuca, granadas y ametralladora; el exotraje también puede elegir combustible de lanzallamas si el jugador ya posee uno. El láser queda excluido. Si el sorteo de munición tiene éxito pero no hay armas elegibles, entrega un arma con su carga inicial en vez de munición para un arma no poseída. Las cantidades son **8** balas de pistola, **5** cartuchos de escopeta, **3** cohetes, **2** granadas, **30** balas de ametralladora o **50** unidades de combustible. El OVNI y las tropas alienígenas no sueltan munición, botiquines ni chalecos.
- Al recoger el chaleco, el jugador obtiene **3 cargas**; cada impacto consume una carga y absorbe el golpe por completo; la vida solo recibe daño cuando el chaleco ya no tiene cargas. Se muestran como iconos de chaleco junto a los corazones. Si ya tiene las tres cargas, el chaleco permanece en el suelo y los iconos vibran al acercarse; si el daño queda en cero, el impacto activa la misma invulnerabilidad temporal de **1.1 s**. Al morir, se descartan las cargas restantes para que no aparezcan como protección disponible en la pantalla final.
- Enemigos con lógica de drops de vehículo (Patrulla, Camioneta, Tanque, Helicóptero, exotraje, Robot y OVNI) pueden dejar un dulce normal o una inyección de Ultra Instinto, según las probabilidades de la tabla siguiente. También pueden dejar una granada. Desde la Patrulla, se sortea además un dulce adicional. Cada granada desbloquea el arma si aún no se posee y añade **2 cargas**.

| Enemigo | Dulce normal | Inyección de Ultra Instinto | Dulce adicional | Granada |
| --- | ---: | ---: | ---: | ---: |
| Niño | **68%** | **12%** | — | — |
| Policía (**0**) | **8%** | — | — | — |
| Soldado (**1**)| **14%** | — | — | — |
| Patrulla (**2**) | **24%** | **6%** | **10%** | **26%** |
| Camioneta (**3**) | **25.2%** | **7.3%** | **15%** | **30%** |
| Tanque (**4**) | **26.25%** | **8.75%** | **20%** | **34%** |
| Helicóptero (**5**) | **27.2%** | **10.3%** | **25%** | **38%** |
| Soldado exotraje (**6**) | **28%** | **12%** | **30%** | **42%** |
| Robot (**7**) | **28%** | **12%** | **35%** | **46%** |
| OVNI (**8**) | **28%** | **12%** | **40%** | **50%** |
| Espectro (**9**) | — | — | — | — |
| Tropa alienígena (**0**) | **8%** | — | — | — |

- En vehículos, el dulce normal o la inyección se sortean como un drop principal con probabilidad `min(40%, 30% + 2.5% × (rango - 2))`; la inyección queda limitada a **12%** y el resto de esa probabilidad corresponde al dulce normal. El dulce adicional y la granada se sortean por separado. La probabilidad de dulce normal para unidades que no son vehículos usa `min(50%, 8% + 6% × rango)`. Así, ningún enemigo supera el **80%** total de drop de dulce o inyección de los niños; incluso con el drop adicional, el máximo posible para un vehículo es **64%**. El Espectro no suelta ningún objeto. El OVNI libera siempre **3 tropas alienígenas** y deja una carga de onda; las tropas conservan su probabilidad de dulce normal, pero no sueltan munición, botiquines ni chalecos.
- Los drops duran **30 s** y se recogen automáticamente a menos de **27 unidades** del jugador. Las probabilidades son independientes: pueden aparecer varios tipos en una baja.
