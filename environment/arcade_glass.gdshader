shader_type spatial;
render_mode unshaded;

// The canopy shades the four shopfronts below the upper ribbon windows.
uniform float night : hint_range(0.0, 1.0);
uniform vec4 sky : source_color = vec4(0.42, 0.60, 0.67, 1.0);
uniform vec4 street : source_color = vec4(0.18, 0.30, 0.34, 1.0);
uniform vec4 blind : source_color = vec4(0.58, 0.56, 0.48, 1.0);
uniform vec4 room : source_color = vec4(0.92, 0.64, 0.39, 1.0);
varying vec3 reflection;
varying vec3 curtain;

void vertex() {
	float shade = VERTEX.y < 3.25 ? 0.59 : 1.0;
	float daylight = shade * (1.0 - 0.8 * night);
	vec3 warm = room.rgb * night * UV2.y;
	reflection = mix(sky.rgb, street.rgb, UV.y) * daylight + warm * (0.62 - UV.y * 0.22);
	curtain = blind.rgb * daylight + warm * 0.2;
}

void fragment() {
	ALBEDO = mix(curtain, reflection, smoothstep(UV2.x - 0.015, UV2.x + 0.015, UV.y));
}
