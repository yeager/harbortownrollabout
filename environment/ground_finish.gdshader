shader_type spatial;
#include "res://environment/road_grit.gdshaderinc"
uniform vec4 dark_color : source_color;
uniform vec4 light_color : source_color;
uniform float wet = 0.0;
uniform float snow_cover = 0.0;
uniform float snow_retention = 1.0;
#include "res://environment/ground_work.gdshaderinc"
uniform bool is_grass = false;
uniform bool road_paint = false;
uniform bool roof_surface = false;
uniform bool triplanar_grain = false;
uniform bool use_instance_tint = false;
uniform float frequency = 2.0;
uniform float strength = 0.1;
uniform vec2 paving_size = vec2(0.);
uniform float paving_stagger = 0.0;
varying vec3 world_position;
varying vec3 grain_position;
varying vec3 grain_normal;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (triplanar_grain) {
		vec3 dimensions = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		grain_position = VERTEX * dimensions;
		grain_normal = NORMAL / max(dimensions, vec3(0.0001));
	}
}
void fragment() {
	vec2 p = (triplanar_grain ? grain_position.xz : world_position.xz) * frequency;
	float footprint = length(fwidth(p));
	float broad = mix(noise(p), .5, smoothstep(.25, 1., footprint));
	float grain = mix(noise(p * 12.), .5, smoothstep(.25, 1., footprint * 12.));
	if (triplanar_grain) {
		vec3 weights = pow(abs(normalize(grain_normal)), vec3(4.0));
		weights /= max(dot(weights, vec3(1.0)), 0.0001);
		vec2 yz = grain_position.yz * frequency + vec2(19.0, 7.0);
		vec2 xy = grain_position.xy * frequency + vec2(11.0, 23.0);
		float yz_footprint = length(fwidth(yz));
		float xy_footprint = length(fwidth(xy));
		broad = dot(weights, vec3(
			mix(noise(yz), .5, smoothstep(.25, 1., yz_footprint)),
			broad,
			mix(noise(xy), .5, smoothstep(.25, 1., xy_footprint))));
		grain = dot(weights, vec3(
			mix(noise(yz * 12.), .5, smoothstep(.25, 1., yz_footprint * 12.)),
			grain,
			mix(noise(xy * 12.), .5, smoothstep(.25, 1., xy_footprint * 12.))));
	}
	ALBEDO = mix(dark_color.rgb, light_color.rgb, clamp(0.5 + (broad - 0.5) * strength * 3.0 + (grain - 0.5) * strength * 0.4, 0.0, 1.0));
	if (use_instance_tint) {
		ALBEDO *= COLOR.rgb;
	}
	if (paving_size.x > .0) {
		vec2 cell = world_position.xz / paving_size;
		cell.x += mod(floor(cell.y),2.) * paving_stagger;
		vec2 border = (.5 - abs(fract(cell)-.5))*paving_size;
		float joint_distance = min(border.x,border.y);
		float aa = clamp(length(fwidth(world_position.xz)),.001,.07);
		float mortar = 1.-smoothstep(.005,.005+aa,joint_distance);
		float variation = mix(.91,1.09,hash(floor(cell)));
		ALBEDO *= mix(variation,.61,mortar);
	}
	vec3 worked = vec3(0.0);
	if (work_map_active && !roof_surface && (is_grass || snow_cover > 0.0)) {
		worked = sample_ground_work(world_position.xz);
	}
	if (is_grass) {
		vec3 short_grass = light_color.rgb * vec3(1.06,1.15,.93) * (.96 + .08 * grain);
		ALBEDO = mix(ALBEDO, short_grass, worked.g);
	}
	ALBEDO *= 1.0 - wet*(road_paint ? .16 : .42);
	float coverage = smoothstep(.12, .92, snow_cover * snow_retention + (broad - .5) * .65);
	coverage *= (1.0-worked.r) * (1.0-.27*worked.b) * smoothstep(0., .22, snow_cover);
	if (roof_surface) {
		coverage *= smoothstep(.65, .95, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
	}
	ALBEDO = mix(ALBEDO,vec3(.73,.81,.85) * (.90 + .10 * grain),coverage);
	ALBEDO = road_grit_color(ALBEDO, world_position.xz, worked.b);
	ROUGHNESS = mix(mix(mix(.92,road_paint ? .48 : .23,wet),.94,coverage),.94,worked.b);
}
