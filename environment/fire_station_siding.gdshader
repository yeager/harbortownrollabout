shader_type spatial;

uniform vec4 ochre_red : source_color = vec4(0.58, 0.19, 0.14, 1.0);
uniform vec4 concrete : source_color = vec4(0.54, 0.53, 0.50, 1.0);
varying vec3 world;
varying vec3 across;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 face = mat3(MODEL_MATRIX) * NORMAL;
	across = abs(face.x) > abs(face.z) ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
}

void fragment() {
	float course = dot(world, across) / 0.18;
	float distance_to_center = fract(course) - 0.5;
	float footprint = max(fwidth(course), 0.002);
	float visible = 1.0 - smoothstep(0.13, 0.50, footprint);
	float timber = smoothstep(0.50, 0.50 + max(0.006, fwidth(world.y)), world.y);
	float edge = smoothstep(0.45 - footprint * 0.5, 0.50 + footprint * 0.5, abs(distance_to_center));
	float plank = fract(floor(course) * 0.618034);
	float relief = visible * timber;
	ALBEDO = mix(concrete.rgb, ochre_red.rgb, timber)
		* (1.0 + relief * (0.15 * (plank - 0.5) - 0.65 * edge));
	ROUGHNESS = 0.84 + 0.10 * relief * edge;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * across * sign(distance_to_center) * edge * relief * 0.55);
}
