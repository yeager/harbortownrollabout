shader_type spatial;

uniform sampler2D registration_plate : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

void vertex() {
	// The separate surround overlaps this carrier by 2.3 mm.
	VERTEX.z += 0.004;
	// The curved tail panel has no UVs. Keep a 12 mm transparent margin around the plate.
	UV = (VERTEX.xy - vec2(0.0, 0.7634)) / vec2(0.544, -0.134) + 0.5;
}

void fragment() {
	vec4 plate = texture(registration_plate, UV);
	vec3 trim = OUTPUT_IS_SRGB ? vec3(0.1284, 0.1559, 0.1792) : vec3(0.015, 0.021, 0.027);
	ALBEDO = mix(trim, plate.rgb, plate.a);
	SPECULAR = 0.32;
	ROUGHNESS = mix(0.23, 0.37, plate.a);
	METALLIC = 0.03;
}
