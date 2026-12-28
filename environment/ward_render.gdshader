shader_type spatial;

uniform vec3 plaster : source_color = vec3(0.855, 0.861, 0.847);
uniform vec3 stone : source_color = vec3(0.49, 0.51, 0.52);
varying vec2 wall;

void vertex() {
	// Keep the plinth continuous across the four boxes surrounding the vestibule.
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wall = vec2(abs(NORMAL.x) > 0.5 ? world.z : world.x, world.y);
}

void fragment() {
	vec2 pixel = max(fwidth(wall), vec2(0.001));
	float base = 1.0 - smoothstep(0.88 - pixel.y, 0.88 + pixel.y, wall.y);
	float reveal = 1.0 - smoothstep(0.012, 0.028 + pixel.y, abs(wall.y - 0.88));
	float end = abs(fract(wall.x / 1.5 + 0.5) - 0.5) * 1.5;
	float joint = base * (1.0 - smoothstep(0.003, 0.009 + pixel.x, end));
	float detail = 1.0 - smoothstep(0.025, 0.1, max(pixel.x, pixel.y));
	vec2 cell = floor(wall * 66.0);
	float grain = fract(52.982 * fract(dot(cell, vec2(0.06711, 0.00584)))) - 0.5;
	grain *= 1.0 - smoothstep(0.004, 0.024, length(pixel));
	float recess = max(reveal, joint) * detail;
	ALBEDO = mix(plaster, stone, base) * (1.0 + grain * 0.15 - recess * 0.44);
	ROUGHNESS = 0.86 - 0.2 * base + 0.15 * grain + 0.06 * recess;
}
