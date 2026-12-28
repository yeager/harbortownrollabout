shader_type spatial;
render_mode cull_disabled;

uniform vec4 paint : source_color;
uniform vec3 origin;
uniform float course;
uniform float first_lap;
varying vec3 local;
varying vec3 lateral;

void vertex() {
	local = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origin;
	lateral = abs(NORMAL.x) > abs(NORMAL.z) ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
}

void fragment() {
	// Keep courses aligned across the separate wall, gable and bay meshes.
	bool horizontal = local.y >= first_lap;
	float along_wall = dot(local, lateral);
	float board = horizontal ? (local.y - first_lap) / course : along_wall / 0.18;
	float lengthwise = horizontal ? along_wall : local.y;
	float u = fract(board) - 0.5;
	float pixel = max(fwidth(board), 0.001);
	float visible = 1.0 - smoothstep(0.16, 0.52, pixel);
	float joint = smoothstep(0.455 - pixel * 0.5, 0.50 + pixel * 0.5, abs(u));
	float tint = fract(floor(board) * 0.618034) - 0.5;
	float grain = sin(board * 37.7 + lengthwise * tint * 2.8)
		* (1.0 - smoothstep(0.025, 0.085, pixel));
	vec3 across = horizontal ? vec3(0.,1.,0.) : lateral;
	ALBEDO = paint.rgb * (1.0 + visible * (0.13 * tint - 0.43 * joint + 0.028 * grain));
	ROUGHNESS = 0.79 + visible * (0.12 * joint + 0.04 * grain);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * across * visible
		* (sign(u) * joint * 0.38 + 0.045 * grain));
}
