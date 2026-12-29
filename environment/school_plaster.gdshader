shader_type spatial;
render_mode cull_disabled;

uniform vec3 pigment : source_color;
uniform float base_roughness = 0.91;
uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain_rm : repeat_enable, filter_linear_mipmap;
varying vec2 wall;
varying float facade;

void vertex() {
	// Project each flat bay once. The trim returns only on front and rear walls.
	facade = abs(NORMAL.z);
	vec3 up = abs(NORMAL.y) > 0.9 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	TANGENT = normalize(cross(up, NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
	wall = vec2(dot(VERTEX, TANGENT), VERTEX.y);
}

void fragment() {
	vec2 uv = wall * 1.5;
	float grit = texture(mineral, uv).r;
	// Follow the 680 mm stone base and the limestone course at 3.08 m.
	float splash = 1.0 - smoothstep(0.68, 0.98 + grit * 0.19, wall.y);
	float ledge = smoothstep(2.94, 3.08, wall.y) * (1.0 - smoothstep(3.08, 3.16, wall.y));
	ALBEDO = pigment * mix(0.35, 1.0, grit) * (1.0 - 0.23 * splash - 0.32 * ledge * facade);
	NORMAL_MAP = texture(grain_normal, uv).rgb;
	ROUGHNESS = base_roughness * texture(grain_rm, uv).g;
}
