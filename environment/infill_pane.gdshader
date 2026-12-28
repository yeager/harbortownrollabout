shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform vec4 sky_top : source_color = vec4(0.42, 0.58, 0.64, 1.0);
uniform vec4 sky_base : source_color = vec4(0.21, 0.34, 0.38, 1.0);
uniform vec4 curtain : source_color = vec4(0.61, 0.60, 0.52, 1.0);

varying vec2 inset;
varying vec3 sky;
varying float reflection;

void vertex() {
	// Project each corner onto a recessed blind in the vertical pane's local axes.
	vec3 eye = normalize(transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz) - VERTEX);
	vec3 right = cross(vec3(0., 1., 0.), NORMAL);
	float facing = clamp(dot(eye, NORMAL), 0.0, 1.0);
	inset = UV - vec2(dot(eye, right), -eye.y) * (.075 / max(.30, facing));
	float sky_height = clamp(.4 - eye.y * 1.2 + (.5 - UV.y)*.45, 0., 1.);
	sky = mix(sky_base.rgb, sky_top.rgb, sky_height);
	float grazing = 1.0 - facing;
	reflection = .32 + .55 * grazing * grazing;
}

void fragment() {
	vec2 edge = min(inset, 1.0 - inset);
	float opening = smoothstep(-.012, .012, min(edge.x, edge.y));
	float shade = 1.0 - smoothstep(UV2.x - .015, UV2.x + .015, inset.y);
	vec3 room = mix(sky * .76, curtain.rgb, shade) * mix(.26, 1.0, opening);
	ALBEDO = mix(room, sky, reflection);
	ROUGHNESS = .18 + .09 * shade;
	EMISSION = vec3(1.0, .55, .23) * night * UV2.y * (.72 - .24 * UV.y)
			* (1.0 - .6 * shade) * opening * (1.22 - reflection);
}
