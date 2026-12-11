uniform bool work_map_active = false;
uniform sampler2D work_map : hint_default_black, filter_linear, repeat_disable;
uniform vec4 work_bounds = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec4 work_limits;

vec3 sample_ground_work(vec2 point) {
	vec2 uv = (clamp(point, work_limits.xy, work_limits.zw) - work_bounds.xy) / work_bounds.zw;
	if (work_map_active && all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)))) {
		return texture(work_map, uv).rgb;
	}
	return vec3(0.0);
}
