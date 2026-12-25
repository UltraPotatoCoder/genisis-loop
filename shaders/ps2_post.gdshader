shader_type canvas_item;
// Pós-processamento estilo PS2 com filtro amarelado ("piss filter") e cor de cinema:
// sombras frias e luzes âmbar, halo quente nas luzes, dithering de 16 bits e cor a separar-se nos cantos.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.52);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.38;
uniform float saturation : hint_range(0.0, 2.0) = 0.88;
uniform float contrast : hint_range(0.5, 2.0) = 1.14;
uniform float lift : hint_range(0.0, 0.2) = 0.02;
uniform float grain : hint_range(0.0, 0.2) = 0.035;
uniform float vignette : hint_range(0.0, 1.5) = 0.8;
uniform float softness : hint_range(0.0, 2.0) = 0.6; // leve desfoque de TV antiga

group_uniforms cinema;
uniform vec3 shadow_tone : source_color = vec3(0.36, 0.52, 0.56);
uniform vec3 light_tone : source_color = vec3(0.62, 0.52, 0.36);
uniform float split_tone : hint_range(0.0, 1.0) = 0.35;
uniform float halation : hint_range(0.0, 1.0) = 0.3; // halo quente à volta das luzes
uniform float aberration : hint_range(0.0, 0.01) = 0.0018; // só nota nos cantos
uniform float dither : hint_range(0.0, 1.0) = 0.6;
uniform float color_levels : hint_range(8.0, 256.0) = 40.0;
uniform float dither_height = 540.0; // linhas da grelha do dithering

uniform float unease : hint_range(0.0, 1.0) = 0.0; // Ato 3: a imagem ondula, duplica-se e rasga

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x * 0.5 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(a * 0.5) * 0.25 + bayer2(a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	uv += vec2(sin(uv.y * 9.0 + TIME * 0.9), cos(uv.x * 7.0 + TIME * 0.7)) * 0.006 * unease;
	float row = floor(SCREEN_UV.y * 48.0);
	float tear = step(1.0 - 0.05 * unease * unease, rand(vec2(row, floor(TIME * 9.0))));
	uv.x += tear * (rand(vec2(row, 3.0)) - 0.5) * 0.09 * unease;
	vec2 d = uv - 0.5;
	float r2 = dot(d, d);
	vec2 px = SCREEN_PIXEL_SIZE * softness;
	vec2 split = d * r2 * 4.0 * aberration;

	vec3 c = texture(screen_tex, uv).rgb * 0.5;
	c += texture(screen_tex, uv + vec2(px.x, 0.0)).rgb * 0.125;
	c += texture(screen_tex, uv - vec2(px.x, 0.0)).rgb * 0.125;
	c += texture(screen_tex, uv + vec2(0.0, px.y)).rgb * 0.125;
	c += texture(screen_tex, uv - vec2(0.0, px.y)).rgb * 0.125;
	c.r = mix(c.r, texture(screen_tex, uv - split).r, 0.7);
	c.b = mix(c.b, texture(screen_tex, uv + split).b, 0.7);

	// a imagem dupla: o mesmo sítio visto um passo ao lado
	vec2 ghost = vec2(0.012 + 0.008 * sin(TIME * 0.6), 0.003) * unease;
	c = mix(c, texture(screen_tex, uv + ghost).rgb, 0.34 * step(0.001, unease));

	// halo: o que é muito claro espalha-se em tom quente, como em película
	vec3 wide = textureLod(screen_tex, uv, 4.0).rgb * 0.6 + textureLod(screen_tex, uv, 5.5).rgb * 0.4;
	float hot = smoothstep(0.55, 1.0, max(wide.r, max(wide.g, wide.b)));
	c += (1.0 - c) * vec3(1.0, 0.55, 0.25) * hot * halation * 0.5;

	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(luma), c, saturation);
	c = mix(c, c * tint * 1.15 + luma * tint * 0.15, tint_strength);

	// sombras para o frio, luzes para o âmbar (luz suave)
	vec3 tone = mix(shadow_tone, light_tone, smoothstep(0.05, 0.75, luma));
	vec3 toned = mix(2.0 * c * tone, 1.0 - 2.0 * (1.0 - c) * (1.0 - tone), step(0.5, c));
	c = mix(c, toned, split_tone);

	c = (c - 0.5) * contrast + 0.5;
	c = c * (1.0 - lift) + lift * tint;
	c *= 1.0 - smoothstep(0.06, 0.62, r2) * vignette;
	c += (rand(uv * 1000.0 + fract(TIME * 7.0)) - 0.5) * grain;

	// 16 bits com dithering ordenado, como a saída da PS2
	vec2 cell = uv * vec2(dither_height * SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, dither_height);
	vec3 stepped = floor(c * color_levels + bayer4(cell)) / color_levels;
	c = mix(c, stepped, dither);

	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
