shader_type spatial;

uniform vec3 ink : source_color;
uniform vec3 enamel : source_color;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// Both faces have a dark rolled rim and a pair of steel fixing caps.
	vec2 p = abs(local.xy);
	vec2 d = p - vec2(.844, .084);
	float radius = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
	float width = max(fwidth(radius), .0001);
	float face = clamp((.016 - radius) / width + .5, 0.0, 1.0);
	float cap = distance(p, vec2(.841, 0.0));
	float steel = clamp((.010 - cap) / max(fwidth(cap), .0001) + .5, 0.0, 1.0);
	ALBEDO = mix(mix(ink, enamel, face), vec3(.34, .39, .42), steel);
	ROUGHNESS = mix(.38, .25, steel);
	METALLIC = steel * .72;
}
