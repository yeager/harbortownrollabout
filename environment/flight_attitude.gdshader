shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec3 aircraft_up = vec3(0.0, 1.0, 0.0);
varying vec2 screen_point;

void vertex() {
	// PlaneMesh is rotated so its local Z points upward in the panel.
	screen_point = VERTEX.xz / vec2(0.1495, 0.0515);
}

void fragment() {
	vec3 sightline = vec3(screen_point * vec2(0.58, 0.20), 1.0);
	float elevation = dot(sightline, aircraft_up);
	float transition_width = max(fwidth(elevation), 0.001);
	vec3 sky = vec3(0.12, 0.40, 0.64);
	vec3 ground = vec3(0.39, 0.26, 0.15);
	vec3 face = mix(ground, sky, smoothstep(-transition_width, transition_width, elevation));
	float horizon = 1.0 - smoothstep(0.003, 0.003 + transition_width, abs(elevation));

	// The fixed reference bars stay with the aircraft when the background banks.
	float reference_height = 1.0 - smoothstep(0.027, 0.046, abs(screen_point.y));
	float reference_left = step(-0.49, screen_point.x) * step(screen_point.x, -0.13);
	float reference_right = step(0.13, screen_point.x) * step(screen_point.x, 0.49);
	float reference = reference_height * (reference_left + reference_right);
	ALBEDO = mix(mix(face, vec3(0.89, 0.95, 0.95), horizon), vec3(0.96, 0.75, 0.30), reference);
}
