shader_type spatial;

// Living-area windows sit on opaque insulation. Keep them in the opaque pass.
varying float height;
varying float reflected_elevation;

void vertex() {
	height = VERTEX.y;
	vec3 incident = normalize((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 normal = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	reflected_elevation = (INV_VIEW_MATRIX * vec4(reflect(incident, normal), 0.0)).y;
}

void fragment() {
	float sky = smoothstep(-0.45, 0.18, reflected_elevation + height * 0.55);
	ALBEDO = mix(vec3(0.032, 0.063, 0.080), vec3(0.115, 0.21, 0.27), sky);
	METALLIC = 0.22;
	ROUGHNESS = 0.17;
}
