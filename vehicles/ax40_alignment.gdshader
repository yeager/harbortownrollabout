shader_type spatial;
render_mode unshaded, fog_disabled;

uniform float joint = 0.0;

float panel(vec2 p, vec2 half_size) {
	vec2 d = abs(p) - half_size;
	float edge = max(d.x, d.y);
	float aa = max(fwidth(edge), 0.001);
	return 1.0 - smoothstep(-aa, aa, edge);
}

void fragment() {
	// Screen coordinates in metres, positive Y toward the top of the panel.
	vec2 p = (UV - vec2(0.5, 0.43)) * vec2(0.28, -0.5);
	vec3 color = vec3(0.006, 0.024, 0.034);
	vec3 accent = abs(joint) < 0.01745 ? vec3(0.13, 0.97, 0.57) : vec3(1.0, 0.56, 0.07);
	float axis = panel(p, vec2(0.002, 0.154));
	color = mix(color, vec3(0.4, 0.72, 0.8), axis);
	// Rear tandem remains fixed. Rotate the cab about the actual joint.
	float c = cos(joint);
	float s = sin(joint);
	vec2 q = vec2(c*p.x + s*p.y, -s*p.x + c*p.y);
	vec2 tire = vec2(0.008, 0.019);
	float wheels = panel(vec2(abs(q.x)-0.045, q.y-0.058), tire);
	wheels += panel(vec2(abs(p.x)-0.045, abs(p.y+0.086)-0.026), tire);
	color = mix(color, vec3(0.58, 0.72, 0.77), min(wheels, 1.0));
	color = mix(color, vec3(0.12, 0.59, 0.74), panel(p+vec2(0,0.083), vec2(0.035,0.066)));
	color = mix(color, vec3(0.025,0.12,0.16), panel(p+vec2(0,0.083), vec2(0.029,0.059)));
	color = mix(color, accent, panel(q-vec2(0,0.066), vec2(0.035,0.049)));
	color = mix(color, vec3(0.015,0.067,0.089), panel(q-vec2(0,0.081), vec2(0.029,0.012)));
	color = mix(color, accent, 1.0-smoothstep(0.009,0.012,length(p)));
	ALBEDO = color;
}
