shader_type spatial;
// Cabeça com rosto: estica face_tex pela frente da cabeça, de orelha a orelha. O rebordo da textura já é a cor da pele
// (tools/faces_tex.py), por isso só falta tapar a nuca. Olhos a 45% da altura e queixo a 95%.
// Os píxeis da textura ficam à vista: só a aresta entre eles é suavizada (soft: 0 = quadrados duros, 1 = tudo desfocado).

uniform sampler2D face_tex : source_color, filter_linear;
uniform vec4 skin_color : source_color = vec4(0.86, 0.68, 0.56, 1.0);
uniform vec2 face_size = vec2(0.19, 0.25);
uniform float face_offset_y = 0.0;
uniform float soft : hint_range(0.0, 1.0) = 0.35;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec2 uv = vec2(0.5 + lp.x / face_size.x, 0.5 - (lp.y - face_offset_y) / face_size.y);
	float mask = smoothstep(0.012, -0.008, lp.z);
	vec2 size = vec2(textureSize(face_tex, 0));
	vec2 p = clamp(uv, 0.0, 1.0) * size;
	vec2 edge = floor(p + 0.5);
	// ao longe a transição alarga até ao filtro normal, para a cara não cintilar
	vec2 w = clamp(fwidth(uv * size), vec2(max(soft, 0.001)), vec2(1.0));
	vec3 face = texture(face_tex, (edge + clamp((p - edge) / w, -0.5, 0.5)) / size).rgb;
	ALBEDO = mix(skin_color.rgb, face, mask);
	ROUGHNESS = 0.9;
}
