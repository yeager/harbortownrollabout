shader_type spatial;

uniform vec4 plate_color : source_color;
varying vec3 plate_position;
varying float top_face;

void vertex() {
	plate_position = VERTEX;
	top_face = NORMAL.y;
}

void fragment() {
	vec2 deck = plate_position.xz;
	vec2 grid = vec2(deck.x + deck.y, deck.y - deck.x) * 13.6;
	vec2 cell = floor(grid);
	vec2 local = abs(fract(grid) - .5);
	vec2 tread = mod(cell.x + cell.y, 2.0) < .5 ? local : local.yx;
	float distance_to_center = tread.x + tread.y * 3.3;
	float footprint = max(fwidth(grid.x), fwidth(grid.y));
	float antialias = max(footprint * .55, .012);
	float ridge = (1.0 - smoothstep(.33 - antialias, .33 + antialias, distance_to_center))
		* smoothstep(.73, .98, top_face) * (1.0 - smoothstep(.24, .65, footprint));
	float height = .00135 * ridge;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 tangent_x = cross(dy, NORMAL);
	vec3 tangent_y = cross(NORMAL, dx);
	float area = dot(dx, tangent_x);
	vec3 slope = dFdx(height) * tangent_x + dFdy(height) * tangent_y;
	NORMAL = normalize(NORMAL - sign(area) * slope / max(abs(area), .0000001));
	ALBEDO = plate_color.rgb * mix(.91, 1.17, ridge);
	METALLIC = mix(.36, .51, ridge);
	ROUGHNESS = mix(.60, .46, ridge);
}
