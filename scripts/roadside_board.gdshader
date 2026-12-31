shader_type spatial;
uniform vec4 lamps;

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.53;
	METALLIC = 0.09;
	// The panel UV selects the steady cross (1) or either roof lens (2, 3).
	float lens = round(UV.x);
	float group = lens > 3.0 ? lens - 3.0 : lens;
	if (group > 0.0) {
		ROUGHNESS = 0.26;
		bool steady = lamps.w == 2.0;
		bool active = group == 1.0 ? lamps.w != 0.0 : lamps.w == (group == 2.0 ? -1.0 : 1.0);
		if (steady || active) {
			EMISSION = lens > 3.0 ? vec3(3.0, 0.94, 0.03) : vec3(1.7, 0.33, 0.006);
		}
	}
}
