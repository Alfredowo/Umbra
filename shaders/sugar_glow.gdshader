shader_type canvas_item;

uniform float pulse_speed = 4.1887902;

void fragment() {
	vec2 edge = min(UV, vec2(1.0) - UV);
	float horizontal_glow = 1.0 - smoothstep(0.0, 0.19, edge.x);
	float vertical_glow = 1.0 - smoothstep(0.0, 0.19, edge.y);
	float pulse = 0.82 + 0.18 * (0.5 + 0.5 * sin(TIME * pulse_speed));
	float alpha = max(horizontal_glow, vertical_glow) * 0.24 * pulse;
	COLOR = vec4(vec3(0.847, 0.620, 0.325), alpha);
}
