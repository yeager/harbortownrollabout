shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

varying vec2 face;

void vertex() {
	face = VERTEX.yz;
	// Wheel vertex colours store four distinct finishes in one surface.
	float alloy = step(0.18, COLOR.r);
	// Godot packs barrel red to 2/255 and rubber to 3/255.
	float barrel = 1.0 - step(0.011, COLOR.r);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.17, 0.18, 0.19), barrel);
	COLOR.a = alloy + 0.68 * barrel;
}

void fragment() {
	vec3 base = COLOR.rgb;
	float pixel = max(length(fwidth(face)), 0.0001);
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
	ROUGHNESS = mix(0.74, 0.34, COLOR.a);
}
