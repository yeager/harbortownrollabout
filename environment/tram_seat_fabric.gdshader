shader_type spatial;

varying vec3 fabric_position;
varying vec3 fabric_normal;
uniform float bounced_light = .07;
instance uniform float pattern_offset = 0.0;

void vertex() {
	fabric_position = VERTEX;
	fabric_normal = NORMAL;
}

float segment_distance(vec2 point, vec2 start, vec2 end) {
	vec2 edge = end - start;
	return length(point - start - edge * clamp(dot(point - start, edge) / dot(edge, edge), 0.0, 1.0));
}

void fragment() {
	vec2 cloth = vec2(fabric_position.x,
		abs(fabric_normal.z) > abs(fabric_normal.y) ? fabric_position.y : fabric_position.z);
	vec2 repeat_uv = cloth / .066 + vec2(pattern_offset, 0.0);
	repeat_uv.x += .5 * mod(floor(repeat_uv.y), 2.0);
	vec2 cell = floor(repeat_uv);
	float variation = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	vec2 point = fract(repeat_uv) - .5;
	float angle = (variation - .5) * 2.0;
	point = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * point;
	float distance_to_stitch;
	if (variation < .34) {
		distance_to_stitch = abs(abs(point.x) + abs(point.y) - .20);
	} else if (variation < .68) {
		distance_to_stitch = min(segment_distance(point, vec2(-.18, -.12), vec2(.01, .14)),
			segment_distance(point, vec2(.01, .14), vec2(.19, -.04)));
	} else {
		distance_to_stitch = abs(length(point * vec2(.85, 1.12)) - .15);
	}
	float antialias = max(fwidth(distance_to_stitch), .006);
	float stitch = (1.0 - smoothstep(.015, .015 + antialias, distance_to_stitch)) * (1.0 - smoothstep(.06, .23, antialias));
	vec3 thread = mix(vec3(.20, .37, .66), vec3(.37, .32, .54), step(.72, variation));
	ALBEDO = mix(vec3(.055, .14, .36), thread, stitch);
	EMISSION = ALBEDO * vec3(1.0, .94, .84) * bounced_light;
	ROUGHNESS = .91;
	SPECULAR = .23;
}
