shader_type spatial;

varying vec3 local_point;
uniform float pigment_strength : hint_range(0.0, 1.0) = 0.0;

uniform bool linden_root_moss = false;
uniform bool spruce_scales = false;
uniform bool oak_plates = false;
uniform bool oak_root_flare = false;

void vertex() {
	if (oak_root_flare) {
		float angle = atan(VERTEX.z, VERTEX.x);
		float height = VERTEX.y;
		// Unequal buttresses curve into the trunk over the existing lower rings.
		float twist = angle + height * 0.75;
		float flare = 0.12 * pow(max(0.0, cos(twist - 0.2)), 14.0)
			+ 0.16 * pow(max(0.0, cos(twist - 1.65)), 10.0)
			+ 0.10 * pow(max(0.0, cos(twist - 3.14)), 17.0)
			+ 0.14 * pow(max(0.0, cos(twist - 4.65)), 12.0);
		VERTEX.xz += vec2(cos(angle), sin(angle)) * flare
			* pow(clamp(1.0 - height / 0.43, 0.0, 1.0), 2.0);
	}
	local_point = VERTEX;
}

void fragment() {
	float height = local_point.y;
	float angle = atan(local_point.z, local_point.x);
	float wobble = sin(height * 4.7 + sin(angle * 3.0)) * 0.7
		+ sin(height * 11.0 - angle * 2.0) * 0.16;
	float phase = angle * 17.0 + wobble;
	float pixel_width = fwidth(phase);
	float groove = smoothstep(0.40, 0.94, cos(phase));
	float grain = sin(angle * 41.0 + wobble + 0.4 * sin(height * 5.3));
	float detail = 1.0 - smoothstep(0.18, 1.3, pixel_width);
	float ridge = clamp(0.55 + detail * (0.36 - 0.83 * groove + 0.12 * grain), 0.0, 1.0);
	vec3 bark = mix(vec3(0.047,0.036,0.025),vec3(0.20,0.155,0.103),ridge);
	ALBEDO = mix(bark, COLOR.rgb * (0.50 + 0.60 * ridge), pigment_strength);
	if (spruce_scales) {
		// Irregular, staggered scales wrap around the stem without a seam.
		float column = angle * (22.0 / TAU);
		float course = height * 21.0 + 0.19 * sin(angle * 11.0 + height * 14.0);
		column += 0.48 * floor(course) + 0.11 * sin(height * 31.0 - angle * 9.0);
		vec2 cell = fract(vec2(column, course));
		vec2 edge = min(cell, vec2(1.0) - cell);
		float plate = smoothstep(0.010, 0.095, min(edge.x * 0.83, edge.y));
		float grain_detail = 1.0 - smoothstep(0.11, 0.48, fwidth(course));
		float fleck = sin(angle * 39.0 + height * 37.0) * sin(height * 24.0 - angle * 21.0);
		vec3 scale_color = mix(vec3(0.052, 0.041, 0.033), vec3(0.205, 0.163, 0.123), plate);
		scale_color *= 1.0 + fleck * 0.15;
		ALBEDO = mix(vec3(0.166, 0.132, 0.101), scale_color, grain_detail);
	}
	if (oak_plates) {
		// The longer fissures wander and break into staggered, short plates.
		float column = angle * (27.0 / TAU)
			+ 0.30 * sin(height * 2.8 + angle * 6.0)
			+ 0.12 * sin(height * 9.0 - angle * 11.0);
		float strip = mod(floor(column), 27.0);
		float rows = height * (3.4 + 0.85 * sin(strip * 2.39)) + sin(strip * 4.12) * 2.0;
		rows += 0.38 * (fract(column) - 0.5);
		vec2 plate = abs(fract(vec2(column, rows)) - vec2(0.5));
		float long_fissure = smoothstep(0.33, 0.49, plate.x);
		float short_fissure = smoothstep(0.45, 0.50, plate.y) * 0.57;
		float fissure = max(long_fissure, short_fissure);
		float flake = sin(angle * 93.0 + height * 25.0) * sin(angle * 73.0 - height * 36.0);
		float plate_shade = 0.88 + 0.12 * sin(strip * 4.91 + floor(rows) * 3.17);
		vec3 light_bark = vec3(0.207, 0.177, 0.144) * (plate_shade + 0.105 * flake);
		vec3 dark_bark = vec3(0.054, 0.043, 0.033);
		float radius = max(length(local_point.xz), 0.08);
		float footprint = length(fwidth(local_point)) / radius;
		float plate_detail = 1.0 - smoothstep(0.08, 0.29, footprint);
		ALBEDO = mix(vec3(0.145, 0.117, 0.089), mix(light_bark, dark_bark, fissure), plate_detail);
	}

	ROUGHNESS = 0.96;
	if (linden_root_moss) {
		// Irregular patches follow the shaded side and peter out above the roots.
		float shade = 0.5 + 0.5 * cos(angle - 1.2);
		float edge = 0.32 + 0.17 * shade + 0.09 * sin(angle * 5.0)
			+ 0.06 * sin(angle * 13.0 + height * 8.0);
		float islands = sin(angle * 19.0 + height * 35.0) * sin(angle * 8.0 - height * 28.0);
		float coverage = smoothstep(-0.02, 0.07, edge - height + 0.065 * islands)
			* smoothstep(0.10, 0.72, shade + 0.20 * islands);
		float tuft = sin(angle * 83.0 - height * 141.0) * sin(angle * 69.0 + height * 106.0);
		tuft *= 1.0 - smoothstep(0.1, 0.8, fwidth(height * 141.0) + fwidth(angle * 83.0));
		vec3 moss = mix(vec3(0.075, 0.093, 0.032), vec3(0.180, 0.242, 0.082),
			clamp(0.45 + 0.22 * tuft + 0.20 * ridge, 0.0, 1.0));
		ALBEDO = mix(ALBEDO, moss, 0.82 * coverage);
		ROUGHNESS = mix(ROUGHNESS, 0.89, coverage);
	}
}
