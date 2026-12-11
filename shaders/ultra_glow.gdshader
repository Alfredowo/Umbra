shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.592, 0.471, 0.710, 1.0);
uniform float pulse_speed = 4.0;

void fragment() {
	vec2 edge = abs(UV * 2.0 - 1.0);
	float horizontal_glow = smoothstep(0.78, 1.0, edge.x);
	float vertical_glow = smoothstep(0.78, 1.0, edge.y);
	float pulse = 0.22 + 0.04 * sin(TIME * pulse_speed);
	COLOR = vec4(glow_color.rgb, max(horizontal_glow, vertical_glow) * pulse);
}
