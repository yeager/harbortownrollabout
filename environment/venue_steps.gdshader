shader_type spatial;

uniform float lamp_light;
varying vec3 local;
varying float top;

void vertex() {
	local = VERTEX;
	top = max(NORMAL.y, 0.0);
}

// Local spill from the opal fixtures in build_venue.py, without four light passes.
float spill(float step_number) {
	vec3 offset = vec3(-4.052, .77, 2.35) + step_number * vec3(0., .188, -.245) - local;
	float radius2 = dot(offset, offset);
	return max(offset.y, 0.) * max(1.0 - .32 * radius2, 0.) / (.15 + radius2);
}

void fragment() {
	// The same imported surface also contains the entrance handle.
	if (local.x < -3.9) {
		float edge = 1.0 - smoothstep(.014, .03, mod(2.4705 - local.z, .245));
		ALBEDO = vec3(.32, .295, .26) + vec3(.17 * edge * top * step(-1.0, local.z));
		ROUGHNESS = .81;
		if (lamp_light > 0.0) {
			float pool = spill(0.) + spill(5.) + spill(10.) + spill(14.);
			EMISSION = vec3(1., .71, .39) * lamp_light * pool * mix(.035, .66, top);
		}
	} else {
		ALBEDO = vec3(.42, .49, .5);
		ROUGHNESS = .23;
		METALLIC = .7;
	}
}
