shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float distance_from_center = length((UV - vec2(0.5)) * 2.0) / 1.41421356;
	float edge = smoothstep(0.38, 0.96, distance_from_center);
	float alpha = edge * strength * 0.72;
	COLOR = vec4(1.0, 0.075, 0.10, alpha);
}
