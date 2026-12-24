shader_type spatial;
// Água escura do porto e do metro inundado: ondas baratas, reflexos partidos em pixéis e espuma leve, à maneira da PS2.
render_mode cull_disabled, specular_schlick_ggx;

uniform vec3 deep : source_color = vec3(0.03, 0.045, 0.05);
uniform vec3 crest : source_color = vec3(0.2, 0.22, 0.2);
uniform float wave_height = 0.12;
uniform float scale = 0.35;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float speed = 0.6;

varying vec3 world;

float swell(vec2 p, float t) {
	return sin(p.x * 1.1 + t) * 0.5 + sin(p.y * 1.7 - t * 1.3 + p.x * 0.4) * 0.3 + sin((p.x + p.y) * 3.1 + t * 2.1) * 0.12;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += swell(world.xz * scale, TIME * speed) * wave_height;
}

void fragment() {
	vec2 p = floor(world.xz * 14.0) / 14.0; // grão da textura
	float t = floor(TIME * 12.0) / 12.0 * speed;
	float e = 0.12;
	float h = swell(p * scale * 3.0, t * 1.6);
	float hx = swell((p + vec2(e, 0.0)) * scale * 3.0, t * 1.6);
	float hz = swell((p + vec2(0.0, e)) * scale * 3.0, t * 1.6);
	vec3 n = normalize(vec3((h - hx) * 0.9, 1.0, (h - hz) * 0.9));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float foam = smoothstep(0.62, 0.9, h);
	ALBEDO = mix(deep, crest, foam * 0.5);
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
	ALPHA = opacity;
}
