uniform vec4 roof_color : source_color;
uniform float snow_cover : hint_range(0.0, 1.0) = 0.0;
uniform bool coated_steel = false;
uniform bool tiled = false;
varying vec2 tile_position;
varying vec3 world_position;
varying vec3 roll_axis;
varying float upward;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	upward = max(0.0, n.y);
	vec3 across = vec3(-n.z, 0.0, n.x) / max(length(n.xz), .001);
	roll_axis = mat3(VIEW_MATRIX) * across;
	vec3 downhill = cross(n, across);
	tile_position = vec2(dot(world_position, across), dot(world_position, downhill)) / vec2(.30, .34);
}

void fragment() {
	float snow = 0.0;
	if (snow_cover > 0.0) {
		vec2 at = world_position.xz;
		float drifts = .49 + .23 * sin(at.x * 1.6 + sin(at.y * 1.9))
			+ .14 * sin(at.x * 4.8 - at.y * 3.2);
		float cover = snow_cover * (0.68 + 0.32 * upward);
		snow = smoothstep(drifts - .10, drifts + .10, cover) * smoothstep(.36, .68, upward) * float(FRONT_FACING);
	}

	vec3 paint = roof_color.rgb;
	float rough = .78;
	if (tiled && upward > .36 && upward < .999 && FRONT_FACING) {
		// Filter the two rolls independently from the wider overlapping courses.
		vec2 footprint = fwidth(tile_position);
		float rolls = 1.0 - smoothstep(.10, .26, footprint.x);
		float rows = 1.0 - smoothstep(.14, .50, footprint.y);
		float lip = 1.0 - smoothstep(.02, .14 + footprint.y, fract(tile_position.y));
		// The paint follows the concrete. Rotate the normal across each
		// 150 mm roll and leave settled snow on the original slope.
		float phase = tile_position.x * (2.0 * TAU);
		float wave = cos(phase);
		float slope = 0.53 * rolls * (1.0 - snow) * sin(phase);
		NORMAL = normalize(NORMAL + roll_axis * slope);
		float tint = fract(dot(floor(tile_position), vec2(.38197, .713))) - .5;
		paint *= 1.0 + rolls * (.045 * wave + .09 * tint) - .32 * rows * lip;
		rough += rolls * (.05 * wave + .08 * tint);
	}
	if (coated_steel) {
		rough = .44;
		paint *= .96 + .08 * upward;
	}
	ALBEDO = mix(paint, vec3(.88, .93, .98), snow);
	ROUGHNESS = mix(rough, .95, snow);
}
