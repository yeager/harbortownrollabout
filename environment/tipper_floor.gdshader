shader_type spatial;

uniform sampler2D steel_grain : repeat_enable, filter_linear_mipmap;
varying vec3 floor_position;

void vertex() {
	floor_position = VERTEX;
}

void fragment() {
	// Aggregate slides lengthwise. Leave a darker strip along each sidewall.
	vec2 surface_uv = floor_position.xz;
	float grain = texture(steel_grain, surface_uv * vec2(3.8, .38)).r;
	float spread = texture(steel_grain, surface_uv * vec2(.63, .19) + vec2(.27)).r;
	float edge = 1.0 - smoothstep(.65, 1.10, abs(surface_uv.x));
	float track = surface_uv.x * 23.0;
	float variation = fract(sin(floor(track) * 127.1) * 43758.5453);
	float distance_to_scratch = abs(fract(track) - mix(.23, .77, variation));
	float scratch = 1.0 - smoothstep(.035, .035 + fwidth(track), distance_to_scratch);
	scratch *= smoothstep(.18, .80, variation) * smoothstep(.27, .73, spread);
	float abrasion = edge * clamp(.50 * smoothstep(.24, .69, grain) + scratch, 0.0, 1.0);
	ALBEDO = mix(vec3(.092, .106, .111), vec3(.32, .33, .328), abrasion);
	ROUGHNESS = mix(.77, .39, abrasion);
	METALLIC = mix(.37, .82, abrasion);
}
