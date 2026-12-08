shader_type spatial;

uniform vec4 polymer_color : source_color;
uniform float polymer_roughness = 0.62;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 grain = local_position * 620.0;
	vec3 cell = floor(grain);
	float seed = fract(sin(dot(cell, vec3(127.1, 311.7, 74.7))) * 43758.5453) - 0.5;
	float visible_grain = 1.0 - smoothstep(0.35, 1.25, length(fwidth(grain)));
	ALBEDO = polymer_color.rgb * (1.0 + seed * 0.085 * visible_grain);
	ROUGHNESS = polymer_roughness + seed * 0.13 * visible_grain;
}
