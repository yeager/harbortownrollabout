shader_type spatial;

uniform vec3 asphalt : source_color = vec3(0.21, 0.275, 0.286);
uniform vec3 frost : source_color = vec3(0.86, 0.90, 0.92);
uniform vec3 ivory : source_color = vec3(1.0, 0.98, 0.90);
uniform vec3 crimson : source_color = vec3(0.81, 0.14, 0.125);
uniform vec3 amber : source_color = vec3(1.0, 0.83, 0.27);
uniform float wet = 0.0;
uniform float snow_cover = 0.0;
varying vec3 local;
varying float top;

void vertex() {
	local = VERTEX;
	top = max(NORMAL.y, 0.0);
}

void fragment() {
	vec2 p = abs(local.xz);
	float radius = length(p);
	float aa = max(.001, .5 * length(fwidth(local.xz)));
	float scale = .5 / aa;
	float bars = max(abs(p.x - .915) - .235, p.y - 1.55);
	float bridge = max(p.x - .915, p.y - .22);
	vec3 edges = vec3(abs(radius - 7.68) - .16,
			max(max(p.x, p.y) - 5.4, min(p.x, p.y) - 1.8), min(bars, bridge));
	vec3 ink = clamp(.5 - edges * scale, 0.0, 1.0) * top;
	float paint = max(ink.x, ink.y);
	vec3 enamel = mix(mix(ivory, crimson, ink.z), amber, ink.x);

	// Antiskid panels, a recessed perimeter channel and two skid contact bands.
	float seam = abs(fract(local.x / .84 + .5) - .5) * .84;
	float joint = clamp(.5 + (.009 - seam) * scale, 0.0, 1.0);
	float channel = clamp(.5 + (.05 - abs(radius - 7.95)) * scale, 0.0, 1.0);
	float wear = clamp(1.0 - abs(p.y - 1.08) * 6.0, 0.0, 1.0)
			* clamp(2.0 - abs(local.x - .265), 0.0, 1.0);
	vec2 cell = floor(local.xz * 40.0);
	float grit = fract(52.982 * fract(dot(cell, vec2(.06711, .00584)))) - .5;
	float detail = clamp(1.15 - aa * 32.0, 0.0, 1.0);
	float finish = (grit * .15 - joint * .24) * detail - wear * .16 - channel * .35;
	float snow = top * smoothstep(.12, .92, snow_cover * .45 + grit * detail * .28) * smoothstep(0.0, .22, snow_cover);
	vec3 deck = mix(asphalt * (1.0 - wet * .42), frost, snow);
	ALBEDO = mix(deck, enamel * (1.0 - wet * .16), paint) * (1.0 + top * finish);
	ROUGHNESS = mix(mix(mix(.92, .23, wet), .94, snow), mix(.78, .48, wet), paint) + finish * .16;
}
