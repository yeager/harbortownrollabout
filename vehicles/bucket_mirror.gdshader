shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;

uniform sampler2D mirror_feed : filter_linear, repeat_disable;
uniform vec4 feed_region = vec4(0.0, 0.0, 1.0, 1.0);

void fragment() {
	vec2 mirror_uv = feed_region.xy + vec2(1.0 - UV.x, UV.y) * feed_region.zw;
	ALBEDO = texture(mirror_feed, mirror_uv).rgb * vec3(0.91, 0.95, 0.97);
}
