shader_type spatial;
render_mode depth_draw_never;

uniform bool safety_marks = true;

varying vec2 pane;

void vertex() {
	pane = VERTEX.xy;
}

void fragment() {
	float ink = 0.0;
	if (safety_marks) {
		// Two rows at 45 and 5 cm below the door pane centre.
		vec2 cell = vec2((fract(pane.x / 0.125 + 0.5) - 0.5) * 0.125,
			abs(pane.y + 0.20) - 0.25);
		float dist = length(cell);
		float width = max(fwidth(dist), 0.001);
		ink = 1.0 - smoothstep(0.029 - width, 0.029 + width, dist);
	}
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float reflectance = edge * edge * edge;
	ALBEDO = mix(vec3(0.23, 0.51, 0.45), vec3(0.94, 0.92, 0.82), ink);
	ROUGHNESS = mix(0.12, 0.66, ink);
	ALPHA = mix(0.21 + 0.55 * reflectance, 0.94, ink);
}
