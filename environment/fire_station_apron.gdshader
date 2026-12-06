shader_type spatial;

uniform vec4 concrete_color : source_color;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
uniform float wet = 0.0;
uniform float snow_cover = 0.0;
varying vec3 apron_position;
varying float top_face;

void vertex() {
	apron_position = VERTEX;
	top_face = NORMAL.y;
}

void fragment() {
	vec2 apron = apron_position.xz;
	float grain = texture(grain_map, apron * 3.2).r;
	float tone = texture(grain_map, apron * .22).r;
	float bay_x = apron.x + 7.3;
	float joint = abs(mod(bay_x + 2.52, 5.04) - 2.52);
	float fade = max(fwidth(joint), .005);
	float on_top = smoothstep(.7, .98, top_face);
	float seam = (1.0 - smoothstep(.006, .006 + fade, joint)) * on_top;
	float edge = abs(mod(bay_x, 5.04) - 2.52);
	float stripe = (1.0 - smoothstep(.037, .037 + fade, edge))
		* (1.0 - smoothstep(7.59, 7.66, abs(bay_x)))
		* (1.0 - smoothstep(1.38, 1.48, abs(apron.y + .10))) * on_top;
	vec3 concrete = concrete_color.rgb * (.78 + .22 * grain + .13 * tone);
	concrete *= 1.0 - .20 * seam;
	vec3 marking = vec3(.71, .53, .16) * mix(.67, 1.0, grain);
	ALBEDO = mix(concrete, marking, stripe * .82) * mix(1.0, .68, wet);
	ALBEDO = mix(ALBEDO, vec3(.79, .84, .89), smoothstep(.05, .96, snow_cover) * on_top);
	ROUGHNESS = mix(mix(.84, .42, wet), .94, snow_cover);
}
