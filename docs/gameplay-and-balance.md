# Controles, mundo, sistemas y balance

Este documento describe las reglas actuales del prototipo. Los valores son parámetros vigentes, no cifras finales. Si el código y esta documentación difieren, verifica primero la implementación y registra aquí la decisión acordada.

## Controles actuales

| Acción | Control |
| --- | --- |
| Moverse | W, A, S, D por defecto (configurable); diagonales combinando teclas |
| Apuntar | Posición del mouse |
| Atacar / disparar | Clic izquierdo; los puños y la navaja atacan una vez por pulsación, las armas de disparo pueden mantenerse |
| Autoapuntar | Mantener clic derecho; sigue disponible sin carga de Ultra Instinto |
| Ultra Instinto | Mantener Shift (configurable) cuando haya carga |
| Dash | Espacio (configurable); inicia en la última dirección de movimiento y se puede redirigir mientras dura |
| Consumir dulce | E (configurable) |
| Usar onda expansiva (un solo uso por pickup) | R (configurable) |
| Cambiar arma | Rueda del mouse o teclas 1–9 (fijas); solo armas cuerpo a cuerpo o con munición |
| Curarse | Q (configurable) |
| Pausar | Escape (fija) o `P` (configurable) en la versión web y Godot |

### Configuración de teclas (Godot)

AJUSTES → CONTROLES permite reasignar mover (arriba, izquierda, abajo, derecha), dash, dulce, curarse, onda expansiva, Ultra Instinto y pausa. Al pulsar una acción, la siguiente tecla queda asignada; `Esc` cancela. Si otra acción ya usa esa tecla, ambas intercambian teclas. Las teclas `Esc`, `Enter`, `F3`, `O`, `F11` y `1`–`9`, y los botones del mouse, son fijas. Los textos de la guía y de las indicaciones usan las teclas vigentes. **RESTABLECER TECLAS** devuelve las predeterminadas.

### Selector de armas (Godot)

El panel de armas muestra siempre todas las armas obtenidas. La rueda del mouse y las teclas `1`–`9` solo eligen puños, la navaja (si se tiene) y las armas de fuego con munición; un arma sin munición sigue en el panel, con el nombre atenuado y el contador en rojo, pero no se puede seleccionar. Si el arma equipada se queda sin munición, el ataque usa los puños hasta que se cambie de arma. Al recoger un arma nueva o munición, su fila parpadea unos instantes; no se muestran textos a la derecha de las armas.

### Indicaciones contextuales (Godot)

Aparecen sobre la guía de controles, una a la vez durante 6 s (hasta 3 en cola), la primera vez que surge una mecánica: dash (a los 8 s si aún no se usó), autoapuntado (al conectar el primer golpe), cambio de arma, dulce, botiquín, chaleco, Ultra Instinto, onda expansiva, arma sin munición y energía agotada. Usar la mecánica antes del aviso la marca como aprendida. Se guardan entre partidas, no aparecen en la sala de pruebas y se desactivan o reinician en AJUSTES → CONTROLES. La guía permanente muestra solo mover, atacar, autoapuntar, dash y pausa.

### Récords (Godot)

Las partidas normales conservan las 5 mejores (puntaje, tiempo resistido y bajas) en un archivo propio del usuario. Se ordenan por puntaje y, con igualdad, por tiempo; una partida sin puntos no cuenta y la sala de pruebas no registra. La lista solo se ve en la pantalla de derrota (el menú principal no la muestra ni tiene botón de récords), que marca la partida actual y avisa **¡NUEVO RÉCORD!** o su posición.

Al iniciar la partida, el jugador mira hacia el frente de la escena. La velocidad diagonal se normaliza para que no supere la velocidad cardinal. El mouse sirve para apuntar independientemente del movimiento. Mantener clic permite repetir ataques de armas de disparo al terminar cada enfriamiento; los puños y la navaja requieren una nueva pulsación.

En Godot de escritorio, el menú de pausa permite reiniciar la partida, que conserva el modo actual (supervivencia o sala de pruebas), o salir al menú principal, que descarta la partida en curso.

## Mapa y cámara

