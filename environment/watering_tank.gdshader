shader_type spatial;

uniform vec3 enamel : source_color = vec3(0.353, 0.620, 0.690);
uniform vec3 steel : source_color = vec3(0.60, 0.65, 0.65);

void fragment() {
	// The mesh marks the rolled bands in white and the painted shell in black.
	ALBEDO = mix(enamel, steel, COLOR.r);
	METALLIC = 0.78 * COLOR.r;
	ROUGHNESS = mix(0.35, 0.33, COLOR.r);
}
