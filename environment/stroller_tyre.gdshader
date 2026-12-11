shader_type spatial;

varying vec3 tyre_position;
varying float sidewall;
uniform bool solid_wheel = false;

void vertex() {
	// The imported tyre mesh has its axle along local Y.
	tyre_position = VERTEX;
	sidewall = abs(NORMAL.y);
}

void fragment() {
	float around = atan(tyre_position.z, tyre_position.x) / TAU;
	float across = tyre_position.y / 0.0247;
	float chevron = around * 40.0 - abs(across) * 0.70;
	float distance_to_groove = abs(fract(chevron) - 0.5);
	float footprint = fwidth(chevron);
	float groove = (1.0 - smoothstep(0.055, 0.10 + footprint, distance_to_groove));
	groove *= (1.0 - smoothstep(0.35, 0.78, sidewall));
	groove *= (1.0 - smoothstep(0.22, 0.52, footprint));
	groove *= solid_wheel ? 0.0 : 1.0;
	float height = -0.00055 * groove;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 tangent_x = cross(dy, NORMAL);
	vec3 tangent_y = cross(NORMAL, dx);
	float area = dot(dx, tangent_x);
	vec3 slope = dFdx(height) * tangent_x + dFdy(height) * tangent_y;
	NORMAL = normalize(NORMAL - sign(area) * slope / max(abs(area), 0.0000001));
	ALBEDO = vec3(0.047, 0.052, 0.055) * (1.0 - 0.45 * groove);
	ROUGHNESS = mix(0.81, 0.97, groove);
	if (solid_wheel) {
		float contact_band = 1.0 - smoothstep(.20, .58, sidewall);
		ALBEDO = mix(vec3(.073, .082, .086), vec3(.130, .141, .146), contact_band);
		ROUGHNESS = mix(.70, .91, contact_band);
	}
}
