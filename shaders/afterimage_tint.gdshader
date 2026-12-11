shader_type canvas_item;

// Paints the afterimage as a luminous silhouette so the trail colors stay
// readable over dark pavement; COLOR carries the trail tint and its fade.
void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float luminance = dot(sprite.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(COLOR.rgb * (0.7 + luminance * 1.2), sprite.a * COLOR.a);
}
