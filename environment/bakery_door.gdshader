shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
varying vec2 pane;

void vertex() {
	pane = VERTEX.xy / vec2(0.42, 0.725);
}

void fragment() {
	// The surround shades the perimeter of the frosted pane.
	vec2 edge = smoothstep(vec2(0.68, 0.82), vec2(1.0), abs(pane));
	float reveal = (1.0 - 0.55 * edge.x) * (1.0 - 0.60 * edge.y);
	float height = pane.y * 0.5 + 0.5;
	float band = abs(abs(pane.y + 0.22) - 0.054);
	float width = max(fwidth(pane.y), 0.002);
	float etching = 1.0 - smoothstep(0.011, 0.011 + width, band);
	vec3 sky = mix(vec3(0.065, 0.135, 0.16), vec3(0.23, 0.39, 0.43), height);
	ALBEDO = mix(sky, vec3(0.58, 0.60, 0.52), etching) * reveal;
	ROUGHNESS = 0.26 + 0.46 * etching;
	EMISSION = vec3(1.0, 0.59, 0.24) * night * reveal * (0.32 + 0.49 * height + 0.14 * etching);
}
