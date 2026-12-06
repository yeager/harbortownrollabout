shader_type spatial;

uniform vec4 iron_color : source_color = vec4(0.24, 0.26, 0.27, 1.0);
uniform float rope_contact_height = 0.0;
uniform vec2 rope_pull = vec2(0.0);
uniform float wet : hint_range(0.0, 1.0) = 0.0;
varying vec3 casting_position;
varying vec3 local_position;

void vertex() {
	casting_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	local_position = VERTEX;
}

float hash_cell(vec3 cell) {
	return fract(sin(dot(cell, vec3(17.23, 49.35, 83.17))) * 4375.1);
}

float grain(vec3 p) {
	vec3 cell = floor(p);
	vec3 fraction = smoothstep(vec3(0.0), vec3(1.0), fract(p));
	vec2 near_rows = vec2(
		mix(hash_cell(cell), hash_cell(cell + vec3(1, 0, 0)), fraction.x),
		mix(hash_cell(cell + vec3(0, 1, 0)), hash_cell(cell + vec3(1, 1, 0)), fraction.x));
	vec2 far_rows = vec2(
		mix(hash_cell(cell + vec3(0, 0, 1)), hash_cell(cell + vec3(1, 0, 1)), fraction.x),
		mix(hash_cell(cell + vec3(0, 1, 1)), hash_cell(cell + vec3(1, 1, 1)), fraction.x));
	return mix(mix(near_rows.x, near_rows.y, fraction.y),
		mix(far_rows.x, far_rows.y, fraction.y), fraction.z);
}

void fragment() {
	float grain_detail = grain(casting_position * 560.0);
	float patina = grain(casting_position * 56.0);
	vec3 world_normal = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float facing_up = smoothstep(0.55, 0.96, world_normal.y);
	float scuff = grain(casting_position * vec3(85.0, 130.0, 14.0));
	float wear = facing_up * smoothstep(0.32, 0.77, scuff);
	if (rope_contact_height > 0.0) {
		float contact = abs(local_position.y - rope_contact_height) + (patina - 0.5) * 0.017;
		wear = (1.0 - smoothstep(0.034, 0.065, contact)) * mix(0.44, 1.0, scuff);
		if (dot(rope_pull, rope_pull) > 0.5) {
			// A tensioned eye bears against the back of the neck.
			vec2 radial = local_position.xz / max(length(local_position.xz), 0.001);
			float load = smoothstep(-0.25, 0.86, -dot(radial, rope_pull));
			float seat = 1.0 - smoothstep(0.023, 0.047, contact);
			float striation = grain(vec3(local_position.xz * 34.0, local_position.y * 620.0));
			wear = seat * mix(0.15, 0.97, load) * mix(0.75, 1.0, striation);
		}
	}
	float oxidation = (1.0 - wear) * smoothstep(0.54, 0.83, patina);
	vec3 cast_finish = iron_color.rgb * (0.72 + 0.34 * grain_detail + 0.18 * patina);
	vec3 tarnish = cast_finish * vec3(1.11, 0.81, 0.62);
	vec3 burnished = cast_finish * (1.22 + 0.29 * grain_detail);
	// A thin film stays longer in the casting texture and on upward faces.
	float film = wet * mix(0.30, 0.91, facing_up) * mix(0.72, 1.0, patina);
	vec3 dry_finish = mix(mix(cast_finish, tarnish, oxidation), burnished, wear);
	ALBEDO = dry_finish * (1.0 - film * 0.29);
	float dry_roughness = mix(mix(0.57, 0.86, grain_detail), 0.40, wear);
	ROUGHNESS = mix(dry_roughness, mix(0.30, 0.18, facing_up), film);
	METALLIC = mix(0.31, 0.60, wear);
}
