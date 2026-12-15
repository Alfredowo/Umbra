shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float distortion : hint_range(0.0, 1.0) = 0.0;
uniform float monster_perception : hint_range(0.0, 1.0) = 1.0;
uniform float time_seconds = 0.0;

void fragment() {
	vec2 screen_size = vec2(textureSize(screen_texture, 0));
	float pixel_scale = min(1.0, 960.0 / max(screen_size.x, screen_size.y));
	float amplitude = monster_perception * 1.1 + distortion * 1.5;
	float line_shift = sin(SCREEN_UV.y * screen_size.y * pixel_scale * 0.12 + time_seconds * 1.5) * amplitude;
	line_shift += sin(SCREEN_UV.y * screen_size.y * pixel_scale * 0.05 + time_seconds * 8.0) * distortion * 1.2;
	vec2 shifted_uv = SCREEN_UV + vec2(line_shift / max(1.0, screen_size.x * pixel_scale), 0.0);
	float channel_separation = (monster_perception * 0.8 + distortion * 5.0) / max(1.0, screen_size.x * pixel_scale);
	vec4 source = texture(screen_texture, shifted_uv);
	float exposure = 1.0 + 0.08 * distortion * sin(time_seconds * 25.0);
	float double_exposure = distortion * 0.28;
	vec3 color = source.rgb;
	if (channel_separation > 0.0) {
		float red = texture(screen_texture, shifted_uv + vec2(channel_separation, 0.0)).r;
		float blue = texture(screen_texture, shifted_uv - vec2(channel_separation, 0.0)).b;
		color = vec3(red, source.g, blue);
	}
	if (double_exposure > 0.0) {
		vec2 ghost_uv = shifted_uv + vec2(max(1.0, distortion * 3.5) / max(1.0, screen_size.x * pixel_scale), -1.0 / max(1.0, screen_size.y * pixel_scale));
		vec3 ghost = texture(screen_texture, ghost_uv).rgb;
		color = mix(color, ghost, double_exposure);
	}
	color *= exposure;
	color.r *= 1.0 + 0.025 * monster_perception;
	color.b *= 1.0 + 0.045 * monster_perception;
	COLOR = vec4(color, source.a);
}
