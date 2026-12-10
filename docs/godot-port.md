# Migración de Umbral a Godot

## Estado

La migración a escritorio está en curso. `project.godot` es el proyecto nativo; la versión web se conserva como referencia mientras se completa la paridad.

### Hito 1: base de escritorio

- Proyecto Godot 4.7.2 con renderizador Compatibility.
- Ciudad de 8 × 6 cuadras con texturas y fachadas del prototipo.
- Ventana 1280 × 720, cámara cenital y movimiento WASD a 243 unidades/s.
- Colisión contra edificios y farolas; inicio, pausa y reanudación.

### Hito 2: movimiento y energía

- Dash con espacio a 690 unidades/s durante 0.19 s, con costo de hasta 23 unidades de energía.
- Regeneración a 15 unidades/s, con pausas de 0.20 s y 0.80 s cuando la energía se vacía.
- Eco visual del dash y energía en el HUD.

### Pendiente de portar

- Combate, enemigos, progresión, audio, efectos, sala de pruebas y ajustes.
- Validación visual y de rendimiento en la laptop Ryzen Vega.

## Equivalencias

| Prototipo web | Proyecto Godot |
| --- | --- |
| `js/world.js` | `scripts/city_world.gd` |
| Movimiento y cámara | `scripts/player.gd`, `scenes/main.tscn` |
| Dash y energía | `scripts/player.gd`, `scripts/main.gd` |
| Inicio y pausa | `scripts/main.gd` |
| `assets/sprites/` | Reutilizados desde el proyecto raíz |

## Validación

`godot --headless --path . --editor --quit` importa recursos y comprueba scripts. Pruebas: `godot --headless --path . --script res://tests/godot_world_test.gd`, `godot --headless --path . --script res://tests/godot_scene_test.gd` y `godot --headless --path . --script res://tests/godot_player_test.gd`. Ejecuta el proyecto con `godot --path .`.
