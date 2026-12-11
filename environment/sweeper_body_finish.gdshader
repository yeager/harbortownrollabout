shader_type spatial;

uniform sampler2D finish_grain : filter_linear_mipmap, repeat_enable;
uniform vec4 paint : source_color;
uniform vec4 road_dust : source_color = vec4(0.54, 0.48, 0.40, 1.0);
uniform float paint_roughness = 0.46;
uniform float dust_bottom = 0.78;
uniform float dust_top = 1.16;
uniform float dust_strength = 0.42;

varying vec3 local_point;
varying vec3 local_normal;

void vertex() {
	local_point = VERTEX;
	local_normal = NORMAL;
}

float grain(vec3 point, vec3 weights) {
	return texture(finish_grain, point.yz).r * weights.x
		+ texture(finish_grain, point.xz).r * weights.y
		+ texture(finish_grain, point.xy).r * weights.z;
}

void fragment() {
	vec3 axis = abs(normalize(local_normal));
	vec3 weights = axis * axis;
	weights /= weights.x + weights.y + weights.z;
	float speckle = clamp((grain(local_point * 9.0, weights) - 0.78) * 4.5, 0.0, 1.0);
	float mottling = clamp((grain(local_point * vec3(0.55,0.82,0.61), weights) - 0.78) * 4.5, 0.0, 1.0);
	float edge = 1.0 - smoothstep(dust_bottom, dust_top,
		local_point.y + 0.115 * (mottling - 0.5));
	float dust = edge * dust_strength * (0.32 + 0.58 * mottling);
	vec3 enamel = paint.rgb * mix(0.91, 1.035, speckle);
	ALBEDO = mix(enamel, road_dust.rgb, dust);
	ROUGHNESS = mix(paint_roughness + 0.085 * (speckle - 0.5), 0.88, dust);
	METALLIC = mix(0.10, 0.0, dust);
}
