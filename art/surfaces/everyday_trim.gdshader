shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// The everyday models use a shared vertex palette. Keep the plate, lenses
// and contrasting roof at their original finish.
varying vec2 finish;

void vertex() {
	finish = vec2(0.11, 0.46);
	ivec3 code = ivec3(round(COLOR.rgb * 255.0));
	if (code == ivec3(57, 73, 83)) {
		finish = vec2(0.68, 0.32);
	} else if (code == ivec3(150, 173, 188)) {
		finish = vec2(0.55, 0.26);
	} else if (code == ivec3(3, 5, 7)) {
		finish = vec2(0.0, 0.79);
	} else if (code == ivec3(2, 4, 7) || code == ivec3(9, 14, 22)) {
		finish = vec2(0.0, 0.62);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	METALLIC = finish.x;
	ROUGHNESS = finish.y;
}
