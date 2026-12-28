shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

varying vec3 wheel_position;
varying flat vec3 axle_dir;

void vertex() {
	wheel_position = VERTEX;
	axle_dir = normalize(MODELVIEW_MATRIX[0].xyz);
	// Wheel vertex colours store four distinct finishes in one surface.
	float alloy = step(0.18, COLOR.r);
	// Godot packs barrel red to 2/255 and rubber to 3/255.
	float barrel = 1.0 - step(0.011, COLOR.r);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.17, 0.18, 0.19), barrel);
	COLOR.a = alloy + 0.68 * barrel;
}

void fragment() {
	vec3 base = COLOR.rgb;
	vec2 face = wheel_position.yz;
	float pixel = max(length(fwidth(face)), 0.0001);
	float width = max(pixel, fwidth(wheel_position.x));
	float relief = 0.0;
	// Three continuous channels and staggered shoulder cuts in wheel space.
	if (COLOR.a < 0.1 && width < 0.012 && abs(wheel_position.x) < 0.095) {
		float x = abs(wheel_position.x);
		float channel = min(x, abs(x - 0.044));
		float groove = 1.0 - smoothstep(0.0038 - width, 0.0038 + width, channel);
		float phase = atan(face.y, face.x) * (44.0 / TAU);
		float offset = phase + 12.0 * x + step(0.0, wheel_position.x) * 0.5;
		float slot = fract(offset) - 0.5;
		float cut = 1.0 - smoothstep(0.065 - width * 19.0, 0.065 + width * 19.0, abs(slot));
		float shoulder = smoothstep(0.040, 0.045, x) * (1.0 - smoothstep(0.073, 0.09, x));
		float edge = sign(wheel_position.x) * (x < 0.022 ? x : x - 0.044);
		float slope = clamp(edge / 0.004, -1.0, 1.0);
		float fade = 1.0 - smoothstep(0.003, 0.012, width);
		float detail = max(groove, cut * shoulder) * fade;
		vec3 around = cross(axle_dir, NORMAL);
		NORMAL = normalize(NORMAL - axle_dir * slope * groove * fade * 0.65
				- around * slot * 9.0 * cut * shoulder * fade);
		base = mix(base, vec3(0.055, 0.060, 0.066), fade * (1.0 - smoothstep(0.072, 0.095, x)));
		base *= 1.0 - 0.85 * detail;
		relief = detail;
	}
	if (COLOR.a > 0.99 && dot(face, face) < 0.004624) {
		// Five recessed bolt heads on a 94 mm pitch circle.
		vec2 p = vec2(abs(face.x), face.y);
		float axis = max(p.y, max(dot(p, vec2(0.951057, 0.309017)), dot(p, vec2(0.587785, -0.809017))));
		float d = dot(p,p) + 0.002209 - 0.094 * axis;
		float aa = pixel * 0.016;
		float recess = 1.0 - smoothstep(0.000144 - aa, 0.000144 + aa, d);
		float bolt = 1.0 - smoothstep(0.00005 - aa, 0.00005 + aa, d);
		base = mix(base, vec3(0.025), recess);
		base = mix(base, vec3(0.58), bolt);
		base = mix(base, COLOR.rgb, smoothstep(0.006, 0.018, pixel));
	}
	ALBEDO = base;
	METALLIC = COLOR.a * 0.48;
	ROUGHNESS = mix(0.74, 0.34, COLOR.a) + relief * 0.23;
	SPECULAR = 0.5 - relief * 0.43;
}
