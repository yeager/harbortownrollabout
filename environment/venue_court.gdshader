shader_type spatial;

#include "res://environment/road_grit.gdshaderinc"
#include "res://environment/ground_work.gdshaderinc"

uniform float wet = 0.0;
uniform float snow_cover = 0.0;
uniform float window_light = 0.0;
uniform vec2 window_center;
varying vec2 world;
varying vec2 course;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	// Sixteen wide flags across the forecourt, ten courses to the sidewalk.
	course = (VERTEX.xz + vec2(6.68, 3.35)) / vec2(0.835, 0.67);
}

void fragment() {
	vec2 pixel = max(fwidth(course), vec2(0.001));
	vec2 edge = 0.5 - abs(fract(course) - 0.5);
	vec2 joint = 1.0 - smoothstep(vec2(0.0), pixel + 0.009, edge);
	float fade = 1.0 - smoothstep(0.04, 0.17, max(pixel.x, pixel.y));
	float tone = fract(dot(floor(course), vec2(0.371, 0.563)));
	float shade = 1.0 + fade * (0.13 * (tone - 0.5) - 0.48 * max(joint.x, joint.y));
	vec3 work = vec3(0.0);
	if (work_map_active) {
		work = sample_ground_work(world);
	}
	float snow = snow_cover * (1.0 - work.r) * (1.0 - 0.27 * work.b);
	vec3 stone = vec3(0.39, 0.36, 0.32) * shade * (1.0 - 0.32 * wet);
	ALBEDO = road_grit_color(mix(stone, vec3(0.73, 0.81, 0.85), snow), world, work.b);
	ROUGHNESS = mix(mix(0.92, 0.32, wet), 0.94, max(snow, work.b));
	vec2 p = world - window_center;
	vec2 lobby = p + vec2(6.64, 0.0);
	p.x = max(abs(p.x) - 3.65, 0.0);
	EMISSION = ALBEDO * vec3(1.05, 0.78, 0.48) * window_light * (1.0 / (1.0 + dot(p, p)) + .82 / (1.0 + 2.2 * dot(lobby, lobby)));
}
