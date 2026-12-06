shader_type spatial;

uniform vec4 amber : source_color = vec4(1.0, 0.53, 0.14, 1.0);
uniform vec4 housing : source_color = vec4(0.19, 0.12, 0.065, 1.0);
varying vec2 lens_point;

void vertex() {
	lens_point = VERTEX.yz;
}

void fragment() {
	vec2 grid = lens_point / vec2(0.0026, 0.0030);
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	vec2 cell = fract(grid) - 0.5;
	float seam = smoothstep(0.40, 0.49, max(abs(cell.x), abs(cell.y)));
	float diagonal = step(0.0, cell.x + cell.y);
	float shade = mix(0.66, 1.10, diagonal);
	float rim = smoothstep(0.0105, 0.012, abs(lens_point.x));
	rim = max(rim, smoothstep(0.031, 0.0335, abs(lens_point.y)));
	float contrast = clamp(1.0 - 0.7 * length(fwidth(grid)), 0.0, 1.0);
	float prism = mix(0.86, shade * (1.0 - 0.36 * seam), contrast);
	ALBEDO = mix(amber.rgb * prism, housing.rgb, rim);
	ROUGHNESS = mix(0.28 + 0.14 * seam * contrast, 0.57, rim);
	SPECULAR = 0.54;
}
