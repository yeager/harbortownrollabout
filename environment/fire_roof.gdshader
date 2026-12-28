shader_type spatial;

uniform sampler2D mineral : filter_linear_mipmap, repeat_enable;
uniform float wet = 0.0;
uniform float snow_cover = 0.0;
varying vec2 sheet;
uniform sampler2D grain_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain_rm : filter_linear_mipmap, repeat_enable;
uniform vec3 graphite : source_color = vec3(.23, .26, .28);

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	sheet = world.xz / vec2(.90, 7.5);
	TANGENT = vec3(1., 0., 0.);
	BINORMAL = vec3(0., 0., -1.);
}

void fragment() {
	vec2 footprint = fwidth(sheet);
	vec2 roll = sheet;
	roll.y += .5 * mod(floor(roll.x), 2.);
	vec2 width = vec2(.018, .003);
	vec2 aa = max(footprint, vec2(.0001));
	vec2 joint = (1. - smoothstep(width, width + aa, fract(roll))) * width / (width + aa * .5);
	float lap = max(joint.x, joint.y);
	float grain = texture(mineral, sheet * vec2(.78, 6.5)).r;
	float tint = fract(dot(floor(roll), vec2(.618, .373))) - .5;
	float snow = smoothstep(.06, .94, snow_cover + (grain - .5) * .10);
	vec3 felt = graphite * (.75 + .25 * grain + .09 * tint - .40 * lap);
	vec2 uv = sheet * vec2(.78, -6.5);
	ALBEDO = mix(felt * (1. - .32 * wet), vec3(.75, .81, .86), snow);
	ROUGHNESS = mix(.70 + texture(grain_rm, uv).g * .21 - wet * .36, .94, snow);
	NORMAL_MAP = texture(grain_normal, uv).rgb;
	NORMAL_MAP_DEPTH = .45 * (1. - snow);
}
