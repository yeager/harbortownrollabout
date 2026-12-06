shader_type spatial;

varying vec3 wing_position;

void vertex() {
	wing_position = VERTEX;
}

void fragment() {
	// The plies lie along the airfoil span and chord, in model space.
	vec2 surface = wing_position.xz;
	vec2 weave = vec2(surface.x + surface.y, surface.y - surface.x) * 145.0;
	vec2 cell = floor(weave);
	vec2 yarn = fract(weave);
	bool warp_on_top = mod(cell.x - cell.y, 4.0) < 2.0;
	float strand = warp_on_top ? yarn.x : yarn.y;
	float cord = pow(max(0.0, sin(strand * PI)), .55);
	float footprint = max(fwidth(weave.x), fwidth(weave.y));
	float detail = 1.0 - smoothstep(.18, .56, footprint);
	float yarn_tone = (warp_on_top ? .85 : .49) * (.44 + .56 * cord);
	ALBEDO = vec3(.024, .027, .031) * mix(1.0, .74 + yarn_tone * .63, detail);
	ROUGHNESS = mix(.29, mix(.36, .24, cord), detail);
	METALLIC = .17;
}
