shader_type canvas_item;
// Flowing water drawn in 4px blocks: streaks, ripples, glints and foam at the banks.
uniform float top = 0.0;
uniform float bottom = 144.0;
varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = floor(world_pos / 4.0) * 4.0;
	float d = min(p.y - top, bottom - 4.0 - p.y);
	float depth = clamp(d / max(1.0, (bottom - top) * 0.4), 0.0, 1.0);
	vec3 col = mix(vec3(0.32, 0.67, 0.80), vec3(0.13, 0.38, 0.66), depth);
	float swell = sin(p.x * 0.021 - TIME * 1.1 + sin(p.y * 0.05) * 2.0);
	col *= 1.0 + 0.06 * swell;
	float band = sin(p.y * 0.23 + sin(p.x * 0.031 - TIME * 1.6) * 2.2);
	float dash = sin(p.x * 0.047 - TIME * 2.6 + p.y * 0.13);
	if (band > 0.9 && dash > 0.35) col = mix(col, vec3(0.70, 0.90, 0.97), 0.75);
	if (band < -0.93 && dash < -0.5) col *= 0.82;
	float glint = hash(floor(vec2(p.x - TIME * 26.0, p.y) / 8.0));
	if (glint > 0.985 && sin(TIME * 4.0 + glint * 900.0) > 0.4) col = vec3(0.93, 0.99, 1.0);
	float foam = 7.0 + 5.0 * sin(p.x * 0.05 - TIME * 2.0) + 3.0 * sin(p.x * 0.13 + TIME);
	if (d < foam) col = mix(col, vec3(0.90, 0.97, 1.0), d < foam - 4.0 ? 0.85 : 0.45);
	if (p.y - top < 8.0) col *= 0.7;
	COLOR = vec4(col, 1.0);
}
