shader_type spatial;

uniform float wet = 0.0;
uniform float snow_cover = 0.0;
varying vec3 stone;
varying float top;

void vertex() {
	// Fit whole blocks to each span, including the short junction returns.
	bool along_x = length(MODEL_MATRIX[0].xyz) > length(MODEL_MATRIX[2].xyz);
	float span = along_x ? length(MODEL_MATRIX[0].xyz) : length(MODEL_MATRIX[2].xyz);
	float axis = along_x ? VERTEX.x : VERTEX.z;
	float across = along_x ? VERTEX.z : VERTEX.x;
	stone = vec3((axis + 0.5) * round(span / 1.1), across * 0.22, VERTEX.y * 0.18);
	top = max(NORMAL.y, 0.0);
}

void fragment() {
	float footprint = max(length(fwidth(stone)), 0.0001);
	float seam = abs(fract(stone.x + 0.5) - 0.5);
	float joint = (1.0 - smoothstep(0.001, 0.005 + footprint, seam)) * (0.005 / (0.005 + footprint));
	float shade = fract(floor(stone.x) * 0.618 + 0.23);
	vec3 chip = fract(floor(stone * 190.0) * vec3(0.1031, 0.1030, 0.0973));
	chip += dot(chip, chip.yzx + 33.33);
	float fleck = fract((chip.x + chip.y) * chip.z) - 0.5;
	float grain = fleck * (1.0 - smoothstep(0.002, 0.011, footprint));
	float tone = 0.92 + 0.16 * shade + 0.65 * grain - 0.56 * joint;
	float snow = snow_cover * top;
	ALBEDO = mix(vec3(0.49, 0.47, 0.43) * tone * (1.0 - wet * 0.35), vec3(0.73, 0.81, 0.85), snow);
	ROUGHNESS = mix(mix(0.83 + grain * 0.16, 0.44, wet), 0.88, snow);
}
