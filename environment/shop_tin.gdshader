shader_type spatial;

uniform sampler2D print_wrap : source_color, repeat_enable, filter_linear_mipmap;
uniform float motif_offset;
uniform vec3 tinplate : source_color = vec3(.76, .785, .81);

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = pow((COLOR.rgb + .055) / 1.055, vec3(2.4));
	}
}

void fragment() {
	// Negative V marks the pressed tinplate. The wrap has its own seam vertices.
	float metal = step(UV.y, -.5);
	vec3 paper = texture(print_wrap, UV + vec2(motif_offset, 0.)).rgb * COLOR.rgb;
	ALBEDO = mix(paper, tinplate, metal);
	METALLIC = .78 * metal;
	ROUGHNESS = mix(.76, .29, metal);
}
