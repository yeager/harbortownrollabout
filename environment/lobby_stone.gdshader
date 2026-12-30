shader_type spatial;

uniform vec4 limestone : source_color;
uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain_rm : repeat_enable, filter_linear_mipmap;
varying vec2 wall;
varying vec2 panel;

void vertex() {
	// Fit sixteen slabs along the front and eight on each return.
	vec3 up = abs(NORMAL.y) > 0.9 ? vec3(0., 0., 1.) : vec3(0., 1., 0.);
	TANGENT = cross(up, NORMAL);
	BINORMAL = cross(NORMAL, TANGENT);
	wall = vec2(dot(VERTEX, TANGENT), VERTEX.y + 2.16);
	panel = wall / vec2(abs(NORMAL.x) > 0.5 ? 12.10 / 8.0 : 23.34 / 16.0, 0.72);
}

void fragment() {
	vec2 footprint = max(fwidth(panel), vec2(0.0001));
	vec2 edge = abs(fract(panel + 0.5) - 0.5);
	vec2 gap = vec2(0.004, 0.008);
	vec2 coverage = clamp((gap - edge) / footprint + 0.5, 0.0, 1.0) * min(2.0 * gap / footprint, vec2(1.0));
	float joint = max(coverage.x, coverage.y);
	float base = 1.0 - smoothstep(0.71, 0.73, wall.y);
	vec2 uv = wall * 0.86;
	float grit = texture(mineral, uv).r;
	float shade = fract(dot(floor(panel), vec2(0.37, 0.61)));
	ALBEDO = limestone.rgb * (0.65 + 0.28 * grit + 0.07 * shade) * (1.0 - 0.26 * base) * (1.0 - 0.55 * joint);
	ROUGHNESS = mix(texture(grain_rm, uv).g * 0.87, 0.96, joint);
	NORMAL_MAP = texture(grain_normal, uv).rgb;
	NORMAL_MAP_DEPTH = 0.36;
}
