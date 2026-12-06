shader_type spatial;

uniform vec4 gelcoat : source_color;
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
	ALBEDO = gelcoat.rgb * mix(1.0, 0.81, pattern);
	ROUGHNESS = mix(0.53, 0.89, pattern);
}
