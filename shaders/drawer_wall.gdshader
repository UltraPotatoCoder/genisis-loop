shader_type spatial;
// Gavetas da morgue (MultiMesh): o número de cada uma vem em INSTANCE_CUSTOM.x e escreve-se na etiqueta.
uniform sampler2D drawer_texture : source_color, filter_linear;
uniform sampler2D digits : filter_linear;

varying flat float number;

void vertex() {
	number = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec3 col = texture(drawer_texture, UV).rgb;
	vec2 p = (UV - vec2(0.36, 0.345)) / vec2(0.28, 0.155); // zona do número na etiqueta
	if (p.x > 0.0 && p.x < 1.0 && p.y > 0.0 && p.y < 1.0) {
		float place = floor(p.x * 3.0);
		float n = floor(number + 0.5);
		float digit = mod(floor(n / pow(10.0, 2.0 - place)), 10.0);
		float ink = texture(digits, vec2((digit + fract(p.x * 3.0)) / 10.0, p.y)).r;
		col = mix(col, vec3(0.5, 0.05, 0.04), ink);
	}
	ALBEDO = col;
	METALLIC = 0.25;
	ROUGHNESS = 0.42;
}
