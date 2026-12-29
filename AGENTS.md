# Instrucciones para trabajar en Umbral

## Fuente de verdad

- Todos los cambios nuevos de código y comportamiento del juego deben implementarse únicamente en la versión de Godot. No agregues ni portes esos cambios a la versión web.
- Cuando un cambio de Godot haga que ambas versiones difieran, documenta en el documento temático correspondiente que la diferencia respecto a la versión web es esperada.
- Revisa el código antes de afirmar cómo funciona una mecánica; la documentación describe la intención y puede quedar desactualizada.
- Mantén GDD.md como visión e índice. Coloca reglas y cifras detalladas en el documento temático correspondiente.
- ROADMAP.md contiene propuestas pendientes; una propuesta no se considera implementada ni aprobada hasta que se acuerde.
- Al cambiar una regla o valor del juego, actualiza el documento que la describe y conserva la coherencia entre diseño e implementación.

## Pruebas

- Cada cambio de código o comportamiento debe incluir pruebas automatizadas relevantes, nuevas o actualizadas, dentro del mismo cambio. Escribe primero las pruebas que expresen el comportamiento esperado.
- Ejecuta las pruebas afectadas y la suite completa pertinente; corrige los fallos introducidos antes de dar el trabajo por terminado.
- No cambies expectativas solo para silenciar una prueba: comprueba que reflejen el comportamiento acordado. Si el comportamiento actual es correcto, actualiza las pruebas para describirlo.
- En cambios estrictamente documentales, explica por qué no requieren cambios en las pruebas.
- Después de cada cambio, vuelve a generar el build de Windows con `export-windows.bat` para que `builds/Umbra.exe` corresponda al estado actual del proyecto. Si la exportación falla, informa el error y no des por actualizado el build.

## Menú de ajustes

- Agrupa las opciones por secciones funcionales: audio, pantalla, efectos visuales, rendimiento y controles.
- Mantén un control independiente por efecto visual; evita interruptores globales que apaguen efectos no relacionados.
- Si agregas un efecto configurable, incluye su ajuste persistente, la prueba correspondiente y su opción en la sección de efectos visuales.
- Conserva la compatibilidad con los ajustes guardados cuando cambies sus nombres o estructura.

## Mapa del proyecto

- La arquitectura del prototipo está resumida en docs/architecture.md.
- La documentación temática está directamente en docs/.
- El uso de la sala de pruebas está documentado en docs/test-room.md.
- La dirección visual está en art-direction/; el inventario de atlas está en assets/sprites/README.md.
