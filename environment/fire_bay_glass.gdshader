shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform vec4 low : source_color = vec4(0.20, 0.30, 0.34, 1.0);
uniform vec4 high : source_color = vec4(0.43, 0.57, 0.62, 1.0);
varying vec2 pane;
varying flat float inside_bay;

void vertex() {
	pane = VERTEX.xy;
	inside_bay = step(0.0, NORMAL.z);
}

void fragment() {
	// Diffused light from the strip fixtures below the high windows.
	float height = clamp(pane.y / 1.16 + 0.5, 0.0, 1.0);
	float reveal = 1.0 - 0.30 * smoothstep(0.73, 0.89, abs(pane.x))
		- 0.25 * smoothstep(0.46, 0.58, abs(pane.y));
	ALBEDO = mix(low.rgb, high.rgb, height) * reveal;
	ROUGHNESS = 0.32;
	EMISSION = vec3(1.0, 0.81, 0.55) * night * reveal * mix(0.54, 0.19, height);
	EMISSION = mix(EMISSION, vec3(0.43, 0.62, 0.81) * (1.0 - night) * reveal * mix(0.4, 0.95, height), inside_bay);
}