- Tamaño nominal: **5,120 × 3,840 unidades**.
- Cuadra: **640 × 640 unidades**.
- Ancho de calle: **132 unidades**.
- Generación actual: **8 columnas × 6 filas = 48 cuadras**; cada cuadra crea cuatro edificios (tres casas y una tienda): **192 edificios**. Se muestran con tejados cenitales; no se generan árboles ni autos (`cars` queda vacío).
- Las farolas no tienen hitbox; jugador, peatones y vehiculos las atraviesan.
- Los edificios miden **136 × 140 unidades** y mantienen sus colisiones y salidas para el comportamiento de los niños. La colisión superior del jugador comienza **24 unidades** debajo del borde del tejado; la de los peatones comienza a **20 unidades**. La fachada completa se dibuja delante cuando el sprite entra en la zona superior del edificio; en peatones se compara con sus pies visibles y en vehículos centrados se comparan los pies visuales, y el robot comparte el ancla de profundidad del exotraje para mantener el mismo orden al solaparse. La capa de cada fachada sigue la profundidad local de su casa: los actores al norte quedan detrás y los que pasan al sur se ven delante, aunque otro actor active la fachada. Así, la cabeza o la parte alta del vehículo puede sobresalir por encima mientras el resto queda detrás de la casa. Todos los objetos visibles del mundo, incluidas balas, rayos, efectos y recogibles, siguen la profundidad de su posición visual frente a casas y farolas; las excepciones que quedan siempre delante son el OVNI, el helicóptero, sus disparos y las balas de aliens terrestres. El fuego del lanzallamas queda encima de otros objetos y detrás de casas y farolas cuando su efecto cruza por detrás. La interfaz queda excluida. Este ajuste de profundidad y colisión en Godot difiere intencionalmente de la versión web.
- Los límites transitables se calculan con `streetEnd(size) = max(size, floor((size - 1) / 640) * 640 + 132)`. En esta configuración quedan en **5,120 × 3,840 unidades**, iguales al tamaño nominal.
- Las colisiones consideran los edificios mediante límites aproximados a partir de la silueta del tejado y una huella cuadrada de **22 × 22 unidades** bajo cada farola. El jugador usa una huella cuadrada de medio lado **5 unidades** sobre los pies, situados **12 unidades** debajo del punto de movimiento; los peatones terrestres usan huellas cuadradas bajo los pies, con medio lado de **12 unidades** para niños y **15** para policías; los vehículos usan el valor de colisión de su rango, incluido el robot, que conserva medio lado **38 unidades**, y comparten la colisión de farolas. El borde del mapa se mide con esos mismos pies: el círculo de **5 unidades** debe quedar dentro de `0…MAP` por los cuatro lados, de modo que nadie, ni el jugador ni niños ni policías, pueda salirse por abajo con el sprite. Los vehículos terrestres usan el borde con su radio de colisión; los enemigos aéreos y el espectro ignoran edificios, pero se mantienen dentro del mapa a una distancia de su radio de actor. La colisión peatonal con la parte norte de las casas se adelanta para que el rostro quede por encima de la fachada y los pies por detrás. El jugador usa radio **13** para impactos radiales; sus márgenes laterales en los bordes son **9 × 13**. Los vehículos conservan radios de **21 unidades** para los comunes y **27** para el tanque.
- Al iniciar, cada cuadra genera al menos **2 grupos** de niños (se generan **2**, **3** o **4** con probabilidades **50%**, **35%** y **15%**; promedio **2.65 grupos por cuadra**). Cada grupo contiene **1**, **2** o **3** niños (probabilidades **3%**, **42%** y **55%**; promedio **2.52 niños por grupo**); el primer grupo de la primera cuadra siempre tiene **3 niños**. Se alinean lado a lado frente a la puerta con **34 unidades** de separación; si una farola o fachada bloquea esa posición, buscan un punto libre cercano sin superponerse. En las **48 cuadras**, el promedio esperado es de **aproximadamente 321 niños** en **127 grupos**. Los grupos comparten el siguiente edificio que visitan y caminan hacia su puerta en paralelo; esperan frente a la entrada **2–5 s** antes de dirigirse a otro de hasta **6** edificios cercanos (a no más de **1,280 unidades**), excluyendo el actual y el anterior. Las paradas se mantienen lado a lado frente a la entrada, evitando las paredes y sin quedar uno sobre otro. Se eligen edificios de cada cuadra sin limitarse a los que están en pantalla. La casa asignada se elige entre las casas situadas a **2–4 cuadras** del edificio inicial; si no hay candidatas, se elige la más lejana disponible. Al atacar a un niño visible, el golpe daña al objetivo y hace huir a casa a los demás niños que estén en pantalla; los lejanos mantienen su rutina hasta que el jugador ataque a un niño cerca de ellos. Los niños se alejan del jugador y esperan si este bloquea su ruta a casa; si una colisión obstruye el paso, buscan rodearla y recalculan la ruta. Solo entran al alcanzar la puerta (a **4 unidades**, o a **30** si otro niño la ocupa y los tiene encimados) y se desvanecen durante **0.48 s**. Mientras un niño está amontonado, la espera en casa sigue corriendo; si no puede apartarse (por ejemplo, encajonado en una puerta), retoma su rutina en lugar de empujar sin avanzar. Si un niño que quiere avanzar pasa **1 s** sin alejarse más de **8 unidades** de un mismo punto (por ejemplo, dos niños cara a cara en el pasillo de una puerta), atraviesa a los demás niños durante **1.5 s**. Los niños que llegan durante la partida salen de casas **fuera de la vista** (a **24 unidades** del borde visible) y a lo sumo a media diagonal de la vista más **480 unidades** del jugador. La aparición gradual dura **0.55 s**.
- Al iniciar hay **6 policías a pie** repartidos por las **48 cuadras** de la ciudad. La primera agresión conectada activa la alerta. Cada policía dentro de **2 cuadras** persigue al jugador; si la distancia supera **3 cuadras**, vuelve a patrullar su cuadra asignada. La cobertura sube a **1 policía por cuadra** desde 2,500 puntos, **2** desde 5,000 y **3** desde 20,000. La reposición rellena primero las cuadras menos cubiertas, con un intervalo de `max(0.45, 1.5 / (1 + score / 15,000))` segundos. Las patrullas iniciales y las de reposición solo aparecen fuera del rectángulo visible, a **24 unidades** más su radio del borde; si no hay un punto libre fuera de la vista, esa aparición se omite y se reintenta. Los nuevos refuerzos aparecen fuera del rectángulo visible, a **24 unidades** del borde, cuando se alcanzan hitos de puntaje (el espectro es la excepción: aparece dentro de la vista). La dirección de movimiento del jugador determina el lado preferido: **55%** al frente, **20%** a cada flanco y **5%** al lado opuesto; sin movimiento, el lado es aleatorio. Cada punto se valida evitando edificios. El sistema intenta hasta **100** posiciones por punto y hasta **32** puntos para separar a los actores; si no encuentra espacio libre, conserva el mejor candidato.
- Para ubicar salidas de nuevos niños, se prefieren edificios entre **150 y 720 unidades** del jugador; si no hay candidatas válidas, se elige entre todos los edificios.

