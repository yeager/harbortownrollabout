shader_type spatial;
render_mode cull_back;

uniform sampler2D weave : filter_linear_mipmap, repeat_enable;
varying flat float shaft;

void vertex() {
	// Only the steel spindle uses the mid-grey vertex paint.
	shaft = 1.0 - step(0.06, abs(COLOR.r - 0.247));
	UV *= vec2(3.0, 6.0);
}

void fragment() {
	float yarn = texture(weave, UV).r;
	ALBEDO = COLOR.rgb * mix(0.22 + 0.88 * yarn, 1.0, shaft);
	METALLIC = 0.68 * shaft;
	ROUGHNESS = mix(0.97 - 0.24 * yarn, 0.36, shaft);
}
