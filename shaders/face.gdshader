shader_type spatial;
// Cabeça com rosto: estica face_tex pela frente da cabeça, de orelha a orelha. O rebordo da textura já é a cor da pele
// (tools/faces_tex.py), por isso só falta tapar a nuca. Olhos a 45% da altura e queixo a 95%.

uniform sampler2D face_tex : source_color, filter_linear_mipmap;
uniform vec4 skin_color : source_color = vec4(0.86, 0.68, 0.56, 1.0);
uniform vec2 face_size = vec2(0.19, 0.25);
uniform float face_offset_y = 0.0;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec2 uv = vec2(0.5 + lp.x / face_size.x, 0.5 - (lp.y - face_offset_y) / face_size.y);
	float mask = smoothstep(0.012, -0.008, lp.z);
	vec3 face = texture(face_tex, clamp(uv, 0.0, 1.0)).rgb;
	ALBEDO = mix(skin_color.rgb, face, mask);
	ROUGHNESS = 0.9;
}
