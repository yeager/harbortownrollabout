shader_type spatial;

uniform vec4 deck_color : source_color;
uniform vec4 edge_paint : source_color = vec4(.73, .59, .25, 1.0);
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 deck_position;
varying float top_face;

void vertex() {
	deck_position = VERTEX;
	top_face = NORMAL.y;
}

void fragment() {
	vec2 deck = deck_position.xz;
	float grain = texture(grain_map, deck * 6.2).r;
	float patches = texture(grain_map, vec2(deck.x * .58, deck.y * .32)).r;
	float traffic = 1.0 - smoothstep(.13, .80, abs(deck.x - .10));
	float wear = traffic * smoothstep(.25, .75, patches) * smoothstep(.80, .99, top_face);
	ALBEDO = deck_color.rgb * mix(.76, 1.23, grain);
	ALBEDO = mix(ALBEDO, deck_color.rgb * 1.38, wear * .60);
	// Painted edge lines separate the working surface from the perimeter walkway.
	float edge_distance = abs(abs(deck.x) - 1.06);
	float edge_width = max(fwidth(edge_distance), .002);
	float stripe = (1.0 - smoothstep(.024 - edge_width, .024 + edge_width, edge_distance))
		* smoothstep(.80, .99, top_face);
	ALBEDO = mix(ALBEDO, edge_paint.rgb * mix(.65, 1.0, grain), stripe * mix(.64, .90, patches));
	ROUGHNESS = mix(.94, .72, wear);
}
