# Rendimiento y prevención de regresiones

## Resultado y comparación

La captura compartida muestra **28 FPS** a 15 000 puntos en una ventana titulada `Umbra (DEBUG)`. La versión exportada más reciente se midió en una simulación automatizada con **15 000 puntos, 112 enemigos, 207 peatones, movimiento de cámara durante 29 segundos, 1280 × 720 y VSync activado**.

| Medida | Captura anterior | Ejecutable optimizado |
| --- | ---: | ---: |
| FPS visible o promedio | 28 FPS, lectura puntual | 179,4 FPS de promedio |
| Peor segundo completo | No medido | 172,5 FPS |
| Configuración | DEBUG, condiciones de partida desconocidas | Exportación de Windows, VSync, límite en 0 |

Tomando esas dos cifras literalmente, 179,4 frente a 28 representa una subida de **540,7 %**. No es una comparación controlada: la primera es una lectura puntual del build DEBUG y la segunda un promedio de una simulación automatizada del ejecutable exportado. Por eso **540,7 % es una referencia aproximada, no una medición válida del aumento atribuible al código**. No se guardó una captura de rendimiento de la versión previa bajo la misma escena, equipo y configuración. Hace falta esa prueba A/B para determinar el porcentaje real.

La ejecución final también informó 14 cuadros mayores a 16,7 ms durante unos 26 segundos de juego muestreados. El promedio y el peor segundo se mantuvieron altos, pero no se puede afirmar que cada cuadro superara 60 FPS. Con el modo de efectos reducidos, el peor segundo medido fue de 222,2 FPS y hubo 5 cuadros superiores a 16,7 ms. Con VSync, la prueba promedió 179,4 FPS y su peor segundo fue de 172,5 FPS.

En una fase anterior, la partida inicial pasó de 52 a 60 FPS con 206 peatones y 6 policías. Esa medición no representa la partida avanzada de 15 000 puntos, con 112 enemigos. No mezclar esas dos cifras al comparar cambios futuros.

## Qué trabajo se redujo

- Las consultas del índice de personajes ya no ordenan a todos los candidatos para decidir si alguien ocupa un punto o si un paso libre es posible. El orden estable queda reservado para resolver separaciones y rutas alternativas.
- La profundidad de actores y los objetivos de apuntado automático consultan las celdas del índice espacial dentro de su zona visible, en vez de recorrer las listas globales de policías y peatones por cuadro. La recolección de objetos para oclusión usa un conjunto para evitar búsquedas lineales repetidas de duplicados.
- El dibujo de hojas, jardines, luces, casas y decoraciones consulta buckets por cuadra; los candidatos de una cuadra se filtran con los mismos límites visuales antes de dibujarse. Los actores fuera de cámara actualizan su simulación a 5 Hz con el delta acumulado. Con 120 o más policías activos, los que se movieron recientemente actualizan su IA a 30 Hz y los quietos a 10 Hz; con menos población mantienen la frecuencia normal. Las colisiones se conservan y las multitudes densas prueban menos rutas alternativas para moverse.
- Las colisiones recorren las celdas ocupadas y no ordenan el resultado. Se precalculan las áreas estáticas de casas y farolas, y se reutilizan en navegación y movimiento peatonal.
- La oclusión de techos solo considera personajes cercanos a la cámara y casas cuyo techo corta la vista.
- El mapa cubre la vista con sectores de 640 unidades y un margen de 128 unidades, en lugar de anticipar un sector completo.
- El agrupamiento de indicadores fuera de cámara usa coordenadas enteras como clave en vez de formar cadenas.

La prueba de rendimiento usa el ejecutable exportado, una partida simulada con población avanzada fija y cámara en movimiento. Una prueba separada de la versión de desarrollo tuvo resultados distintos. Comparar el mismo tipo de build es esencial.

## Mediciones locales

`tests/perf_local_benchmark.gd` ejecuta 204 policías patrullando durante 600 pasos manuales en Godot headless. El tiempo medio de sus rutinas de física fue **5.943 ms** al procesar cada actor en cada paso y **0.949 ms** con la cadencia adaptativa actual (**84.0 % menos CPU en esas rutinas**). Este benchmark no mide dibujo.

