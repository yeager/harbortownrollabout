shader_type spatial;
render_mode cull_disabled;

// UV2.x selects a circuit. Each lens has its own local UVs and vertex tint.
uniform vec4 lamps; // Brake, reverse, signed indicator and beacon.
uniform float front_beam;
varying float side;

void vertex() {
	side = sign(VERTEX.x);
}

void fragment() {
	float circuit = UV2.x;
	float power = 0.0;
	if (circuit > 4.5) {
		if (lamps.w == 2.0 || lamps.w * side > 0.0) {
			power = 3.0;
		}
	} else if (circuit > 3.5) {
		power = lamps.z * side > 0.0 ? 2.8 : 0.0;
	} else if (circuit > 2.5) {
		power = lamps.y;
	} else if (circuit > 1.5) {
		power = lamps.x;
	} else if (circuit > 0.5) {
		power = front_beam;
	}
	float edge = smoothstep(0.57, 1.0, length(UV * vec2(0.65, 1.0)));
	float ribs = (0.86 + 0.09 * cos(UV.x * 38.0)) * (1.0 - 0.52 * edge);
	float highlight = exp(-48.0 * pow(abs(UV.y - 0.47), 2.0));
	ALBEDO = COLOR.rgb * ribs * 0.63 + vec3(0.035 + 0.115 * highlight);
	ROUGHNESS = circuit < 0.5 ? 0.52 : 0.22;
	EMISSION = power * ribs * COLOR.rgb;
}
