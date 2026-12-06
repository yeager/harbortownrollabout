shader_type spatial;
render_mode cull_disabled;

uniform vec4 glass_color : source_color;
uniform float night : hint_range(0.0, 1.0) = 0.0;
varying float pane_height;

void vertex() {
	pane_height = VERTEX.y;
}

void fragment() {
	ALBEDO = glass_color.rgb;
	METALLIC = .23;
	ROUGHNESS = .20;
	// Ceiling fixtures give the reading room a diffuse glow strongest near the head.
	float ceiling_glow = smoothstep(-.8, .70, pane_height);
	EMISSION = vec3(.75, .40, .15) * night * mix(.17, .82, ceiling_glow);
}
