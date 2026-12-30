shader_type spatial;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D surface : hint_default_white, filter_linear_mipmap;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(0.0);
uniform vec3 origin;
uniform vec3 span;
uniform vec4 lamps;
uniform vec4 rear_glass;
uniform float rear_offset;
uniform float rear_depth;
uniform vec2 front_glass;
uniform vec3 beacon;
uniform bool amber_beacon;
varying vec3 local;
void vertex() {
	local = (VERTEX - origin) / span;
}
void fragment() {
	vec3 base = texture(paint, UV).rgb;
	vec3 orm = texture(surface, UV).rgb;
	ALBEDO = base * 0.88;
	SPECULAR = 0.32;
	NORMAL_MAP = texture(detail, UV).rgb;
	NORMAL_MAP_DEPTH = 0.16;
	METALLIC = min(0.24, orm.b);
	ROUGHNESS = clamp(orm.g,0.46,0.78);
	if (tint.a > 0.0) {
		ALBEDO = tint.rgb;
		ROUGHNESS = 0.23;
		METALLIC = 0.03;
		NORMAL_MAP_DEPTH = 0.0;
	}
	float side = local.x*2.0-1.0;
	float x = abs(side);
	vec2 lens = (vec2(abs(side-rear_offset),local.y)-rear_glass.xy)/rear_glass.zw;
	if (local.z > rear_depth && max(abs(lens.x),abs(lens.y)) < 1.0) {
		if (lamps.z*side > 0.0 && lens.x > 0.24 && lens.y > 0.05) {
			EMISSION = vec3(2.5,0.83,0.02);
		} else if (lens.x < -0.46 && lens.y > 0.05 && lamps.y > 0.0) {
			EMISSION = vec3(lamps.y);
		} else if (lens.y < 0.05) {
			EMISSION = vec3(1.0,0.025,0.01)*lamps.x;
		}
	}
	if (local.z < 0.11 && lamps.z*side > 0.0 && abs(x-front_glass.x)<0.065
			&& abs(local.y-front_glass.y)<0.022) {
		EMISSION = vec3(2.5,0.83,0.02);
	}
	if (local.z < beacon.z && abs(x-beacon.x)<0.10 && abs(local.y-beacon.y)<0.023
			&& (lamps.w == 2.0 || side*lamps.w > 0.0)) {
		EMISSION = amber_beacon ? vec3(3.0,1.3,0.02) : vec3(0.04,0.5,4.0);
	}
}
