shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 farbe : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float kraft = 0.2;
void fragment() {
	float rand = smoothstep(0.0, 0.35, UV.x) * smoothstep(1.0, 0.65, UV.x);
	ALBEDO = farbe.rgb * kraft * rand * pow(1.0 - UV.y, 1.4);
}
