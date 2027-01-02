shader_type spatial;

uniform vec3 opal : source_color;
uniform vec3 glow : source_color;
varying vec2 page;

void vertex() {
	// Both faces share the same centre fold, 960 mm out from the wall.
	page = vec2(VERTEX.z - .96, VERTEX.y);
}

void fragment() {
	float span = abs(page.x);
	float crease = 1.0 - smoothstep(.024, .142, span);
	float curl = smoothstep(.33, .52, span);
	float crown = 1.0 - smoothstep(.0, .25, abs(span - .27));
	// Two warm leaf edges follow the lower contour of the raised opal.
	float height = page.y + .2 + .065 * crease + .036 * curl;
	float filter_width = max(fwidth(height), .001);
	vec2 distance_to_edge = abs(vec2(height) - vec2(.021, .04));
	vec2 edges = 1.0 - smoothstep(vec2(.002), vec2(.005 + filter_width), distance_to_edge);
	float edge = max(edges.x, edges.y) * (1.0 - smoothstep(.006, .026, filter_width));
	float transmission = .87 + .13 * crown - .34 * crease - .17 * curl - .17 * edge;
	// Four rounded strokes follow the page curve. The two nearest the
	// top stop before the physical ribbon on the wall-side leaf.
	float bow = span - .285;
	float row = (.19 - page.y - .70 * bow * bow) / .085;
	float line = clamp(floor(row + .5), 0.0, 3.0);
	float end = .44 - .10 * step(2.5, line) - .202 * step(page.x, 0.0) * step(line, 1.5);
	vec2 stroke = vec2(span - clamp(span, .105, end), (row - line) * .085);
	float aa = max(filter_width, fwidth(span));
	float ink = clamp(.5 + (.0095 - length(stroke)) / aa, 0.0, 1.0)
			* (1.0 - smoothstep(.010, .025, aa));
	ALBEDO = mix(opal * transmission, vec3(.023, .11, .16), ink);
	EMISSION = glow * transmission * (1.0 - .77 * ink);
	ROUGHNESS = .38 + .12 * crease + .22 * ink;
}
