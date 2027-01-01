shader_type spatial;

varying vec2 panel;
varying vec3 across;
varying vec3 up;

void vertex() {
	panel = VERTEX.xy;
	across = normalize(MODELVIEW_MATRIX[0].xyz);
	up = normalize(MODELVIEW_MATRIX[1].xyz);
}

void fragment() {
	// At 0.8 site scale the 20 by 3 cassettes have 24 mm reveal widths.
	vec2 pitch = vec2(2.15, 3.6 / 3.0);
	vec2 offset = (fract(panel / pitch + vec2(0.5, 0.0)) - 0.5) * pitch;
	vec2 aa = max(fwidth(panel), vec2(0.001));
	vec2 reveal = clamp((0.015 - offset) / aa + 0.5, 0.0, 1.0)
		- clamp((-0.015 - offset) / aa + 0.5, 0.0, 1.0);
	float joint = max(reveal.x, reveal.y);
	float trim = smoothstep(1.795 - aa.y, 1.795 + aa.y, abs(panel.y));
	float line = 1.0 - smoothstep(0.025, 0.055 + aa.y, abs(panel.y + 1.57));
	vec3 coating = mix(vec3(0.085, 0.23, 0.35), vec3(0.23, 0.58, 0.68), line);
	ALBEDO = mix(coating * (1.0 - 0.72 * joint), vec3(0.38, 0.48, 0.53), trim);
	METALLIC = 0.08 + 0.50 * trim;
	ROUGHNESS = 0.42 + 0.24 * joint * (1.0 - trim);
	// Round the lip on either side of a joint and fade it below pixel scale.
	vec2 lip = sign(offset) * (1.0 - smoothstep(vec2(0.0), vec2(0.018), abs(abs(offset) - 0.022)));
	lip *= 1.0 - smoothstep(vec2(0.008), vec2(0.045), aa);
	NORMAL = normalize(NORMAL - (across * lip.x + up * lip.y) * 0.48 * (1.0 - trim));
}
