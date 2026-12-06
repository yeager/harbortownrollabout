shader_type spatial;

uniform sampler2D finish_tile : filter_linear_mipmap, repeat_enable;
uniform vec4 shell_color : source_color = vec4(0.79, 0.17, 0.22, 1.0);
uniform vec4 collar_color : source_color = vec4(0.23, 0.26, 0.30, 1.0);
uniform vec4 band_color : source_color = vec4(0.94, 0.88, 0.75, 1.0);
varying vec3 shell_position;
varying float world_height;

float collar_ribs(float around, float height) {
	float span = smoothstep(0.39, 0.416, height) * (1.0 - smoothstep(0.435, 0.45, height));
	return span * smoothstep(0.32, 0.88, cos(around * TAU * 8.0));
}

void vertex() {
	shell_position = VERTEX;
	float around = atan(VERTEX.z, VERTEX.x) / TAU;
	VERTEX.xz += normalize(VERTEX.xz) * collar_ribs(around, VERTEX.y) * 0.004;
	world_height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

vec2 hex_cell(vec2 point) {
	vec2 step_size = vec2(1.0, 1.7320508);
	vec2 first = mod(point, step_size) - step_size * 0.5;
	vec2 second = mod(point - step_size * 0.5, step_size) - step_size * 0.5;
	return dot(first, first) < dot(second, second) ? first : second;
}

void fragment() {
	float band = smoothstep(0.197, 0.200, shell_position.y)
		* (1.0 - smoothstep(0.253, 0.256, shell_position.y));
	float around = atan(shell_position.z, shell_position.x) / TAU;
	float grain = texture(finish_tile, vec2(around * 4.0, shell_position.y * 5.0)).r;
	float height_above_water = world_height + 0.99;
	float wet = 1.0 - smoothstep(-0.02, 0.06, height_above_water);
	float submerged = 1.0 - smoothstep(-0.09, 0.0, height_above_water);
	// The shallow mould witness and scuffs follow the shell, including when it rolls.
	float pixel_height = max(fwidth(shell_position.y), 0.0005);
	float seam_distance = abs(shell_position.y + 0.018);
	float seam = (1.0 - smoothstep(0.001, 0.002 + pixel_height, seam_distance))
		* (1.0 - smoothstep(0.002, 0.009, pixel_height));
	float shoulder = max(1.0 - smoothstep(0.0, 0.018, abs(shell_position.y - 0.178)),
		1.0 - smoothstep(0.0, 0.018, abs(shell_position.y - 0.274)));
	float scuff_grain = texture(finish_tile, vec2(around * 12.0, shell_position.y * 48.0)).r;
	float scuff = shoulder * smoothstep(0.40, 0.82, scuff_grain);
	vec3 plastic = shell_color.rgb * (0.87 + grain * 0.23) * (1.0 - 0.20 * seam);
	plastic = mix(plastic, plastic * 0.70 + vec3(0.12, 0.085, 0.073), scuff * 0.50);
	// Read the sealed cell boundaries up close and fade them smoothly with distance.
	vec2 cell = abs(hex_cell(vec2(around * 48.0, (shell_position.y - 0.197) * 55.0)));
	float edge_distance = 0.5 - max(cell.x, dot(cell, vec2(0.5, 0.8660254)));
	float cell_pixel = max(length(fwidth(shell_position)) * 55.0, 0.01);
	float grid_line = (1.0 - smoothstep(0.014, 0.054 + cell_pixel, edge_distance))
		* (1.0 - smoothstep(0.10, 0.48, cell_pixel));
	float overlap = (1.0 - smoothstep(0.002, 0.006, abs(around)))
		* (1.0 - smoothstep(0.001, 0.006, length(fwidth(shell_position))));
	vec3 tape = band_color.rgb * (0.91 + grain * 0.10 - grid_line * 0.19 - overlap * 0.16);
	// The dark insert distributes the load from the metal rod into the moulded shell.
	float collar = smoothstep(0.381, 0.384 + pixel_height, shell_position.y);
	float rib = collar_ribs(around, shell_position.y);
	vec3 insert = collar_color.rgb * (0.86 + grain * 0.18 + rib * 0.28);
	ALBEDO = mix(mix(plastic, tape, band), insert, collar) * (1.0 - wet * 0.18);
	ALBEDO = mix(ALBEDO, ALBEDO * vec3(0.42, 0.68, 0.77), submerged);
	ROUGHNESS = mix(mix(0.51 + scuff * 0.22, 0.29 + grid_line * 0.22, band), 0.28, wet);
	ROUGHNESS = mix(ROUGHNESS, 0.69 - rib * 0.12, collar);
	SPECULAR = 0.45;
}