`tests/perf_fps_benchmark.gd` abre el juego con renderizado OpenGL, fija un puntaje de un millón, distribuye 144 patrullas por la ciudad y acerca 60 refuerzos en anillos de 520–1000 unidades. Tras 3 segundos de calentamiento, la última muestra de 15 segundos registró **84.3 FPS promedio** y **51.2 FPS en el peor segundo**, con entre 214 y 246 actores activos. La GPU reportada fue NVIDIA GeForce RTX 3060. La carga termina agrupándose alrededor del jugador y muestra que la cadencia de 60 Hz para pocos actores cercanos no sostiene el objetivo de 120 FPS en una pelea concentrada.

## Técnicas de optimización y estado en Umbral

| Técnica | Estado actual | Evaluación para Umbral |
| --- | --- | --- |
| Object pooling | Sí, para proyectiles del jugador, proyectiles enemigos y efectos de explosión. Las reservas se llenan bajo demanda y conservan como máximo 256, 512 y 128 nodos, respectivamente. Los nodos inactivos se ocultan y desactivan; al reusarlos se vuelve a configurar su estado. No se reciclan enemigos, llamas, rayos, ondas, OVNIs ni pickups. | Mantenerlo en objetos frecuentes y de estado sencillo. Verificar que el reinicio limpie las listas activas, que una instancia no aparezca dos veces en la reserva y que cada configuración reinicie todos sus valores. Los topes evitan retener una cantidad excepcional indefinidamente. No atribuir una subida de FPS al pooling sin medir el mismo escenario antes y después. |
| Spatial hashing | Sí. El índice de actores agrupa posiciones en celdas de 128 unidades y limita las consultas a las celdas que intersectan cada zona de búsqueda. | Mantenerlo para colisiones, proyectiles y objetivos. Verificar que los radios y desplazamientos largos consulten suficientes celdas. No crear una segunda cuadrícula sin una necesidad medida. |
| Culling | Parcial. La ciudad dibuja sectores cercanos a la cámara. La oclusión y la actualización de profundidad se limitan a actores cercanos. Peatones y patrullas sin alerta lejos de la vista reducen su frecuencia de actualización. | Mantener el recorte visual por cámara. La población distante todavía existe y participa en el índice y en otras interacciones. No eliminar actores ni desactivar interacciones globales solo por estar fuera de cámara. |
| Actualización escalonada | Sí. Peatones y patrullas sin alerta a más de 320 unidades de la vista acumulan el delta y actualizan su rutina cada cinco pasos de física, distribuidos en cinco fases. | Mantener y medir al ajustar población o distancias. Los actores visibles, los que huyen y las patrullas alertadas conservan su frecuencia normal. Probar grupos, puertas, colisiones y transiciones al entrar en cámara. |
| Texture atlases | Sí. Los personajes, objetos, interfaz y efectos reutilizan varias hojas de sprites. | Mantener los atlas existentes y preferirlos al añadir sprites relacionados. Un atlas reduce cambios de textura potenciales, pero por sí solo no garantiza batching ni reduce el costo de IA y colisiones. |
| Collision Layers & Masks | Parcial. Las áreas de contacto entre peatones usan la capa y máscara 8. Las colisiones de actores, edificios y farolas se resuelven además con consultas espaciales y geometría propia. | Configurar capas y máscaras para áreas físicas nuevas cuando ayude a excluir categorías irrelevantes. No trasladar toda la lógica a cuerpos físicos sin medir el costo y revisar las reglas distintas de terrestres, aéreos, espectros y peatones. |
| Simplificación de físicas | Sí, en parte. Actores y obstáculos usan radios, rectángulos y el índice espacial, en vez de simular cuerpos rígidos para cada enemigo. Los límites estáticos de casas y farolas se calculan al crear la ciudad. | Mantener la geometría simple donde represente fielmente las hitboxes. No simplificar alcances o daños para ganar rendimiento. Agregar pruebas de bordes, solapamientos y movimientos largos. |
| Data-Oriented Design | No de forma general. Enemigos, niños y proyectiles siguen siendo nodos con datos y comportamiento por instancia. | No rehacer la arquitectura ahora. Para centenares de actores probados, primero medir el costo de nodos, scripts y animación. Considerar datos agrupados o APIs de servidor solo para una población concreta que resulte ser el cuello de botella, con una prueba A/B y cobertura de las mecánicas afectadas. |

