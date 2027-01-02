shader_type spatial;

uniform vec4 lamps;
uniform float side;
varying vec3 lens;

void vertex() {
	lens = VERTEX;
}

void fragment() {
	// Each pod follows the trailer. The inboard cell is white.
	float x = -side * lens.x;
	ALBEDO = vec3(.034, .038, .044);
	METALLIC = .2;
	ROUGHNESS = .47;
	if (lens.z < -.031 && abs(x) < .117 && abs(lens.y) < .054) {
		float rib = .86 + .14 * cos(x * 771.);
		float seam = min(abs(x + .062), abs(x - .062));
		float glass = smoothstep(.0012, .0036, seam);
		bool indicator = x > .062;
		bool reverse = x < -.062;
		vec3 color = indicator ? vec3(.78, .193, .006) : (reverse ? vec3(.50, .54, .58) : vec3(.46, .008, .015));
		ALBEDO = mix(ALBEDO, color * rib, glass);
		METALLIC = .025;
		ROUGHNESS = .27;
		float power = indicator ? (lamps.z * side > 0. ? 3. : 0.) : (reverse ? lamps.y : lamps.x);
		EMISSION = color * glass * rib * power * 1.8;
	}
}
