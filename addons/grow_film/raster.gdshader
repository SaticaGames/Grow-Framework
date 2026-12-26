shader_type canvas_item;
// Clean Pixel: wenige Farbstufen mit festem Raster, dazu ein leichtes Leuchten.
uniform float stufen = 26.0;
uniform float dunkel = 0.0;
const float B[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 gr = 1.0 / TEXTURE_PIXEL_SIZE;
	ivec2 q = ivec2(floor(UV * gr));
	vec3 c = texture(TEXTURE, UV).rgb;
	vec3 g = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		vec2 o = vec2(cos(float(i) * 0.785), sin(float(i) * 0.785)) * (i % 2 == 0 ? 3.0 : 7.0);
		g += max(texture(TEXTURE, UV + o * TEXTURE_PIXEL_SIZE).rgb - 0.78, 0.0);
	}
	c += g * 0.10;
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.22);
	c *= 1.0 - dunkel;
	float b = (B[(q.x & 3) + (q.y & 3) * 4] + 0.5) / 16.0 - 0.5;
	c = floor(c * stufen + 0.5 + b * 0.8) / stufen;
	COLOR = vec4(c, 1.0);
}
