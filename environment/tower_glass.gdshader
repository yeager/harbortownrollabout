shader_type spatial;

uniform vec3 upper : source_color = vec3(.38, .52, .58);
uniform vec3 lower : source_color = vec3(.27, .39, .44);
uniform vec3 blind : source_color = vec3(.59, .61, .58);
varying vec2 pane;
varying flat float drop;

void vertex() {
	pane = vec2(VERTEX.x, -VERTEX.y) + 0.5;
	// Keep adjacent blinds independent of the camera and time of day.
	float room = fract(float(INSTANCE_ID) * 0.618034);
	drop = room < .20 ? .68 : (room < .36 ? .34 : -.1);
}

void fragment() {
	vec2 edge = min(pane, 1.0 - pane);
	float gasket = smoothstep(.008, .041, min(edge.x, edge.y * 1.74));
	float width = max(fwidth(pane.y), .001);
	float shade = 1.0 - smoothstep(drop - width, drop + width, pane.y);
	float hem = clamp((.006 - abs(pane.y - drop)) / width + .5, 0.0, 1.0);
	vec3 sky = mix(upper, lower, pane.y);
	vec3 fabric = blind * (.8 + .2 * pane.y);
	ALBEDO = mix(sky, fabric, .72 * shade) * (.42 + .58 * gasket) * (1.0 - .58 * hem);
	ROUGHNESS = .19 + .038 * shade;
	METALLIC = .32;
}
