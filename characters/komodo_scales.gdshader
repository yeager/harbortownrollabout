shader_type spatial;
uniform bool tail_sway = false;
uniform float turn_bend = 0.;
uniform float phase = 0.;
varying float facing_up;
void vertex() {
	if (tail_sway) {
		// The end caps occupy the first 1% and last 3% of the UV strip.
		float t = clamp((UV.y - .01) / .96, 0., 1.);
		float wave = phase - 2.8*t;
		// The relaxed tip curls back behind the handler. Leave room for
		// the walking wave on the outside of a turn.
		float relaxed = 1.0 - abs(turn_bend);
		float sway = .55 * turn_bend + .10 * sin(wave) + relaxed * (.38 - .64*t);
		VERTEX.x += t*t*sway;
		float slope = (2.*t*sway - t*t*(.64*relaxed + .28*cos(wave))) / 1.23;
		NORMAL = normalize(vec3(NORMAL.xy, NORMAL.z - slope*NORMAL.x));
	}
	facing_up = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
}
void fragment() {
	vec2 p = UV * vec2(72.0, 38.0);
	// Derivatives must be taken before the discontinuous row stagger.
	float detail = 1.0-smoothstep(0.22,0.65,length(fwidth(p)));
	p.x += mod(floor(p.y), 2.0) * 0.5;
	float grain = fract(sin(dot(floor(p), vec2(17.23, 64.51))) * 4375.83);
	float radius = length(fract(p) - vec2(.45 + .1*grain, .54 - .08*grain));
	float scale = 1.0 - smoothstep(.22 + .1*grain, .49, radius);
	vec3 colour = mix(vec3(.18,.15,.09), vec3(.134,.119,.087), smoothstep(-.85,.15,facing_up));
	ALBEDO = colour * mix(1.0,.65+scale*(.42+grain*.36),detail);
	ROUGHNESS = .9 - detail * scale * (.08 + .16*grain);
}
