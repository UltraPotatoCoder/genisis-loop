shader_type canvas_item;
// Pós-processamento estilo PS2 com filtro amarelado ("piss filter").

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.52);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.45;
uniform float saturation : hint_range(0.0, 2.0) = 0.8;
uniform float contrast : hint_range(0.5, 2.0) = 1.18;
uniform float lift : hint_range(0.0, 0.2) = 0.02;
uniform float grain : hint_range(0.0, 0.2) = 0.045;
uniform float vignette : hint_range(0.0, 1.5) = 0.55;
uniform float softness : hint_range(0.0, 2.0) = 0.6; // leve desfoque de TV antiga

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * softness;
	vec3 c = texture(screen_tex, SCREEN_UV).rgb * 0.5;
	c += texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0)).rgb * 0.125;
	c += texture(screen_tex, SCREEN_UV - vec2(px.x, 0.0)).rgb * 0.125;
	c += texture(screen_tex, SCREEN_UV + vec2(0.0, px.y)).rgb * 0.125;
	c += texture(screen_tex, SCREEN_UV - vec2(0.0, px.y)).rgb * 0.125;

	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(luma), c, saturation);
	c = mix(c, c * tint * 1.15 + luma * tint * 0.15, tint_strength);
	c = (c - 0.5) * contrast + 0.5;
	c = c * (1.0 - lift) + lift * tint;

	float n = rand(SCREEN_UV * 1000.0 + fract(TIME * 7.0)) - 0.5;
	c += n * grain;

	vec2 d = SCREEN_UV - 0.5;
	c *= 1.0 - dot(d, d) * vignette;

	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
