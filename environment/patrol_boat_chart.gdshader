shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 canal_bounds;
uniform vec4 basin_bounds;
uniform vec4 pier_bounds;
uniform vec2 chart_center;
uniform vec2 course_vector = vec2(0.0, -1.0);
uniform vec2 patrol_target;
uniform bool show_target = false;
varying vec2 chart_offset;

void vertex() {
	// The panel's local Z points down on the north-up chart.
	chart_offset = VERTEX.xz / 0.00115;
}

float inside_rect(vec2 point, vec4 bounds) {
	vec2 lower = step(bounds.xy, point);
	vec2 upper = step(point, bounds.zw);
	return lower.x * lower.y * upper.x * upper.y;
}

void fragment() {
	vec2 point = chart_center + chart_offset;
	float water = max(inside_rect(point, canal_bounds), inside_rect(point, basin_bounds));
	vec3 color = mix(vec3(0.20, 0.29, 0.27), vec3(0.16, 0.42, 0.55), water);
	float bridge = 1.0 - smoothstep(1.0, 2.4, min(abs(point.y + 48.0), abs(point.y)));
	float pier = inside_rect(point, pier_bounds);
	color = mix(color, vec3(0.58, 0.57, 0.46), max(bridge * water, pier));
	if (show_target) {
		vec2 offset = patrol_target - chart_center;
		// Inset the marker so the complete arrow stays inside the display.
		vec2 edge = vec2(45.0, 27.0);
		float edge_ratio = max(abs(offset.x) / edge.x, abs(offset.y) / edge.y);
		float target;
		if (edge_ratio <= 1.0) {
			target = 1.0 - smoothstep(3.0, 4.0, length(chart_offset - offset));
		} else {
			vec2 direction = normalize(offset);
			vec2 marker = chart_offset - offset / edge_ratio;
			float ahead = dot(marker, direction);
			float across = abs(dot(marker, vec2(-direction.y, direction.x)));
			target = smoothstep(-4.5, -3.2, ahead) * (1.0 - smoothstep(3.5, 4.5, ahead))
				* (1.0 - smoothstep(0.0, 0.9, across - (4.5 - ahead) * 0.55));
		}
		color = mix(color, vec3(1.0, 0.66, 0.22), target);
	}
	float forward = dot(chart_offset, course_vector);
	float side = abs(dot(chart_offset, vec2(-course_vector.y, course_vector.x)));
	float arrow = step(-3.0, forward) * step(forward, 6.0) * (1.0 - smoothstep(0.0, 1.0, side - (6.0 - forward) * 0.42));
	ALBEDO = mix(color, vec3(0.80, 1.0, 0.95), arrow);
}
