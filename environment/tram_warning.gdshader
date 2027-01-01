shader_type spatial;

// One strip mesh across the entire platform, with the first stud as the tile datum.
uniform sampler2D grit : filter_linear_mipmap, repeat_enable;
uniform sampler2D grain_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain_roughness : filter_linear_mipmap, repeat_enable;
uniform float first_stud;
uniform float pitch;
varying vec2 plate;

void vertex() {
	plate = VERTEX.xz;
}

void fragment() {
	vec2 grain_uv = plate * 5.0;
	float speckle = texture(grit, grain_uv).r;
	float along = plate.y - first_stud + .5 * pitch;
	float footprint = max(fwidth(along), .0005);
	// Leave six pairs per panel. Soften the joint and stud sockets in distant views.
	float seam = abs(mod(along + 3.0 * pitch, 6.0 * pitch) - 3.0 * pitch);
	float joint = (1.0 - smoothstep(.001, .003 + footprint, seam)) * (.003 / (.003 + footprint));
	float rim = smoothstep(.084, .089, abs(plate.x));
	float socket = length(vec2(abs(plate.x) - .04, mod(along, pitch) - .5 * pitch));
	float recess = (1.0 - smoothstep(.024, .031, socket)) * (1.0 - smoothstep(.004, .035, footprint));
	vec3 yellow = vec3(.99, .745, .077);
	vec3 colour = mix(yellow, vec3(.29, .24, .16), max(joint, rim));
	colour *= (1.0 + .33 * (speckle - .84)) * (1.0 - .26 * recess);
	ALBEDO = OUTPUT_IS_SRGB ? colour : colour * colour;
	ROUGHNESS = .87 * texture(grain_roughness, grain_uv).g;
	NORMAL_MAP = texture(grain_normal, grain_uv).rgb;
	NORMAL_MAP_DEPTH = .76;
}
