shader_type spatial;

uniform bool hopper = false;
uniform vec3 enamel : source_color = vec3(0.784, 0.384, 0.153);
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
}

void fragment() {
	vec3 paint = enamel;
	float metal = 0.04;
	float rough = 0.42;
	float aa = max(0.001, max(fwidth(local.z), fwidth(local.y)));
	if (hopper) {
		// Abrasion follows the feed direction across the inclined tray.
		float x = abs(local.x);
		float grain = sin(191.0*x + 1.5*local.z) * sin(73.0*x - local.z);
		float wear = (1.0 - smoothstep(0.18, 0.51, x)) * smoothstep(0.8, 0.98, face.y);
		wear *= 0.54 + 0.10 * grain * (1.0 - smoothstep(0.003, 0.016, fwidth(x)));
		paint = mix(paint, vec3(0.28, 0.25, 0.20), wear);
		metal += wear * 0.85;
		rough += wear * 0.20;
	} else if (abs(face.x) > 0.99) {
		// Service panel on the flat cheek, forward of the rotor bearing.
		vec2 p = local.zy - vec2(-0.421, 0.056);
		vec2 edge = abs(p) - vec2(0.165, 0.32);
		float seam = 1.0 - smoothstep(0.004, 0.006 + aa, abs(max(edge.x, edge.y)));
		paint *= 1.0 - seam * 0.77;
		vec2 bolt = abs(p) - vec2(0.135, 0.284);
		float rivet = 1.0 - smoothstep(0.012, 0.016 + aa, length(bolt));
		paint = mix(paint, vec3(0.32, 0.35, 0.34), rivet);
		metal += rivet * 0.75;
		float y = mod(p.y + 0.05, 0.10) - 0.05;
		float slot = max(abs(p.x) - 0.119, max(abs(p.y) - 0.245, abs(y) - 0.026));
		float mask = 1.0 - smoothstep(-aa, aa, slot);
		paint = mix(paint, mix(vec3(0.012), enamel * 1.25, smoothstep(0.005, 0.019, y)), mask);
		rough += mask * 0.22;
	}
	ALBEDO = paint;
	METALLIC = metal;
	ROUGHNESS = rough;
}
