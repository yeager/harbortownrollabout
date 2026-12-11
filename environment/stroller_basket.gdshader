shader_type spatial;

varying vec3 basket_position;

void vertex() {
	basket_position = VERTEX;
}

void fragment() {
	vec2 grid = vec2(basket_position.x + basket_position.z, basket_position.y) * 195.0;
	vec2 cell = abs(fract(grid) - .5);
	float thread = 1.0 - smoothstep(.10, .20, min(cell.x, cell.y));
	float visible_weave = 1.0 - smoothstep(.20, .58, max(fwidth(grid.x), fwidth(grid.y)));
	ALBEDO = mix(vec3(.067, .076, .080), vec3(.119, .137, .142), thread * visible_weave);
	ROUGHNESS = .91;
	ALPHA = mix(1.0, thread, visible_weave);
	ALPHA_SCISSOR_THRESHOLD = .40;
}
