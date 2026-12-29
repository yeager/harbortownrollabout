shader_type spatial;

uniform vec4 gelcoat : source_color;
uniform vec3 half_size;
uniform float relief_height = 0.00058;
varying vec3 deck_position;
varying float top_face;

void vertex() {
	deck_position = VERTEX;
	top_face = NORMAL.y;
}

void fragment() {
	vec2 deck = deck_position.xz;
	vec2 grid = vec2(deck.x + deck.y, deck.x - deck.y) * 55.0;
	vec2 cell = abs(fract(grid) - 0.5);
	float ridge = max(cell.x, cell.y);
	float footprint = max(fwidth(grid.x), fwidth(grid.y));
	float antialias = max(footprint * 0.5, 0.025);
	float pattern = 1.0 - smoothstep(0.30 - antialias, 0.30 + antialias, ridge);
	float detail = smoothstep(0.73, 0.98, top_face) * (1.0 - smoothstep(0.25, 0.64, footprint));
	// Inset the grip panel from the moulded edges on both the lid and deck.
	float border = half_size.y > 0.05 ? 0.070 : 0.016;
	vec2 q = abs(deck) - half_size.xz + border + 0.028;
	float inset = 0.028 - length(max(q, vec2(0.0))) - min(max(q.x, q.y), 0.0);
	float aa = max(fwidth(inset), 0.0005);
	float top = smoothstep(half_size.y - 0.004, half_size.y, deck_position.y);
	float rim = top * smoothstep(-aa, aa, inset);
	float field = smoothstep(0.007 - aa, 0.007 + aa, inset);
	detail *= rim * field;
	pattern *= detail;
	// Shallow molded diamonds with softened edges, evaluated in the deck's local coordinates.
	float height = relief_height * detail * (1.0 - smoothstep(0.07, 0.31, ridge));
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 across = cross(dy, NORMAL);
	vec3 along = cross(NORMAL, dx);
	float area = dot(dx, across);
	vec3 slope = dFdx(height) * across + dFdy(height) * along;
	NORMAL = normalize(NORMAL - sign(area) * slope / max(abs(area), 0.0000001));
	vec3 pad = mix(vec3(0.026, 0.045, 0.056), vec3(0.23, 0.29, 0.32), field);
	ALBEDO = mix(gelcoat.rgb, pad, rim) * mix(1.0, 0.81, pattern);
	ROUGHNESS = mix(0.53 + 0.19 * rim, 0.89, pattern);
}
