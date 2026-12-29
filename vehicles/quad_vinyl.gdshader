shader_type spatial;

uniform bool backrest;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 side : source_color = vec3(0.165, 0.178, 0.18);
uniform vec3 insert : source_color = vec3(0.27, 0.29, 0.295);
uniform vec3 piping : source_color = vec3(0.77, 0.37, 0.12);
varying vec3 panel;

void vertex() {
	// Both seating faces use local metres, with positive depth toward the rider.
	panel = backrest ? VERTEX.xyz : VERTEX.xzy;
}

void fragment() {
	vec2 extent = backrest ? vec2(0.162, 0.109) : vec2(0.159, 0.397);
	vec2 q = abs(panel.xy) - extent + 0.048;
	float edge = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - 0.048;
	float aa = max(fwidth(edge), 0.0004);
	float front = smoothstep(0.046, 0.064, panel.z);
	float center = front * (1.0 - smoothstep(-aa, aa, edge));
	float welt = front * (1.0 - smoothstep(0.002, 0.003 + aa, abs(edge)));
	welt *= 1.0 - smoothstep(0.003, 0.013, aa);
	float fiber = texture(grain, (panel.xy + vec2(panel.z * 0.45, 0.0)) * vec2(2.0, 4.0)).r - 0.79;
	vec3 vinyl = mix(side, insert, center) * (1.0 + 0.48 * fiber);
	ALBEDO = mix(vinyl, piping, welt);
	ROUGHNESS = 0.55 + 0.17 * center - 0.24 * fiber - 0.09 * welt;
}
