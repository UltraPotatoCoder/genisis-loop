shader_type spatial;
// Feixe de luz por baixo dos candeeiros: cone aditivo que se desvanece nas bordas, em baixo e perto da câmara.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.38);
uniform float strength : hint_range(0.0, 1.0) = 0.16;
uniform float falloff : hint_range(0.2, 4.0) = 1.5;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float edge = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float down = clamp(UV.y, 0.0, 1.0); // 0 em cima, 1 no chão
	float near = smoothstep(0.6, 3.5, length(VERTEX));
	float streak = 0.88 + 0.12 * sin(local_pos.y * 3.0 - TIME * 0.35 + local_pos.x * 2.0);
	ALBEDO = color * pow(edge, 2.2) * pow(1.0 - down, falloff) * strength * near * streak;
}
