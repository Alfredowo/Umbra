shader_type canvas_item;

// Paints the afterimage as a luminous silhouette so the trail colors stay
// readable over dark pavement. The tint (and its fade) is read from the vertex
// color: COLOR in fragment() is already multiplied by the dark hero sprite, which
// is what made the trail look muddy. The sprite only shapes the alpha and shading.
// Los valores de brillo vienen de `player.gd` (FOCUS_AFTERIMAGE_*).
uniform float base_brightness = 0.45;
uniform float luminance_gain = 1.6;
uniform float glow = 0.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float luminance = dot(sprite.rgb, vec3(0.299, 0.587, 0.114));
	vec3 lit = tint.rgb * (base_brightness + luminance * luminance_gain + glow);
	COLOR = vec4(min(lit, vec3(1.0)), sprite.a * tint.a);
}
