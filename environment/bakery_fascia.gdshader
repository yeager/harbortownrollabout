shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform vec3 enamel : source_color = vec3(.035, .235, .196);
uniform vec3 gilt : source_color = vec3(.98, .77, .39);
varying vec3 board;

void vertex() {
	board = VERTEX;
}

void fragment() {
	// Inset the gilding on the face of the 6.4 m board, clear of the bevel.
	vec2 inset = vec2(3.2, .30) - abs(board.xy);
	float edge = min(inset.x, inset.y);
	float width = max(fwidth(edge), .001);
	float trim = clamp((.014 - abs(edge - .041)) / width + .5, 0.0, 1.0);
	trim *= step(.18, board.z);
	ALBEDO = mix(enamel, gilt, trim);
	METALLIC = .55 * trim;
	ROUGHNESS = .47 - .17 * trim;
	EMISSION = ALBEDO * (.11 + night * .39);
}
