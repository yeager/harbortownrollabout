shader_type spatial;

varying vec2 floor_position;

void vertex() {
	floor_position = VERTEX.xz;
}

float noise_at(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	vec4 samples = fract(sin(vec4(0.0, 127.1, 311.7, 438.8)
		+ dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(samples.x, samples.y, blend.x), mix(samples.z, samples.w, blend.x), blend.y);
}

float coverage(float distance_from_edge, float footprint) {
	return 1.0 - smoothstep(-footprint, footprint, distance_from_edge);
}

void fragment() {
	vec2 point = floor_position;
	float footprint = max(fwidth(point.x), fwidth(point.y));
	float antialias = max(footprint, .0005);
	float aggregate = mix(noise_at(point * 190.0), .5, smoothstep(.001, .009, footprint));
	float mottling = noise_at(point * 1.8);
	vec3 concrete = mix(vec3(.29,.30,.28), vec3(.43,.43,.39), .25 + .45*mottling + .30*aggregate);

	// Grate panels span all three bays just inside the doors.
	vec2 drain = vec2(point.x, point.y - 5.57);
	float channel = coverage(max(abs(drain.x) - 6.93, abs(drain.y) - .117), antialias);
	float panel_x = mod(drain.x + 6.93, .66);
	float panel_edge = min(panel_x, .66 - panel_x);
	float slots_x = abs(mod(panel_x, .066) - .033);
	float slot = coverage(max(slots_x - .016, abs(drain.y) - .073), antialias)
		* (1.0 - smoothstep(.006, .027, footprint));
	float seam = coverage(panel_edge - .004, antialias);
	float opening = max(slot, seam);
	vec3 steel = mix(vec3(.18,.20,.20), vec3(.34,.36,.35), noise_at(point * 28.0));
	ALBEDO = mix(concrete, mix(steel, vec3(.045,.050,.047), opening), channel);
	METALLIC = channel * (1.0 - opening) * .63;
	ROUGHNESS = mix(.63, mix(.45, .90, opening), channel);
}
