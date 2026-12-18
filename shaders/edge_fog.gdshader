shader_type canvas_item;

// Niebla de los bordes del mapa, portada de .map-fog del prototipo web: cuatro elipses suaves
// (dos capas con deriva lenta) cuya intensidad crece al acercarse el jugador al borde correspondiente.
uniform vec4 edges = vec4(0.06, 0.06, 0.04, 0.04); // izquierda, derecha, arriba, abajo
uniform float strength : hint_range(0.0, 1.0) = 1.0;

float ellipse_fade(vec2 uv, vec2 center, vec2 radii) {
	vec2 q = (uv - center) / radii;
	return 1.0 - smoothstep(0.0, 0.78, length(q));
}

// Equivale a una animación CSS `alternate` con suavizado entre -1 y 1.
float drift(float period, float phase) {
	float t = 0.5 - 0.5 * cos(3.14159265 * (TIME + phase) / period);
	return t * 2.0 - 1.0;
}

void fragment() {
	vec2 uv = UV;
	float d1 = drift(23.0, 0.0);
	vec2 uv1 = uv + vec2(d1 * 0.012, -d1 * 0.004);
	float d2 = -drift(31.0, 0.0);
	vec2 uv2 = uv + vec2(d2 * 0.012, -d2 * 0.004);
	float a1 = 0.0;
	a1 += edges.x * ellipse_fade(uv1, vec2(0.0, 0.42), vec2(0.30, 0.68));
	a1 += edges.y * ellipse_fade(uv1, vec2(1.0, 0.57), vec2(0.30, 0.68));
	a1 += edges.z * ellipse_fade(uv1, vec2(0.46, 0.0), vec2(0.60, 0.22));
	a1 += edges.w * ellipse_fade(uv1, vec2(0.54, 1.0), vec2(0.60, 0.22));
	float a2 = 0.0;
	a2 += edges.x * ellipse_fade(uv2, vec2(0.0, 0.64), vec2(0.35, 0.74));
	a2 += edges.y * ellipse_fade(uv2, vec2(1.0, 0.34), vec2(0.35, 0.74));
	a2 += edges.z * ellipse_fade(uv2, vec2(0.61, 0.0), vec2(0.66, 0.28));
	a2 += edges.w * ellipse_fade(uv2, vec2(0.39, 1.0), vec2(0.66, 0.28));
	vec3 color1 = vec3(0.522, 0.592, 0.620);
	vec3 color2 = vec3(0.431, 0.510, 0.549);
	float alpha1 = clamp(a1, 0.0, 1.0) * strength;
	float alpha2 = clamp(a2, 0.0, 1.0) * 0.55 * strength;
	float alpha = alpha1 + alpha2 * (1.0 - alpha1);
	vec3 color = (color1 * alpha1 + color2 * alpha2 * (1.0 - alpha1)) / max(alpha, 0.0001);
	COLOR = vec4(color, alpha);
}
