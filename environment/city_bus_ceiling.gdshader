shader_type spatial;

uniform vec4 laminate_color : source_color = vec4(0.83, 0.82, 0.76, 1.0);
uniform float laminate_roughness = 0.83;

varying vec3 panel_position;

void vertex() {
	panel_position = VERTEX;
}

void fragment() {
	vec2 grain = panel_position.xz * 340.0;
	vec2 cell = floor(grain);
	float seed = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	float grain_visibility = 1.0 - smoothstep(0.38, 1.2, length(fwidth(grain)));
	ALBEDO = laminate_color.rgb * (1.0 + (seed - 0.5) * 0.10 * grain_visibility);
	ROUGHNESS = laminate_roughness;
}
