shader_type spatial;

uniform vec3 render_tint = vec3(0.77,0.708,0.59);
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
}

void fragment() {
	vec2 wall = vec2(abs(face.x) > 0.5 ? local.z : local.x, local.y);
	float footprint = max(fwidth(wall.y), 0.001);
	// Narrow recessed bands between the upper rows of windows.
	float gap = min(abs(wall.y + 0.035), abs(wall.y - 1.935));
	float joint = 1.0 - smoothstep(0.012, 0.018 + footprint, gap);
	joint *= 1.0 - smoothstep(0.04, 0.145, footprint);
	float base = 1.0 - smoothstep(-4.15, -4.13 + footprint, wall.y);
	vec2 pixel = floor(wall * 72.0);
	float grain = fract(52.982 * fract(dot(pixel, vec2(0.06711,0.00584)))) - 0.5;
	grain *= 1.0 - smoothstep(0.005, 0.023, length(fwidth(wall)));
	vec3 plaster = render_tint * (1.0 + grain * 0.135);
	ALBEDO = mix(plaster, vec3(0.30,0.305,0.285), base) * (1.0 - joint*0.52);
	ROUGHNESS = 0.82 + 0.14*grain + 0.09*joint;
}
