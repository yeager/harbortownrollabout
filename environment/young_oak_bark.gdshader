shader_type spatial;

void fragment() {
	// Cylinder sides keep their own circumference and length after lot batching.
	float angle = UV.x * TAU;
	float height = (0.5 - UV.y) * 5.5;
	float drift = sin(height * 4.7 + angle * 3.0) + 0.32 * sin(height * 13.0 - angle * 7.0);
	float phase = angle * 19.0 + drift;
	float detail = 1.0 - smoothstep(0.45, 2.4, fwidth(phase));
	float split = smoothstep(0.45, 0.99, cos(phase))
		* smoothstep(-0.85, 0.35, sin(height * 9.0 + angle * 11.0));
	float grain = sin(angle * 47.0 + drift * 2.3);
	float relief = detail * (0.17 - split + 0.12 * grain);
	ALBEDO = vec3(0.146, 0.122, 0.094) * (1.0 + 0.76 * relief);
	ROUGHNESS = 0.93 - 0.06 * relief;
	NORMAL_MAP = vec3(0.5 - 0.16 * detail * sin(phase) * split, 0.5, 1.0);
}
