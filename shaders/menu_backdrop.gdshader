shader_type canvas_item;

// Fondo del menú inicial: degradado radial como `.start-screen` de la versión web
// (centro #111725c9, borde #0a0e18e8 al 78 %). Con `radial` en 0 conserva el color plano.
uniform float radial : hint_range(0.0, 1.0) = 0.0;
uniform vec4 center_color : source_color = vec4(0.0667, 0.0902, 0.1451, 0.788);

void fragment() {
	float distance_to_corner = length((UV - vec2(0.5)) * 2.0) / 1.41421356;
	float blend = 1.0 - clamp(distance_to_corner / 0.78, 0.0, 1.0);
	COLOR = mix(COLOR, center_color, blend * radial);
}
