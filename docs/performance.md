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
- Las colisiones recorren las celdas ocupadas y no ordenan el resultado. Se precalculan las áreas estáticas de casas y farolas, y se reutilizan en navegación y movimiento peatonal.
- La oclusión de techos solo considera personajes cercanos a la cámara y casas cuyo techo corta la vista.
- El mapa cubre la vista con sectores de 640 unidades y un margen de 128 unidades, en lugar de anticipar un sector completo.
- Los peatones y patrullas no alertadas que están a más de 320 unidades de la vista reparten su rutina entre cinco turnos de física. Cada actor acumula el tiempo omitido. Al volver cerca de la cámara, reanuda su actualización normal.
- El agrupamiento de indicadores fuera de cámara usa coordenadas enteras como clave en vez de formar cadenas.

La prueba de rendimiento usa el ejecutable exportado, una partida simulada con población avanzada fija y cámara en movimiento. Una prueba separada de la versión de desarrollo tuvo resultados distintos. Comparar el mismo tipo de build es esencial.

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
