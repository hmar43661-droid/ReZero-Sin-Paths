shader_type canvas_item;
// Wind through leaves: rows of the crown shift by whole pixels, the trunk stays put.
uniform float amp = 3.0;
uniform float hold = 0.3;
varying vec2 origin;

void vertex() {
	origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
}

void fragment() {
	float k = clamp((1.0 - UV.y - hold) / (1.0 - hold), 0.0, 1.0);
	float seed = origin.x * 0.011 + origin.y * 0.007;
	float wind = sin(TIME * 1.3 + seed) + 0.45 * sin(TIME * 2.9 + seed * 3.0 + UV.y * 9.0);
	float gust = 0.6 + 0.4 * sin(TIME * 0.45 + origin.x * 0.002);
	float off = floor(wind * gust * amp * k + 0.5) * TEXTURE_PIXEL_SIZE.x;
	vec4 col = texture(TEXTURE, UV + vec2(off, 0.0));
	col.rgb *= 1.0 + 0.09 * k * sin(TIME * 2.4 + seed + UV.x * 34.0 + UV.y * 27.0);
	COLOR = col;
}