## Jugador y recursos

Al comenzar una partida, el jugador aparece en `(MAP.width / 2, MAP.height / 2)`, es decir, **(2,560; 1,920)** unidades; tiene **5/5 de vida**, **100/100 de energía**, **0 puntos**, **0 dulces**, **0 curaciones**, **0 munición** y solo los puños.

### Vida

- Vida inicial y máxima: **5 unidades**, presentadas como corazones.
- Los golpes reducen la vida solo cuando el jugador ya no tiene cargas de chaleco. No recibe daño durante el dash (**0.19 s**) ni durante **1.1 s** después de un impacto.
- El jugador colisiona físicamente con enemigos terrestres vivos y niños vivos usando huellas cuadradas alineadas a sus pies y al tamaño de colisión de cada actor; el jugador usa el pie visual, **20 unidades** bajo su punto de movimiento, mientras el robot conserva su huella cuadrada anterior. Puede deslizarse por el eje libre al topar con uno. Los enemigos terrestres también se detienen al intentar entrar en las huellas cuadradas del jugador; enemigos aéreos, intangibles y derrotados no bloquean el paso. Esta colisión física en Godot difiere intencionalmente de la versión web.
- La partida termina al llegar a **0** de vida. La ficción y la pantalla final lo presentan como que la policía alcanzó al protagonista.
- Un botiquín guardado restaura hasta **2 unidades**. La curación real es `min(2, vida máxima - vida actual)`, así que no puede superar cinco corazones.
- Se pueden guardar hasta **3 botiquines** y solo se consumen al pulsar Q cuando falta vida. Un botiquín excedente permanece en el suelo y puede recogerse después de usar uno.
- Los oficiales normales no dañan al jugador por contacto; sus balas hacen **1** de daño. Los soldados, los vehículos comunes y las unidades pesadas conservan el daño de contacto indicado por su rango. Los policías a pie y los vehículos pueden disparar dentro de su alcance incluso a menos de **52 unidades**; el enfriamiento de contacto es independiente del de disparo. El espectro daña a menos de **35 unidades** cada **1.1 s**. El OVNI ataca con su onda, que hace **2** de daño.

