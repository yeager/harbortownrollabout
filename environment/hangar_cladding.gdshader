shader_type spatial;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 across = abs(n.x) > abs(n.z) ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
	float panel = dot(world, across) / 0.36;
	float fade = 1.0 - smoothstep(0.12, 0.48, fwidth(panel));
	float fold = fract(panel) - 0.5;
	float edge = smoothstep(0.04, 0.15, abs(fold));
	float slope = sign(fold) * edge * (1.0 - edge) * 2.0 * fade;
	float seam = (1.0 - edge) * fade;
	float skirt = 1.0 - smoothstep(1.7, 1.7 + max(0.01, fwidth(world.y)), world.y);
	ALBEDO = mix(vec3(0.47, 0.52, 0.52), vec3(0.052, 0.13, 0.205), skirt) * (1.0 - seam * 0.28);
	ROUGHNESS = 0.53 + 0.19 * seam;
	METALLIC = 0.09;
	NORMAL = normalize(NORMAL - mat3(VIEW_MATRIX) * across * slope);
}