El pooling es una reserva perezosa: no precarga nodos al iniciar. Al desaparecer un proyectil o una explosión, el nodo se guarda bajo `ObjectPool`, oculto y sin proceso; al volver a activarlo, se retira de ahí, se reconfigura y vuelve a mostrarse. Si se alcanza el tope por tipo, el nodo que sobra se libera. Así se evita convertir un pico aislado en memoria retenida sin límite. Esta implementación reduce asignaciones y liberaciones repetidas; todavía no se ha medido cuánto cambia los FPS o los tirones en una partida avanzada.

Las técnicas señaladas como parciales o ausentes no son tareas pendientes por sí mismas. Añadirlas solo cuando una medición indique que resolverían un costo real y sus pruebas confirmen que conservan el comportamiento.

## Contratos de juego que deben conservarse

Los cambios de rendimiento deben mantener estos comportamientos salvo que se acuerde cambiar el diseño:

- No reducir silenciosamente los objetivos de población, patrullas o refuerzos por puntuación.
- Mantener las reglas de persecución, ataques, daño, recargas, temporizadores y progresión de cada enemigo.
- Mantener colisiones terrestres con edificios y farolas. Los enemigos aéreos y los espectros conservan su paso a través del entorno.
- Mantener los grupos de colisión, el daño, las reglas de intangibilidad y la separación entre personajes.
- Mantener la navegación peatonal, las visitas a casas, las formaciones de grupos, la huida de los niños y su impulso al separarse.
- Conservar el orden de dibujo por profundidad y la oclusión correcta del techo. Un techo visible delante de un personaje no debe tapar a alguien que está delante de la fachada.
- Conservar proyectiles, selección automática de objetivo, indicadores y colisiones en toda la ciudad, aunque un actor esté fuera de cámara.
- No eliminar actores simplemente por estar fuera de pantalla. La población y las interacciones fuera de cámara son parte de la simulación actual.
- El límite de FPS en 0 significa «sin límite». No cambiarlo a 60 por defecto para esconder trabajo lento. Un límite reduce la carga del equipo cuando este ya puede sostener el valor elegido, pero no repara cuadros que tardan demasiado.

## Ideas para futuros pendientes del roadmap

Usar estas estrategias como opciones de diseño al implementar los pendientes de [ROADMAP.md](../ROADMAP.md). No implican aprobar ni cambiar las mecánicas pendientes. Elegir una técnica solo si el perfil de una escena representativa muestra que esa parte consume tiempo.

| Pendiente | Posible costo | Estrategia para evaluar |
| --- | --- | --- |
| Segunda fase | Más enemigos, proyectiles y efectos en una misma pelea. | Fijar y medir una población máxima de referencia. Repartir la IA de enemigos distantes y usar el índice espacial compartido para colisiones y selección de objetivos. |
| Explosiones, sangre y señal visual de Frenesí | Muchos efectos breves creados durante el combate y transparencias que cubren la pantalla. | Ya hay pooling acotado para los proyectiles y explosiones actuales. Evaluar su reutilización para efectos nuevos; preferir animaciones de sprites para efectos decorativos sencillos, limitar efectos cosméticos simultáneos y mantener intactas las áreas que aplican daño. |
| Enemigos contra niños | Interacciones entre dos poblaciones de actores. | Consultar los candidatos en celdas cercanas del índice espacial. Evitar comparar cada enemigo con cada niño. Añadir pruebas para grupos mixtos y medir una pelea concurrida. |
| Hojas y niebla | Dibujo y mezcla de elementos decorativos en gran parte de la pantalla. | Dividir las hojas por sectores, evitar actualizar partículas estáticas y limitar densidad u opacidad con base en mediciones. La niebla de los bordes del mapa se retiró de Godot. |
| Sprites y animaciones | Más cuadros de animación, cambios de textura y elementos dibujados. | Compartir atlas y materiales cuando sea viable. Mantener recorte por cámara y comparar el costo de dibujo antes y después. |
| Audio y música | Puede aumentar el número de voces simultáneas o lecturas de recursos. | Reutilizar reproductores, limitar sonidos repetidos y no volver a cargar recursos en cada activación. Medir por separado del renderizado. |
| HUD, controles y récords | Actualizaciones de interfaz o guardado frecuente. | Actualizar controles visuales cuando cambie su estado y guardar récords al terminar o cambiar el récord, no continuamente durante la partida. |