### Energía

- Energía inicial y máxima: **100**.
- La energía no se regenera en el mismo paso en que se gasta. Tras gastar energía, espera **0.20 s** si conserva energía; al llegar a **0**, la pausa es de **0.80 s**. Después regenera **15 unidades por segundo**, limitada a 100, o **40** durante el frenesí.
- Fórmula de regeneración: tras la pausa de **0.20 s** (o **0.80 s** si se vació), `E_nueva = min(100, E_actual + tasa × Δt)`, con tasa de **15** en estado normal y **40** durante el frenesí. Recuperar de cero a 100 tarda aproximadamente **6.67 s** en estado normal, más la pausa tras el último gasto; durante el frenesí tarda **2.5 s**, más la pausa.
- Usar un dulce activa el frenesí y restaura la energía al máximo (**100**).
- Los disparos consumen munición, no energía. Un arma de disparo sin munición usa el golpe de puños, que sí cuesta energía.

### Dulces y Frenesí

- El dulce se añade al inventario al tocarlo; se activa manualmente con E.
- Duración: **14 s**. No se puede activar otro dulce mientras el efecto sigue activo, salvo cuando la energía llega a **0**; entonces se permite consumir otro dulce para restaurarla. El HUD lo llama **Frenesí**.
- Usar un dulce restaura la energía a **100** y activa el frenesí durante **14 s**. Mientras dura, la regeneración sube de **15** a **40 unidades/s**.
- Mientras Ultra Instinto está activo, el temporizador del Frenesí también avanza al **35%** de su velocidad normal, igual que el resto del tiempo de mundo.
- El dash cuesta hasta **23** unidades en modo normal y **18.4** durante el frenesí. Si queda energía positiva pero menos que el costo, el dash se permite y consume lo disponible hasta dejar la barra en **0**; con energía en cero no se puede usar. Los puños y la navaja cuestan **8** normalmente (**6.4** con frenesí).
- Durante el frenesí, el dash y los ataques que gastan energía cuestan el **80%** de su costo normal. Así se conserva un gasto visible de energía.
- Durante el frenesí, la velocidad de movimiento y del dash aumenta **25%**: de **243** a **303.75 unidades/s** al caminar y de **690** a **862.5 unidades/s** durante el dash. El enfriamiento de ataque no cambia.
- El indicador **Frenesí** muestra una barra de duración decreciente y un resplandor difuminado en los bordes de la pantalla. En Godot el jugador también muestra un aura ámbar bajo los pies, chispas de azúcar que suben y un leve tinte cálido (ajuste **Aura de Frenesí en el jugador**, independiente del resplandor de pantalla).
- Los contadores de dulces, ondas expansivas y curaciones aparecen en el HUD únicamente mientras el jugador tenga al menos una unidad de ese recurso.
- La animación de puños y disparo dura **0.16 s**; el tajo de navaja dura **0.28 s** y tiene un arco visual distinto. El golpe de puños dibuja un arco curvo de tres capas (marrón, ámbar y crema) que barre ±0.34 rad delante del jugador, con la misma forma y colores que la versión web. La animación no depende del enfriamiento. Puños y navaja dan un golpe por pulsación en web y Godot; mantener el botón no los repite. Las armas de disparo sí pueden repetir mientras se mantiene el clic.

### Ultra Instinto

