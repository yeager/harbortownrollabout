shader_type spatial;

uniform vec3 yellow : source_color = vec3(1.0, 0.91, 0.09);
uniform vec3 red : source_color = vec3(0.78, 0.075, 0.065);
uniform float offset_z;
uniform float retroreflection_strength = 0.65;
varying float height;
varying float column;

void vertex() {
	column = (VERTEX.z + offset_z) / 0.20;
	height = VERTEX.y;
}

void fragment() {
	float parity = mod(floor(column) + step(0.0, height), 2.0);
	ALBEDO = mix(yellow, red, parity);
	ROUGHNESS = 0.32;
}

void light() {
	float incidence = max(dot(NORMAL, LIGHT), 0.0);
	float returned = 0.0;
	if (!LIGHT_IS_DIRECTIONAL) {
		returned = retroreflection_strength * pow(max(dot(LIGHT, VIEW), 0.0), 40.0);
	}
	DIFFUSE_LIGHT += incidence * (1.0 / PI + returned) * ATTENUATION * LIGHT_COLOR;
}
