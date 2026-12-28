shader_type spatial;

uniform bool cowling = false;
uniform vec3 gelcoat : source_color;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float rounded_box(vec2 point, vec2 half_size, float radius) {
	vec2 q = abs(point) - half_size + radius;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec3 paint = gelcoat;
	float rough = 0.35;
	float metal = 0.0;
	vec3 width = max(fwidth(p), vec3(0.0004));
	if (cowling) {
		// The engine cover uses the source mesh's vertical datum.
		float skirt = 1.0 - smoothstep(0.49-width.y, 0.49+width.y, p.y);
		float stripe = 1.0 - smoothstep(0.006, 0.006+width.y, abs(p.y-0.448));
		paint = mix(paint, vec3(0.023,0.058,0.098), skirt);
		paint = mix(paint, vec3(0.21,0.50,0.65), stripe);
		rough = 0.29 + skirt * 0.13;
	} else if (p.z > 0.29) {
		// The forward inspection hatch clears the instrument recess on the aft face.
		float aa = max(width.x, width.y);
		vec2 uv = p.xy - vec2(0.0,0.018);
		float edge = rounded_box(uv,vec2(0.285,0.19),0.032);
		float front = smoothstep(0.29,0.302,p.z);
		float seal = (1.0-smoothstep(0.004,0.004+aa,abs(edge))) * front;
		float lid = (1.0-smoothstep(-aa,aa,edge)) * front;
		float latch = length(uv-vec2(0.0,0.125));
		float bezel = (1.0-smoothstep(0.032,0.032+aa,latch)) * front;
		float slot = (1.0-smoothstep(0.0,aa,rounded_box(uv-vec2(0.0,0.125),vec2(0.019,0.005),0.004))) * front;
		paint *= 1.0 - 0.14*lid;
		paint = mix(paint,vec3(0.32,0.37,0.41),bezel);
		paint = mix(paint,vec3(0.018,0.034,0.05),max(seal,slot));
		metal = 0.78 * bezel * (1.0-slot);
		rough += lid*0.12 + seal*0.18 - bezel*0.21;
	}
	ALBEDO = paint;
	ROUGHNESS = rough;
	METALLIC = metal;
}
