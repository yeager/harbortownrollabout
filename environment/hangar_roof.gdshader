shader_type spatial;

uniform vec3 lining : source_color = vec3(0.7152, 0.7484, 0.7484);
uniform vec3 zinc : source_color = vec3(0.39, 0.455, 0.49);
varying float course;
varying float exterior;

void vertex() {
	// Align the raised seams down both slopes at the same world spacing.
	course = (MODEL_MATRIX * vec4(VERTEX, 1.0)).z / 0.56;
	exterior = smoothstep(0.5, 0.95, NORMAL.y);
}

void fragment() {
	float footprint = fwidth(course);
	float fade = 1.0 - smoothstep(0.09, 0.36, footprint);
	float offset = fract(course) - 0.5;
	float edge = smoothstep(0.015, 0.075 + min(0.08, footprint * 0.5), abs(offset));
	float seam = (1.0 - edge) * fade * exterior;
	float slope = sign(offset) * edge * seam * 1.65;
	NORMAL = normalize(NORMAL - VIEW_MATRIX[2].xyz * slope);
	ALBEDO = mix(lining, zinc, exterior) * (1.0 - 0.22 * seam);
	METALLIC = 0.14 + 0.24 * exterior;
	ROUGHNESS = 0.67 - 0.13 * exterior + 0.1 * seam;
}
