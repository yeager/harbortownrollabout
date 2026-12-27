shader_type spatial;
render_mode unshaded;

uniform float night : hint_range(0.0, 1.0) = 0.0;
uniform vec3 walnut : source_color = vec3(.24, .18, .145);
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// The shelf and transom shade the backing below three pools of light.
	float edge = 1.0 - smoothstep(1.05, 1.46, abs(local.x));
	float lower = smoothstep(-.66, -.15, local.y) * (1.0 - smoothstep(-.15, -.12, local.y));
	float upper = smoothstep(-.10, .45, local.y) * (1.0 - smoothstep(.46, .52, local.y));
	float spacing = abs(fract(local.x / .88 + .5) - .5);
	float pools = 1.0 - smoothstep(.03, .52, spacing);
	float light = (.15 + (lower + upper) * (.66 + .34 * pools)) * (.23 + .77 * edge);
	ALBEDO = walnut * (.67 + .33 * light) * (1.0 - .78 * night)
		+ vec3(.40, .235, .108) * night * light;
}
