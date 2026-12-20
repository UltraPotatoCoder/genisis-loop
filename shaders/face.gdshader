shader_type spatial;
// Cabeça com rosto: projeta face_tex na frente da cabeça e funde com a cor da pele.
// Para usar uma foto real, basta trocar face_tex (rosto centrado, olhos a ~45% da altura).

uniform sampler2D face_tex : source_color, filter_linear_mipmap;
uniform vec4 skin_color : source_color = vec4(0.86, 0.68, 0.56, 1.0);
uniform vec2 face_size = vec2(0.19, 0.25);
uniform float face_offset_y = 0.0;
uniform float mask_radius = 0.46;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec2 uv = vec2(0.5 + lp.x / face_size.x, 0.5 - (lp.y - face_offset_y) / face_size.y);
	float front = smoothstep(0.0, -0.05, lp.z);
	float d = length((uv - 0.5) * vec2(1.0, 0.85));
	float mask = front * (1.0 - smoothstep(mask_radius - 0.08, mask_radius, d));
	vec3 face = texture(face_tex, clamp(uv, 0.0, 1.0)).rgb;
	ALBEDO = mix(skin_color.rgb, face, mask);
	ROUGHNESS = 0.75;
}