- Se carga al recoger dulces especiales; cada uno aporta hasta **45** puntos a una barra de **100**. El exceso se descarta cuando la barra está llena. Mantener **Shift** activa el efecto y consume **8 puntos/s**; una barra completa dura **12.5 s**.
- El mundo se actualiza al **35%** de su velocidad normal: enemigos, patrullas, proyectiles enemigos y temporizadores se ralentizan. El movimiento, ataques, proyectiles y regeneración de energía del jugador conservan su velocidad normal.
- El autoapuntado es independiente de este efecto y se activa al mantener **clic derecho**, aunque la barra esté vacía. Selecciona el objetivo visible más cercano, mueve la mira sobre él y pasa al siguiente cuando el actual cae. Mientras apunta, la velocidad del jugador baja **15%**. El jugador sigue atacando manualmente con clic izquierdo.
- Al recoger un dulce especial, la barra aparece debajo de **Frenesí**; se oculta cuando se agota la carga. Mientras Ultra Instinto está activo, añade un resplandor morado difuminado alrededor de los bordes de la pantalla. El resplandor se mantiene visible al pausar la partida.
- Mientras Ultra Instinto está activo, al caminar o hacer dash aparecen siluetas completas del jugador con tintes cian, azul, violeta y magenta. Las copias siguen la trayectoria con poses distintas, permanecen hasta **1 s** y se desvanecen gradualmente desde las más alejadas. El efecto visual no cambia el movimiento ni el daño.
- Por cada **100 puntos de carga de Ultra Instinto consumidos**, se fija al azar si habr� un destello (probabilidad **50%**) y un punto de carga en el que podr�a comenzar. Al llegar a ese punto, solo puede activarse si al menos el **75%** de los NPCs dentro del �rea central del campo visual son ni�os; adem�s, debe quedar carga suficiente para completar su duraci�n. El �rea central es un rect�ngulo que cubre el **60% del ancho** y el **60% de la altura** de la vista. Si se activa, la selecci�n para revelar se hace entre todos los ni�os dentro de la vista completa: afecta como m�nimo al **75%** (redondeando hacia arriba) y como m�ximo a todos, conservando la distribuci�n aleatoria original entre las cantidades permitidas. El destello dura **0.75 s**: la pausa antes de transformarse dura **0.1165 s**, la transformaci�n a disfraz tarda unos **0.066 s**, los ni�os permanecen revelados **0.38 s** y la transformaci�n de regreso tarda unos **0.188 s**. La ruptura conserva la atenuaci�n de **-50 dB** respecto al canal de efectos (`REALITY_FLASH_ATTENUATION_DB`); durante la realidad revelada la escena vuelve a sus colores normales. El HUD queda intacto y el destello no altera movimiento, colisiones ni controles.

## Ataque y armas

El ataque cuerpo a cuerpo selecciona el enemigo más cercano que esté dentro del alcance y delante del personaje. La comprobación direccional actual es `(dirección al objetivo · dirección de mirada) > -0.05`, es decir, permite un arco frontal ligeramente mayor que 180°.

`rate` es el tiempo entre ataques, en segundos. Se mantiene igual durante el frenesí.

El giro visual de la navaja recorre solo **0.44 rad** durante su animación para mantener el tajo cerca de la dirección apuntada. En Godot el tajo se dibuja 1.8 veces más grande que en la web y 26 unidades por delante del jugador para que se lea con claridad.

| Arma | Tipo | Da�o por impacto | Alcance | Ritmo | Munici�n inicial | Da�o total inicial | Energ�a |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Pu�os | Cuerpo a cuerpo | 1 | 43 | 0.34 s | � | No fijo | 8 |
| Navaja | Cuerpo a cuerpo | 2 | 65 | 0.38 s | � | No fijo | 8 |
| Pistola | Disparo | 2 | 340 | 0.52 s | 8 balas | 16 | Sin coste al disparar |
| Escopeta | Disparo disperso, 5 perdigones | 1 por perdig�n | 195 | 0.90 s | 5 cartuchos | 25 si impactan los 5 perdigones | Sin coste al disparar |
| Bazuca | Explosivo en �rea | 9 directo | 520 | 1.05 s | 3 cohetes | 27 de da�o directo | Sin coste al disparar |
| Granadas | Explosivo arrojadizo en �rea (radio 140) | 8 | 300 | 0.75 s | 2 cargas | 16 | Sin coste al lanzar |
| Ametralladora | Disparo r�pido | 2 | 420 | 0.105 s | 30 balas | 60 | Sin coste al disparar |
| Rayo l�ser | Rayo sostenido hasta el borde mientras se mantiene el clic | 3 cada 0.3 s por objetivo | Borde del mapa | 1 carga cada 0.3 s | 15 cargas | 45 por objetivo | Sin coste al disparar |
| Lanzallamas | Nube c�nica continua mientras se mantiene el clic | 2 cada 0.1 s por objetivo | 130 | 1 unidad de combustible cada 0.1 s | 50 unidades | 100 por objetivo | Sin coste al disparar |

