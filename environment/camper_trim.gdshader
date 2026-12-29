shader_type spatial;

// Each triangle has one finish. Share a surface across the dark seals and vent alloy.
varying flat float alloy;

void vertex() {
	alloy = step(0.5, COLOR.r);
}

void fragment() {
	vec3 seal = OUTPUT_IS_SRGB ? vec3(0.161, 0.180, 0.208) : vec3(0.022, 0.027, 0.036);
	vec3 aluminium = OUTPUT_IS_SRGB ? vec3(0.71, 0.725, 0.73) : vec3(0.462, 0.485, 0.491);
	ALBEDO = mix(seal, aluminium, alloy);
	METALLIC = alloy * 0.65;
	ROUGHNESS = mix(0.64, 0.36, alloy);
}
