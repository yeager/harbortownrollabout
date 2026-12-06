shader_type spatial;

varying vec3 fitting_position;
varying vec3 fitting_normal;

vec2 cell_jitter(vec2 cell) {
	return fract(sin(vec2(dot(cell, vec2(127.1, 311.7)),
		dot(cell, vec2(269.5, 183.3)))) * 43758.5453);
}

void vertex() {
	fitting_position = VERTEX;
	fitting_normal = NORMAL;
}

void fragment() {
	vec3 axis = abs(normalize(fitting_normal));
	vec2 point = fitting_position.xz;
	if (axis.y < max(axis.x, axis.z)) {
		point = axis.x > axis.z ? fitting_position.zy : fitting_position.xy;
	}
	point *= 285.0;
	vec2 cell = floor(point);
	vec2 uv = fract(point);
	float nearest = 10.0;
	float second = 10.0;
	float tint = 0.5;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 neighbor = vec2(float(x), float(y));
			vec2 random = cell_jitter(cell + neighbor);
			vec2 offset = neighbor + 0.12 + random * 0.76 - uv;
			float distance_squared = dot(offset, offset);
			if (distance_squared < nearest) {
				second = nearest;
				nearest = distance_squared;
				tint = random.x;
			} else {
				second = min(second, distance_squared);
			}
		}
	}
	float pixel = max(length(dFdx(fitting_position)), length(dFdy(fitting_position))) * 285.0;
	float close = 1.0 - smoothstep(0.23, 0.80, pixel);
	float grain = smoothstep(0.0, 0.13, second - nearest);
	float shade = 0.48 + close * (0.17 * (tint - 0.5) - 0.035 * (1.0 - grain));
	ALBEDO = vec3(shade * 0.93, shade * 0.97, shade);
	METALLIC = 0.67;
	ROUGHNESS = 0.43 + close * (0.09 * tint + 0.04 * (1.0 - grain));
}
