shader_type canvas_item;
render_mode blend_disabled;

// Equivalente al `backdrop-filter: blur(4px)` de los paneles del HUD web: desenfoca lo que hay detrás
// del panel y le superpone el color translúcido del StyleBox (`COLOR`).
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_lod : hint_range(0.0, 4.0) = 1.5;
uniform float blur_radius_px : hint_range(0.0, 12.0) = 3.0;

void fragment() {
	vec2 texel = SCREEN_PIXEL_SIZE * blur_radius_px;
	vec3 sum = textureLod(screen_tex, SCREEN_UV, blur_lod).rgb * 4.0;
	sum += textureLod(screen_tex, SCREEN_UV + vec2(texel.x, 0.0), blur_lod).rgb * 2.0;
	sum += textureLod(screen_tex, SCREEN_UV - vec2(texel.x, 0.0), blur_lod).rgb * 2.0;
	sum += textureLod(screen_tex, SCREEN_UV + vec2(0.0, texel.y), blur_lod).rgb * 2.0;
	sum += textureLod(screen_tex, SCREEN_UV - vec2(0.0, texel.y), blur_lod).rgb * 2.0;
	sum += textureLod(screen_tex, SCREEN_UV + texel, blur_lod).rgb;
	sum += textureLod(screen_tex, SCREEN_UV - texel, blur_lod).rgb;
	sum += textureLod(screen_tex, SCREEN_UV + vec2(texel.x, -texel.y), blur_lod).rgb;
	sum += textureLod(screen_tex, SCREEN_UV + vec2(-texel.x, texel.y), blur_lod).rgb;
	vec3 blurred = sum / 16.0;
	float covered = step(0.001, COLOR.a);
	COLOR = vec4(mix(blurred, COLOR.rgb, COLOR.a), covered);
}
