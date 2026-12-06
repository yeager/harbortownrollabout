shader_type spatial;

uniform sampler2D brushed_pattern : filter_linear_mipmap, repeat_enable;
uniform vec4 steel_color : source_color;
uniform bool is_post = false;
uniform bool is_handrail = false;
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform float snow_cover : hint_range(0.0, 1.0) = 0.0;
varying vec3 rail_position;

void vertex() {
	rail_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float rain_beads(vec2 position) {
	vec2 cell = floor(position);
	vec2 random = fract(sin(vec2(dot(cell, vec2(51.7, 27.1)),
		dot(cell, vec2(19.2, 73.4)))) * 43758.5);
	vec2 center = mix(vec2(0.28), vec2(0.72), random);
	float radius = mix(0.09, 0.24, random.y);
	float distance_to_center = length(fract(position) - center);
	float pixel = max(length(fwidth(position)), 0.001);
	float rounded_drop = 1.0 - smoothstep(radius * 0.26, radius + pixel * 0.5, distance_to_center);
	return rounded_drop * smoothstep(0.18, 0.49, random.x)
		* (1.0 - smoothstep(0.20, 0.75, pixel));
}

void fragment() {
	vec3 facing = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float along = is_post ? rail_position.y : rail_position.z;
	float across_a = is_post ? rail_position.z : rail_position.x;
	float across_b = is_post ? rail_position.x : rail_position.y;
	float weight = is_post ? abs(facing.z) : abs(facing.y);
	weight = smoothstep(0.35, 0.85, weight);
	float grain_a = texture(brushed_pattern, vec2(along * 2.8, across_a * 11.0)).r;
	float grain_b = texture(brushed_pattern, vec2(along * 2.8, across_b * 11.0)).r;
	float grain = mix(grain_a, grain_b, weight);
	float marks = texture(brushed_pattern, rail_position.zy * vec2(0.73, 1.8)).r;
	float splash_zone = is_post ? 1.0 - smoothstep(0.04, 0.23, rail_position.y)
		: smoothstep(0.12, 0.85, -facing.y);
	float deposit = splash_zone * smoothstep(0.45, 0.82, marks);
	float hand_wear = is_handrail ? smoothstep(0.28, 0.88, facing.y) : 0.0;
	vec3 brushed = steel_color.rgb * (0.87 + grain * 0.22 + hand_wear * 0.16);
	ALBEDO = mix(brushed, brushed * vec3(1.16, 0.83, 0.63), deposit * 0.46);
	ROUGHNESS = clamp(0.49 + (grain - 0.5) * 0.16 + deposit * 0.21 - hand_wear * 0.19, 0.25, 0.78);
	METALLIC = mix(0.68, 0.42, deposit);
	SPECULAR = 0.5;
	if (wet > 0.0) {
		float beads_a = rain_beads(vec2(along * (is_post ? 43.0 : 80.0), across_a * 85.0));
		float beads_b = rain_beads(vec2(along * (is_post ? 43.0 : 80.0), across_b * 85.0));
		float exposure = is_post ? 0.58 : mix(0.20, 1.0, smoothstep(-0.15, 0.72, facing.y));
		float beads = mix(beads_a, beads_b, weight) * smoothstep(0.17, 0.85, wet) * exposure;
		float film = wet * exposure;
		ALBEDO *= 1.0 - film * 0.08 - beads * 0.04;
		ROUGHNESS = mix(ROUGHNESS, 0.20, film * 0.64);
		ROUGHNESS = mix(ROUGHNESS, 0.16, beads);
		SPECULAR = 0.5 + beads * 0.23;
	}
	if (snow_cover > 0.0) {
		float drift = texture(brushed_pattern, rail_position.zx * vec2(0.64, 3.2)).r;
		float snow_line = mix(0.99, 0.58, snow_cover) + (drift - 0.5) * 0.18;
		float coating = smoothstep(snow_line - 0.05, snow_line + 0.05, facing.y)
			* smoothstep(0.06, 0.72, snow_cover);
		vec3 snow = vec3(0.78, 0.83, 0.88) * (0.90 + grain * 0.16);
		ALBEDO = mix(ALBEDO, snow, coating);
		ROUGHNESS = mix(ROUGHNESS, 0.91, coating);
		METALLIC *= 1.0 - coating;
		SPECULAR = mix(SPECULAR, 0.30, coating);
	}
}
