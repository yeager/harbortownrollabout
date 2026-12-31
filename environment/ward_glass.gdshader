shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
varying vec3 room;

void vertex() {
	room = INSTANCE_CUSTOM.xyz;
}

void fragment() {
	vec2 edge = min(UV, 1.0 - UV);
	float reveal = 0.67 + 0.33 * smoothstep(0.0, 0.09, min(edge.x, edge.y * 1.93));
	float blur = max(fwidth(UV.y), 0.001);
	float blind = room.y * (1.0 - smoothstep(0.30 - blur, 0.30 + blur, UV.y));
	float rail = room.y * (1.0 - smoothstep(0.006, 0.009 + blur, abs(UV.y - 0.30)));
	float light = room.x * smoothstep(0.12, 0.85, night);
	vec3 sky = mix(vec3(0.19, 0.31, 0.37), vec3(0.044, 0.085, 0.10), UV.y);
	vec3 pane = mix(sky, vec3(0.46, 0.44, 0.36), blind * 0.76);
	ALBEDO = pane * reveal * (1.0 - 0.64 * night) * (1.0 - 0.70 * rail);
	ROUGHNESS = 0.20 + 0.14 * blind;
	EMISSION = vec3(1.0, 0.70, 0.38) * light * reveal * (0.62 - 0.37 * blind) * (1.0 - rail);
	// Only the large garden panes catch the open sky above the lawn.
	if (room.z > 0.5) {
		float elevation = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).y;
		vec3 outdoor = mix(vec3(0.034, 0.061, 0.047), vec3(0.14, 0.235, 0.30),
				smoothstep(-0.15, 0.12, elevation));
		EMISSION += outdoor * reveal * (1.0 - night);
	}
}