Juegos que ofrecen referencias para estas decisiones:

- *Noita* organiza una simulación de materiales compleja por regiones y actividad local. Consultar la [charla de GDC sobre su tecnología](https://gdcvault.com/play/1025695/Exploring-the-Tech-and-Design) al pensar en simulación y efectos divididos por sectores.
- *Brotato* ha publicado optimizaciones específicas para explosiones, hitmarkers, curaciones y otros efectos. Revisar sus [notas de actualización](https://steamdb.info/patchnotes/16756967/) para los pendientes visuales.
- *Enter the Gungeon* utilizó proyectiles visualmente más grandes en algunos patrones para comunicar mejor los ataques con menos balas. La explicación está en una [respuesta del equipo de desarrollo](https://steamcommunity.com/app/311690/discussions/0/412446292760718217/).
- *DOOM* ilustra el valor de optimizar el cuello de botella con tecnología diseñada para su carga gráfica. Su motor y escala son distintos a Umbral, así que sirve como referencia de proceso, no como receta técnica. Véase [la explicación de Bethesda sobre id Tech 6](https://bethesda.net/en-US/news/powering-doom-with-id-tech-6).

En Godot, evaluar primero las APIs habituales y los índices espaciales existentes. MultiMesh y las APIs de bajo nivel del RenderingServer pueden servir para grandes cantidades de objetos visuales simples. No son un reemplazo directo para enemigos con IA, colisiones, profundidad y comportamiento individual. La documentación también advierte que MultiMesh no recorta instancias individuales y que consultar datos de los servidores puede bloquear trabajo pendiente. Consultar la [guía de MultiMesh](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html) y la [guía de servidores](https://docs.godotengine.org/en/stable/tutorials/performance/using_servers.html) antes de adoptarlos.

## Procedimiento para validar cambios

1. Exportar con `export-windows.bat` y hacer la medición de juego sobre `builds/Umbra.exe`, no solo desde el editor.
2. Registrar GPU, resolución, escala de resolución, VSync, límite de FPS, modo de efectos, puntuación, cantidad de enemigos y peatones, duración y ruta de cámara.
3. Hacer una ejecución de calentamiento y al menos tres muestras de 30 segundos. Informar mediana, percentil 95, cuadros por encima de 16,7 ms y FPS mínimo en una ventana móvil de un segundo. El máximo instantáneo no es una medida útil de estabilidad.
4. Repetir con VSync activo e inactivo y con escala al 100 %. Probar los ajustes reducidos por separado. No atribuir al código la diferencia si la resolución, la población o el tipo de build cambian.
5. Mantener una escena reproducible de partida avanzada con los mismos 15 000 puntos, enemigos, peatones y recorrido. Añadir oleadas, ataques y efectos si la captura real los muestra.
6. Ejecutar las pruebas afectadas y la suite completa de Godot. Los cambios de código requieren pruebas de regresión. Después de cambios de código, volver a exportar y arrancar el ejecutable.
7. Si FPS cae, medir primero el tiempo de física, proceso y render, y localizar la operación que domina antes de cambiar mecánicas. Repetir la misma escena con la optimización aislada para saber si ayudó.

## Pruebas de esta revisión

- 47 pruebas de Godot pasaron.
- La prueba del lanzador de escritorio pasó.
- `git diff --check` pasó.
- `export-windows.bat` terminó correctamente y el ejecutable exportado pasó la prueba de arranque.
- La muestra de 15 000 puntos de la exportación tuvo promedio 179,4 FPS con VSync, peor segundo 172,5 FPS y una lectura separada sin VSync con promedio superior a 500 FPS. La frecuencia reportada por Windows para el monitor fue 179 Hz.
- Son pruebas automatizadas locales. No sustituyen varias sesiones manuales con las condiciones exactas del usuario.
