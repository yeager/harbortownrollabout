shader_type spatial;

// Each triangle has one finish. Share a surface across the dark seals and vent alloy.
varying flat float alloy;
varying flat float paint;

void vertex() {
	paint = step(0.9, COLOR.r);
	alloy = step(0.5, COLOR.r);
}

void fragment() {
	vec3 seal = OUTPUT_IS_SRGB ? vec3(0.161, 0.180, 0.208) : vec3(0.022, 0.027, 0.036);
	vec3 aluminium = OUTPUT_IS_SRGB ? vec3(0.71, 0.725, 0.73) : vec3(0.462, 0.485, 0.491);
	ALBEDO = mix(seal, aluminium, alloy);
	ALBEDO = mix(ALBEDO, OUTPUT_IS_SRGB ? vec3(0.87, 0.89, 0.90) : vec3(0.73, 0.77, 0.79), paint);
	METALLIC = mix(alloy * 0.65, 0.24, paint);
	ROUGHNESS = mix(0.64, 0.36, alloy);
}
