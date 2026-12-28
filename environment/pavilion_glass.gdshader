shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float night : hint_range(0.0, 1.0);
uniform vec4 tint : source_color = vec4(0.37, 0.60, 0.68, 1.0);
uniform vec4 frosting : source_color = vec4(0.87, 0.92, 0.90, 1.0);

void fragment() {
	float grazing = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	// Two dotted bands run across each 2.6 metre panel.
	vec2 cell = vec2((fract(UV.x * 13.0) - 0.5) * 0.20, abs(UV.y - 0.52) * 2.5 - 0.21);
	float radius = length(cell);
	float edge = max(fwidth(radius), 0.001);
	float mark = 1.0 - smoothstep(0.027 - edge, 0.027 + edge, radius);
	ALBEDO = mix(tint.rgb, frosting.rgb, mark) * (1.0 - 0.79 * night);
	ALPHA = mix(0.23 + 0.52 * grazing * grazing, 0.91, mark);
}
