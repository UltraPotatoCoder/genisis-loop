shader_type spatial;
// Rasgão da Fenda: um buraco em pixéis no mundo, com o branco frio da sala de controlo por trás.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 glow : source_color = vec3(0.72, 0.92, 1.0);
uniform float energy = 1.6;
uniform vec2 cells = vec2(48.0, 24.0);
uniform float width : hint_range(0.0, 1.0) = 0.3;
uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 7.3) * 43758.5453);
}

float noise(float x) {
	float i = floor(x);
	return mix(hash(vec2(i, 3.0)), hash(vec2(i + 1.0, 3.0)), smoothstep(0.0, 1.0, x - i));
}

void fragment() {
	vec2 c = floor(UV * cells);
	vec2 uv = (c + 0.5) / cells;
	float t = floor(TIME * 8.0);
	float mid = 0.5 + (noise(uv.x * 7.0) - 0.5) * 0.7;
	float taper = smoothstep(0.0, 0.25, uv.x) * smoothstep(1.0, 0.75, uv.x);
	float d = abs(uv.y - mid) / max(width * taper * (0.5 + noise(uv.x * 19.0 + 5.0)), 0.001);
	float edge = d + (hash(c + t) - 0.5) * 0.5;
	if (edge > 1.0) {
		discard;
	}
	float scan = 0.72 + 0.28 * step(0.5, fract(UV.y * cells.y * 0.5 + TIME * 0.7));
	float cut = step(0.93, hash(c + t * 3.0));
	vec3 col = mix(glow, vec3(0.02, 0.03, 0.04), cut);
	if (edge > 0.72) {
		col = hash(c + 9.0) > 0.5 ? vec3(0.9, 0.2, 0.35) : vec3(0.1, 0.8, 0.75);
	}
	ALBEDO = col * scan * energy;
}
