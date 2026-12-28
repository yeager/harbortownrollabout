shader_type spatial;

uniform float high_beam_energy = 0.0;
varying vec2 lens;

void vertex() {
	// Local half extents of the classic estate's rectangular glass.
	lens = VERTEX.xy / vec2(0.175, 0.1025);
}

void fragment() {
	vec2 p = abs(lens);
	float rim = smoothstep(0.84, 0.99, max(p.x, p.y));
	float bowl = 1.0 - smoothstep(0.12, 1.02, length(lens * vec2(1.19, 1.0)));
	float band = smoothstep(0.46, 0.51, p.y);
	// Fade the pressed glass profile before the ribs become subpixel.
	vec2 grid = lens * vec2(16.0, 3.0);
	vec2 visibility = 1.0 - smoothstep(vec2(0.18), vec2(0.54), fwidth(grid));
	vec2 ribs = cos(TAU * grid) * visibility;
	float prism = ribs.x * (0.13 - 0.06 * band) + ribs.y * 0.046;
	float silver = 0.48 - 0.16 * lens.y + 0.20 * bowl - 0.09 * band + prism;
	ALBEDO = vec3(0.95, 0.98, 1.0) * silver * (1.0 - 0.73 * rim);
	ROUGHNESS = 0.26 - 0.08 * ribs.x + 0.13 * rim;
	METALLIC = 0.38 + 0.15 * bowl;
	EMISSION = vec3(1.0, 0.93, 0.78) * (1.0 - 0.82 * rim)
		* (0.185 + 0.18 * bowl + 0.43 * prism + high_beam_energy * (0.52 + 0.48 * bowl + prism));
}