Las armas de disparo y arrojadizas requieren munición; solo puños y navaja gastan energía al atacar. Pistola, escopeta, bazuca, granadas y ametralladora usan proyectiles; la escopeta lanza cinco perdigones, cada uno dibujado como una sola bolita, en un abanico de **0.56 rad**. La bazuca hace **9 de daño**, alcanza **520** unidades, trae **3 cohetes** y explota en un radio de **58**; las granadas hacen **8 de daño**, alcanzan **300** unidades, traen **2 cargas** y explotan en un radio de **140** solo al impactar con actores o edificios. La bazuca y las granadas solo detonan al impactar con actores o edificios. La bazuca y las granadas del jugador siguen volando al superar su alcance; detonan al impactar con actores, edificios o el borde del mapa. Las explosiones del jugador dañan a los enemigos dentro del radio con `max(1, round(daño × (1 - distancia / radio)))`. En Godot cada explosión dibuja 22 partículas como el prototipo web (ajuste **Explosiones con partículas**; apagado, usa el sprite expandido).

Mientras se mantiene el clic, el láser del jugador extiende un rayo brillante hasta el borde del mapa a velocidad lineal fija (alcanza el borde opuesto en hasta **0.35 s**) y lo conserva hasta soltar el botón o agotar las **15 cargas**. Consume una carga al activarse y otra cada **0.3 s**, por lo que las quince cargas permiten sostenerlo unos **4.2 s** desde el disparo inicial; cada enemigo alcanzado recibe **3 puntos** de daño como máximo cada **0.30 s** (**10 por segundo** a cada enemigo del rayo, que atraviesa a todos los de su línea). El robot muestra durante la carga una mira láser punteada. El lanzallamas mantiene una sola nube de fuego mientras se sostiene el clic; crece hasta su alcance durante **0.12 s**, sigue al jugador y a su mira, y alcanza hasta **130 unidades**. Hace **2 puntos** de daño cada **0.1 s** a cada enemigo dentro del cono (**20 por segundo**) y consume una unidad de combustible en ese mismo intervalo; las **50 unidades** permiten mantenerlo activo unos **4.9 s** desde el disparo inicial. Desaparece al soltar el botón o quedarse sin combustible. El exotraje lanza nubes de **0.78 s** que siguen su movimiento y espera **1.25–1.35 s** antes de la siguiente. Referencia de daño por segundo contra un solo enemigo: pistola 3.8, escopeta 5.6 (con los cinco perdigones), bazuca 8.6, ametralladora **19.0**, láser **10** (atraviesa) y lanzallamas **20** (a corta distancia y sobre todos los enemigos del cono): el fuego supera por poco a la ametralladora y el láser queda entre las armas medias y ella. Al quedarse sin munición, el siguiente ataque usa los puños: daño **1**, alcance **43**, coste **8** y enfriamiento de **0.34 s**.

El jugador empieza con puños. Recoger una pistola añade **8 balas**, una escopeta **5 cartuchos**, una bazuca **3 cohetes**, granadas **2 cargas**, una ametralladora **30 balas** y un lanzallamas **50 unidades de combustible**. Cada policía armado que no suelta su arma suma **10 puntos porcentuales** a la probabilidad del siguiente (hasta garantizarla tras **8** fallos seguidos; la cuenta se reinicia al soltar un arma y al empezar una partida), de modo que las rachas largas sin armas no pasan de nueve policías. Cada soldado exotraje derrotado suelta un lanzallamas con **50 unidades de combustible**; cada robot gigante derrotado suelta siempre un rayo láser con **15 disparos**. Los drops aleatorios de munición eligen entre las armas que ya posee el jugador: pistola, escopeta, bazuca, granadas y ametralladora. Solo el exotraje puede soltar combustible de lanzallamas; el láser queda excluido de estos drops. Si no posee ninguna de las armas elegibles para munici�n, el drop entrega un arma con su carga inicial en vez de munici�n: Polic�a entrega pistola, Soldado escopeta y los dem�s enemigos eligen una de esas dos con **50%** de probabilidad cada una. Recoger un arma nueva la añade al inventario sin equiparla automáticamente. La rueda cambia entre armas obtenidas; las teclas **1–9** las seleccionan directamente.

