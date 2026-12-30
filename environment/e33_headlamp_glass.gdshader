shader_type spatial;
render_mode cull_back;

uniform float high_beam_energy = 0.0;

varying vec2 lens;
varying float projector;

void vertex() {
	projector = step(0.574, abs(VERTEX.x));
	lens = vec2(abs(VERTEX.x) - mix(0.461, 0.687, projector), VERTEX.y - 0.6789);
}

void fragment() {
	vec2 grid = lens / vec2(0.0105, 0.024);
	float detail_fade = 1.0 - smoothstep(0.20, 0.55, max(fwidth(grid.x), fwidth(grid.y)));
	float flutes = cos(grid.x * TAU) * detail_fade;
	float facets = cos(grid.y * TAU) * detail_fade;
	float radius = length(lens);
	float edge = smoothstep(0.076, 0.096, radius);
	// The outer projector sits behind clear glass. The inner reflector
	// carries the vertical flutes all the way across its smaller bulb cap.
	float cap = 1.0 - smoothstep(0.012, 0.021, radius - 0.025 * projector);
	float silver = smoothstep(-0.027, 0.018, -lens.y + flutes * 0.006);
	float ribs = (0.10 * flutes + 0.035 * facets) * (1.0 - projector * cap);
	float bowl = (0.38 + 0.40 * silver + ribs) * (1.0 - 0.62 * edge);
	float glint = 1.0 - smoothstep(0.003, 0.013, length(lens - vec2(-0.012, 0.017)));
	float optic = 0.34 + 0.27 * (1.0 - silver) + projector * 0.40 * glint;
	float glass = mix(bowl, optic, cap);
	ALBEDO = vec3(0.85, 0.90, 0.95) * glass;
	METALLIC = 0.42;
	ROUGHNESS = 0.23 - 0.07 * flutes - 0.08 * cap;
	EMISSION = vec3(0.34, 0.37, 0.39) * glass + vec3(1.0, 0.953, 0.89) * high_beam_energy;
}
