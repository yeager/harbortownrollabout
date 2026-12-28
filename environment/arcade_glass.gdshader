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
uniform sampler2D display_art : source_color, filter_linear_mipmap, repeat_disable;
varying vec2 display_uv;
varying flat vec3 display_light;

void vertex() {
	float shade = VERTEX.y < 3.25 ? 0.59 : 1.0;
	float daylight = shade * (1.0 - 0.8 * night);
	vec3 warm = room.rgb * night * UV2.y;
	reflection = mix(sky.rgb, street.rgb, UV.y) * daylight + warm * (0.62 - UV.y * 0.22);
	curtain = blind.rgb * daylight + warm * 0.2;
	// Project the view ray 36 cm past the glass onto a 4.04 by 2.36 m display.
	vec3 eye = transpose(mat3(MODELVIEW_MATRIX)) * -MODELVIEW_MATRIX[3].xyz - VERTEX;
	display_uv = UV + vec2(-0.36 / 4.04, 0.36 / 2.36) * eye.xy / max(eye.z, 0.1);
	if (abs(VERTEX.x) > 6.75) {
		display_uv.x = 1.0 - display_uv.x;
	}
	display_light = (VERTEX.x < 0.0 ? vec3(0.76, 0.9, 1.0) : vec3(1.0, 0.91, 0.8)) * (0.53 + 0.3 * night);
}

void fragment() {
	if (UV2.x < 0.01) {
		ALBEDO = reflection * 0.42 + texture(display_art, display_uv).rgb * display_light;
	} else {
		ALBEDO = mix(curtain, reflection, smoothstep(UV2.x - 0.015, UV2.x + 0.015, UV.y));
	}
}
