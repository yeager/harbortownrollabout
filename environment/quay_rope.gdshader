shader_type spatial;

uniform vec4 rope_color : source_color;
uniform float eye_radius = 0.0;
uniform bool use_laid_out_braid = false;
// Local Y of the joint between two straight braid sections.
uniform float braid_origin = 0.0;
uniform float braid_contrast : hint_range(0.0, 1.0) = 1.0;
varying vec3 rope_position;
varying float axial_scale;

void vertex() {
	rope_position = VERTEX;
	axial_scale = length(MODEL_MATRIX[1].xyz);
}

void fragment() {
	float across = atan(rope_position.z, rope_position.x) * 6.0;
	float along = (rope_position.y - braid_origin) * axial_scale * TAU / 0.034;
	if (use_laid_out_braid) {
		across = UV.x * TAU * 6.0;
		along = UV.y * TAU;
	} else if (eye_radius > 0.0) {
		float radius = length(rope_position.xz);
		across = atan(rope_position.y, radius - eye_radius) * 5.0;
		along = atan(rope_position.z, rope_position.x) * round(TAU * eye_radius / 0.034);
	}

	// Opposed helices alternate which strand crosses on top.
	float left_strand = pow(0.5 + 0.5 * cos(across + along), 2.0);
	float right_strand = pow(0.5 + 0.5 * cos(across - along), 2.0);
	float crossover = smoothstep(-0.4, 0.4, sin(across));
	float braid = max(left_strand * mix(0.58, 1.0, crossover),
		right_strand * mix(1.0, 0.58, crossover));
	float pixel_span = max(length(dFdx(rope_position)), length(dFdy(rope_position)));
	float detail = 1.0 - smoothstep(0.0025, 0.010, pixel_span);
	ALBEDO = rope_color.rgb * mix(1.0, mix(0.62, 1.20, braid), detail * braid_contrast);
	ROUGHNESS = mix(0.93, mix(0.98, 0.81, braid), detail);
}
