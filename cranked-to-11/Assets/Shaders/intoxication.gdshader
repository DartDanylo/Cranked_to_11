// Full-screen "being high" effect, one pass. Sits on the Effects layer in player.tscn.
// Warp + colour pulse adapted from "Screen Warping" by AivanWorld (CC0):
//   https://godotshaders.com/shader/screen-warping/
// Shockwave adapted from "Distortion/Shockwave Shader" by mrsir8433 (CC0):
//   https://godotshaders.com/shader/distortion/
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float level : hint_range(0.0, 1.0) = 0.0; // 0 = sober (no effect), 1 = peak trip
uniform float shock : hint_range(0.0, 1.0) = 1.0; // shockwave progress, 1 = finished
uniform float shock_strength = 0.08;
uniform float kaleidoscope : hint_range(0.0, 1.0) = 0.0; // screen mirrors into 4 copies
uniform float melt : hint_range(0.0, 1.0) = 0.0; // columns drip down like wax
uniform float rainbow : hint_range(0.0, 1.0) = 0.0; // colours cycle through the rainbow

// Turns a colour around the colour wheel by "angle".
vec3 hue_shift(vec3 c, float angle) {
	vec3 k = vec3(0.57735);
	return c * cos(angle) + cross(k, c) * sin(angle) + k * dot(k, c) * (1.0 - cos(angle));
}

void fragment() {
	vec2 uv = SCREEN_UV;

	// Kaleidoscope: the screen mirrors itself into 4 copies around the middle.
	uv = mix(uv, 0.5 - abs(uv - 0.5), kaleidoscope);

	// Melt: every column of pixels drips down by its own random amount.
	float drip = fract(sin(floor(uv.x * 90.0) * 12.9898) * 43758.5453);
	uv.y -= melt * 0.25 * drip * (0.6 + 0.4 * sin(TIME * 0.7 + drip * 6.0)) * uv.y;

	// Wavy sway.
	float t = TIME * (1.0 + level * 2.0);
	uv += vec2(sin(uv.y * 10.0 + t), 0.6 * cos(uv.x * 8.0 - t * 0.8)) * level * 0.09;

	// Pixelate: blocks of 1 (none) to 16 pixels.
	vec2 size = 1.0 / SCREEN_PIXEL_SIZE;
	float block = round(mix(1.0, 16.0, level));
	uv = (floor(uv * size / block) + 0.5) * block / size;

	// Shockwave: ring growing from the centre, with colour fringing.
	float radius = shock * 1.2;
	vec2 d = (uv - 0.5) * vec2(1.0, size.y / size.x);
	float len = length(d);
	float mask = (1.0 - smoothstep(radius - 0.135, radius, len)) * smoothstep(radius - 0.175, radius - 0.04, len);
	vec2 offset = d / max(len, 0.0001) * shock_strength * (1.0 - shock) * mask;
	uv -= offset;
	vec2 fringe = offset * 0.425;
	vec3 col = vec3(
		texture(screen_texture, uv + fringe).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv - fringe).b);

	// Fewer colours, saturation pulse and a breathing vignette.
	float colors = round(mix(256.0, 6.0, level));
	col = floor(col * colors) / colors;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, 1.0 + 0.7 * level * sin(TIME * 1.4));
	col *= 1.0 - level * 0.4 * smoothstep(0.35, 0.9, distance(SCREEN_UV, vec2(0.5))) * (0.5 + 0.5 * sin(TIME * 3.0));

	// Rainbow: colours spin around the colour wheel, in waves down the screen.
	col = mix(col, hue_shift(col, TIME * 3.0 + SCREEN_UV.y * 8.0), rainbow);

	COLOR = vec4(col, 1.0);
}
