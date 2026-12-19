shader_type canvas_item;

// Viñeta de la versión web (`.shade`): `radial-gradient(ellipse at center, transparent 47%, #070912c7 100%)`.
// La elipse pasa por las esquinas (farthest-corner), así que la distancia normalizada llega a 1 en ellas.
uniform vec4 edge_color : source_color = vec4(0.0275, 0.0353, 0.0706, 0.7804);
uniform float inner_radius : hint_range(0.0, 1.0) = 0.47;

void fragment() {
	float t = length((UV - vec2(0.5)) * 2.0) / 1.41421356;
	float amount = clamp((t - inner_radius) / (1.0 - inner_radius), 0.0, 1.0);
	COLOR = vec4(edge_color.rgb, edge_color.a * amount);
}
