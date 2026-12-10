# Migración de Umbral a Godot

## Estado

La migración a escritorio está en curso. `project.godot` es el proyecto nativo nuevo; la versión web se conserva como referencia de reglas, arte y comportamiento mientras se completa la paridad.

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
- Contacto policial, 5 puntos de vida, invulnerabilidad de 1.1 s, puntuación por bajas y pantalla de derrota con reinicio.

### Pendiente de portar

- Navaja, armas de fuego, proyectiles, curación, objetos y drops.
- Niños, variantes de policía, enemigos especiales, refuerzos y progresión.
- HUD completo, efectos de realidad, música y efectos de sonido.
- Sala de pruebas, pantallas de victoria/derrota y configuración.
- Validación de paridad visual y de rendimiento en la laptop Ryzen Vega.

## Equivalencias de la implementación

| Prototipo web | Proyecto Godot |
| --- | --- |
| `js/world.js` | `scripts/city_world.gd` |
| Movimiento y cámara en `js/main.js` | `scripts/player.gd`, `scenes/main.tscn` |
| Dash y energía de `js/game.js` | `scripts/player.gd`, `scripts/main.gd` |
| Primer combate y policía de `js/game.js` | `scripts/player.gd`, `scripts/police.gd`, `scripts/main.gd` |
| Inicio y pausa de `js/main.js` | `scripts/main.gd` |
| `assets/sprites/` | Reutilizados desde el proyecto raíz |

## Validación

Ejecutar `godot --headless --path . --editor --quit` para importar recursos y comprobar scripts; correr `godot --headless --path . --script res://tests/godot_world_test.gd`, `godot --headless --path . --script res://tests/godot_scene_test.gd`, `godot --headless --path . --script res://tests/godot_player_test.gd` y `godot --headless --path . --script res://tests/godot_combat_test.gd`. Abrir el proyecto de escritorio con `godot --path .`.