Los proyectiles y las armas terrestres chocan con las casas; los proyectiles explosivos detonan al impactar y los rayos laser se detienen en la primera casa. Los proyectiles del helicoptero, el OVNI y las tropas alienigenas atraviesan los edificios. En Godot, el helic�ptero se acerca hasta **120 unidades** del jugador antes de detenerse, una diferencia intencional respecto a la versi�n web. Dispara tres trazadoras antes de cada cohete dirigido; sus disparos normales tienen un intervalo de **0.80�1.05 s** con dificultad base. Los proyectiles comunes del jugador chocan con un enemigo cuando sus centros quedan a menos de **20 unidades**; los rayos y disparos láser comprueban la distancia al segmento del rayo con radios de **26 unidades** para enemigos y **22** para el jugador. Los proyectiles policiales se comprueban contra el segmento recorrido en cada paso: alcanzan al jugador a menos de **22 unidades**, o **30** para cohetes. Las balas de **Policía**, **Soldado**, **Patrulla** y **Camioneta** chocan con los edificios y desaparecen al impactarlos. Las balas del jugador de **Pistola**, **Escopeta** y **Ametralladora** también chocan con los edificios. Las balas policiales lentas que no sean de escopeta (velocidad base de hasta **300**) y las balas de ametralladora persisten hasta impactar un enemigo o edificio, o salir del mapa. Los perdigones de escopeta y los demás proyectiles se eliminan al salir de los límites transitables o al agotar su alcance. La pistola y la ametralladora del jugador no tienen alcance máximo de proyectil: sus balas persisten hasta impactar un enemigo o edificio, o salir del mapa; los **340** y **420** de sus tablas corresponden a su alcance de ataque.

## Reloj y actualización

- El reloj de la interfaz inicia a las **23:47**.
- Avanza **un minuto de juego por cada segundo del tiempo de mundo**: `total = 47 + floor(elapsed)`, `minuto = total mod 60`, `hora = (23 + floor(total / 60)) mod 24`. El tiempo de mundo se ralentiza al **35%** mientras Ultra Instinto está activo.
- El ciclo de actualización limita cada `Δt` a **0.04 s**: `Δt = min(0.04, (ahora - anterior) / 1000)`. Si un cuadro tarda más de 40 ms, el tiempo excedente no se añade a esa actualización.

### Separaci�n y recorridos de los ni�os (Godot)

Los niños pueden chocar y pasar unos sobre otros. Ya no intentan separarse mediante empujones. Al encontrarse, cada uno se desplaza hasta **21 unidades** hacia lados opuestos para ceder el paso, respetando la colisión de casas y farolas; después retoma su recorrido original. Un niño o grupo que se acerca (a menos de **140 unidades**) a una casa donde ya espera otro niño ajeno sigue caminando hacia la casa libre más cercana; si las casas cercanas est�n ocupadas, busca una casa libre m�s lejos; mientras todas est�n ocupadas, contin�a hacia otra puerta y la vuelve a comprobar al acercarse, sin quedarse esperando en una casa ocupada. Las apariciones nuevas descartan casas donde ya espera otro ni�o. Mantienen una cuadrícula de navegación de 16 píxeles basada en las colisiones de edificios y farolas, y usan el recorrido directo cuando está despejado. El orden visual existente por coordenada vertical coloca delante al que está más abajo.


En Godot, los botiquines tienen una probabilidad de drop de **10%** en el rango inicial, que sube **2 puntos porcentuales por rango** hasta un máximo de **25%**. Esa probabilidad se reduce a la mitad cuando se guarda un botiquín y llega a **0%** con la reserva completa de tres. Los dulces normales tienen una probabilidad de drop de **2%** en el rango inicial, que sube **1 punto porcentual por rango** hasta un máximo de **12%**. La bazuca y las granadas tienen un peso de selección de **0.25** cada una frente a **1.0** para las demás armas en los drops aleatorios de munición. El drop directo de granadas de vehículos empieza en **10%** y sube **1.5 puntos por rango**, hasta **25%**. Estos cambios de economía hacen que la versión Godot difiera deliberadamente de la versión web.


### Posicion de contacto con el robot gigante

Al chocar con el robot gigante, el punto de contacto del jugador se evalua 32 unidades debajo de su ancla de movimiento. El robot conserva su huella cuadrada centrada en los pies, con medio lado de 38 unidades. Esto detiene al jugador mas arriba, debajo de las piernas del robot. Este ajuste de colision en Godot difiere intencionalmente de la version web.


### Dash y colisiones

Mientras el dash esta activo, el jugador atraviesa enemigos terrestres y ninos. Las colisiones con edificios y farolas siguen bloqueando el movimiento.
