shader_type spatial;

instance uniform bool residential_interior = false;
uniform float night : hint_range(0.0, 1.0);
uniform vec4 sky_top : source_color = vec4(0.42, 0.58, 0.64, 1.0);
uniform vec4 sky_base : source_color = vec4(0.21, 0.34, 0.38, 1.0);
uniform vec4 curtain : source_color = vec4(0.61, 0.60, 0.52, 1.0);

varying vec2 inset;
varying vec4 entrance;
varying vec3 sky;
varying float reflection;

void vertex() {
	// Project each corner onto a recessed blind in the vertical pane's local axes.
	vec3 eye = normalize(transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz) - VERTEX);
	vec3 right = cross(vec3(0., 1., 0.), NORMAL);
	// Negative blind height identifies the three panes of a shop entrance.
	entrance.xy = VERTEX.xy;
	float facing = clamp(dot(eye, NORMAL), 0.0, 1.0);
	inset = UV - vec2(dot(eye, right), -eye.y) * (.075 / max(.30, facing));
	entrance.zw = VERTEX.xy + (inset - UV) * vec2(5.0, -5.0);
	float sky_height = clamp(.4 - eye.y * 1.2 + (.5 - UV.y)*.45, 0., 1.);
	sky = mix(sky_base.rgb, sky_top.rgb, sky_height);
	float grazing = 1.0 - facing;
	reflection = .32 + .55 * grazing * grazing;
}

void fragment() {
	vec2 edge = min(inset, 1.0 - inset);
	float opening = smoothstep(-.012, .012, min(edge.x, edge.y));
	if (UV2.x < 0.0) {
		// Move the partition with the view, keeping the decals on the glass.
		float frame = abs(fract(entrance.z / .84 + .5) - .5);
		float wall = smoothstep(.015, .048, frame) * smoothstep(.83, .91, entrance.w);
		float light = 1.0 - smoothstep(.022, .048, abs(entrance.w - 2.21));
		float strip = abs(abs(entrance.y - 1.475) - .295);
		float mark = abs(fract(entrance.x / .13 + .5) - .5) * .13;
		float decal = 1.0 - smoothstep(.020, .034, max(mark, strip));
		decal *= 1.0 - smoothstep(.023, .06, fwidth(entrance.x));
		ALBEDO = mix(sky * (.48 + .32 * wall + .2 * reflection), vec3(.72, .76, .74), decal);
		EMISSION = vec3(.98, .65, .34) * opening * (1.0 - decal) *
				(night * (.12 + .24 * wall) + light * (.19 + night * .55));
		ROUGHNESS = .16 + .48 * decal;
	} else if (residential_interior) {
		// The blind is close to the glass. The rear wall shifts farther with the view.
		vec2 wall_uv = UV + 3.2 * (inset - UV);
		float side = step(.3, UV2.x);
		float wall = smoothstep(-.05, .06, min(wall_uv.x, 1.0 - wall_uv.x));
		float blind = 1.0 - smoothstep(UV2.x - .015, UV2.x + .015, inset.y);
		float drape = 1.0 - smoothstep(.08, .11, mix(inset.x, 1.0 - inset.x, side));
		float fabric = max(drape, blind);
		// Alternate the side of the lamp with the existing blind layout.
		vec2 lamp = wall_uv - vec2(mix(.71, .29, side), mix(.43, .68, side));
		float pool = 1.0 / (1.0 + dot(lamp, lamp) * 13.0);
		vec2 footprint = fwidth(wall_uv);
		float soft = clamp(footprint.y, .008, .08);
		float shade = 1.0 - smoothstep(.04, .04 + soft, max(abs(lamp.y), abs(lamp.x) - .3 * lamp.y));
		// Reduce the stem contrast when it projects to less than a pixel.
		float stem = (1.0 - smoothstep(.003, .003 + max(.004, footprint.x), abs(lamp.x)))
				* step(.04, lamp.y) * min(1.0, .009 / max(.001, footprint.x));
		float glow = (.63 + .52 * wall + .72 * pool + shade) * (1.0 - .41 * wall_uv.y);
		glow *= 1.0 - .75 * stem;
		vec3 inside = mix(sky * (.25 + .28 * wall), curtain.rgb, fabric);
		inside *= 1.0 - .65 * stem * (1.0 - fabric);
		ALBEDO = mix(inside * (.28 + .72 * opening), sky, reflection);
		ROUGHNESS = .16 + .10 * fabric;
		EMISSION = mix(vec3(1., .48, .17), vec3(1., .71, .39), side) * night * UV2.y
				* mix(glow, .52, fabric) * opening * (1.2 - reflection);
	} else {
		float shade = 1.0 - smoothstep(UV2.x - .015, UV2.x + .015, inset.y);
		vec3 room = mix(sky * .76, curtain.rgb, shade) * mix(.26, 1.0, opening);
		ALBEDO = mix(room, sky, reflection);
		ROUGHNESS = .18 + .09 * shade;
		EMISSION = vec3(1.0, .55, .23) * night * UV2.y * (.72 - .24 * UV.y)
				* (1.0 - .6 * shade) * opening * (1.22 - reflection);
	}
}
