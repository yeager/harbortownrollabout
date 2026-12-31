shader_type spatial;
render_mode cull_disabled;

uniform float lift = 0.0;

void vertex() {
	// Sliding slats and pull bar share one surface with the stationary bay.
	if (COLOR.a > 0.5) {
		float height = VERTEX.y + lift;
		VERTEX.y = min(height, 2.094);
		VERTEX.x -= clamp(height - 2.094, 0.0, 0.42);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	METALLIC = 0.18;
	ROUGHNESS = 0.42;
}
