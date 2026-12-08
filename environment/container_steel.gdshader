shader_type spatial;

uniform vec4 paint : source_color = vec4(.55, .19, .09, 1.0);
uniform vec4 oxide : source_color = vec4(.25, .14, .09, 1.0);
uniform float wear : hint_range(0.0, 1.0) = .45;
uniform bool floor_plate = false;

varying vec3 plate_point;

void vertex() {
	plate_point = VERTEX;
}

float plate_hash(vec2 cell) {
	return fract(sin(dot(mod(cell, 100.0), vec2(127.1, 311.7))) * 4375.8545);
}

float plate_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 local = fract(position);
	vec2 weight = local * local * (3.0 - 2.0 * local);
	return mix(
		mix(plate_hash(cell), plate_hash(cell + vec2(1.0, 0.0)), weight.x),
		mix(plate_hash(cell + vec2(0.0, 1.0)), plate_hash(cell + vec2(1.0)), weight.x),
		weight.y
	);
}

void fragment() {
	vec2 panel = floor_plate ? plate_point.xz : vec2(plate_point.x + plate_point.z, plate_point.y);
	float broad = plate_noise(panel * 4.1);
	float grain = plate_noise(panel * 57.0);
	float base = floor_plate ? 1.0 : 1.0 - smoothstep(-.74, -.12, panel.y);
	vec2 scratch_frequency = floor_plate ? vec2(132.0, 1.25) : vec2(91.0, 12.0);
	float streak = smoothstep(.73, .94, plate_noise(panel * scratch_frequency));
	float breakup = smoothstep(.34, .72, broad * .74 + grain * .26);
	float cut = streak * breakup * wear * (floor_plate ? 1.0 : .39);
	float abrasion = wear * base * breakup * (floor_plate ? .63 : .45);
	vec3 steel = vec3(.38, .36, .34);
	vec3 coating = paint.rgb * (.88 + broad * .20 + grain * .06);
	ALBEDO = mix(mix(coating, oxide.rgb, abrasion), steel, cut);
	ROUGHNESS = clamp(.58 + abrasion * .32 + grain * .10 - cut * .24, .38, .94);
	METALLIC = clamp(.32 + cut * .31 - abrasion * .19, .12, .68);
}
