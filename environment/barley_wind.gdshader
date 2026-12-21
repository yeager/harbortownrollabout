shader_type spatial;
global uniform float harbor_scene_time;
render_mode world_vertex_coords, cull_disabled;

uniform vec4 plant_color : source_color = vec4(1.0);
uniform float field_ground;
uniform float wind_strength = 1.0;

void vertex() {
	// Identical world-space deformation keeps stems, leaves and ears aligned.
	vec2 field = VERTEX.xz;
	float height = max(0.0, VERTEX.y - field_ground);
	float weight = height * height;
	float gust = sin(dot(field, vec2(0.59, 0.41)) - harbor_scene_time * 1.46);
	float ripple = sin(dot(field, vec2(1.62, -0.83)) - harbor_scene_time * 2.71);
	VERTEX.xz += wind_strength * weight * (
		vec2(0.095, 0.052) * gust + vec2(0.023, -0.019) * ripple
	);
}

void fragment() {
	ALBEDO = plant_color.rgb * COLOR.rgb;
	ROUGHNESS = 0.88;
}
