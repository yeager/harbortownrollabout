shader_type spatial;
global uniform float harbor_scene_time;
render_mode world_vertex_coords, cull_disabled;

uniform vec4 leaf_color : source_color;
uniform sampler2D leaf_grain : repeat_enable, filter_linear_mipmap;
varying vec2 grain_uv;
varying vec3 rest_position;
uniform float stiffness = 1.0;
uniform bool linden_leaf = false;
uniform float linden_veins : hint_range(0.0, 1.0) = 1.0;
uniform bool spruce_needles = false;
uniform float spruce_spring_growth : hint_range(0.0, 1.0) = 0.0;
uniform bool use_leaf_silhouette = false;
uniform bool pin_leaf_base = false;
uniform float oak_veins : hint_range(0.0, 1.0) = 1.0;
uniform float oak_canopy_variation : hint_range(0.0, 1.0) = 1.0;
uniform float oak_translucency : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D leaf_silhouette : filter_linear_mipmap, repeat_disable;

void vertex() {
	// Project before the wind offset so the grain moves with the branch.
	rest_position = VERTEX;
	grain_uv = vec2(VERTEX.x + 0.43 * VERTEX.z, VERTEX.y + 0.71 * VERTEX.z) * 1.5;
	float breeze = sin(harbor_scene_time * 1.15 + dot(VERTEX.xz, vec2(0.31, 0.18)));
	float flutter = sin(harbor_scene_time * 2.7 + dot(VERTEX, vec3(1.3, 2.2, 0.7)));
	VERTEX.xz += vec2(0.036, 0.014) * (breeze + 0.22 * flutter) * stiffness * (pin_leaf_base ? (UV2.x - .07) : 1.0);
}

void fragment() {
	float grain = texture(leaf_grain, grain_uv).r;
	ALBEDO = leaf_color.rgb * mix(0.7, 1.1, grain);
	ROUGHNESS = 0.88;
	if (linden_leaf) {
		// The underside is paler and rougher; a thin blade transmits light from behind.
		if (!FRONT_FACING) {
			ALBEDO = mix(ALBEDO, ALBEDO * 0.78 + vec3(0.048, 0.070, 0.033), 0.58);
			ROUGHNESS = 0.95;
		}
		// The linden export packs one blade per cell of a 104-column atlas.
		vec2 blade = fract(vec2(UV.x, 1.0 - UV.y) * 104.0);
		float flank = abs(blade.y - .50);
		float detail = max(fwidth(blade.x), fwidth(blade.y));
		float visible_veins = linden_veins * (1.0 - smoothstep(.015,.065,detail));
		float midrib = 1.0 - smoothstep(.003,.013,flank);
		float fork = 1.0 - smoothstep(.005,.017,abs(blade.x - .175 - flank*.54));
		fork *= 1.0 - smoothstep(.30,.40,flank);
		float raised = blade.x - flank*.38 - flank*flank*.51;
		float trace = abs(fract((raised - .24)*6.8 + .5) - .5);
		float secondary = (1.0 - smoothstep(.021,.070,trace))
			* smoothstep(.19,.28,raised) * (1.0 - smoothstep(.30,.43,flank));
		float veins = max(midrib,max(fork*.75,secondary*.58)) * visible_veins;
		float strength = FRONT_FACING ? .53 : .92;
		ALBEDO = mix(ALBEDO, ALBEDO * 1.17 + vec3(.105,.102,.040), veins * strength);
		BACKLIGHT = leaf_color.rgb * mix(0.28, 0.57, grain) * (1.0 - veins*.44);
	}
	ALPHA = 1.0;
	if (spruce_needles) {
		// The spruce export packs one complete shoot per cell of a 51-column atlas.
		vec2 atlas = vec2(UV.x, 1.0 - UV.y) * 51.0;
		vec2 shoot = fract(atlas);
		float flank = shoot.x - .50;
		float across = abs(flank) / .44;
		float along = (shoot.y - .06) / .882;
		float needle = along * 16.0 - across * 1.34 + step(0.0, flank) * .5;
		float resolution = 1.0 - smoothstep(.18, .75, fwidth(needle));
		float width = mix(.49, .10, smoothstep(.14,1.0,across));
		float shaft = 1.0 - smoothstep(width * .86, width, abs(fract(needle) - .5));
		float outline = max(shaft, 1.0 - smoothstep(.63, .85, across));
		ALPHA = mix(1.0, outline, resolution);
		ALBEDO *= mix(1.0, mix(.83, 1.30, shaft), resolution);
		ROUGHNESS = mix(.88, mix(.93, .74, shaft), resolution);
		// New growth starts at the end of each twig, with different lengths
		// on neighbouring shoots. Keep the colour transition below the tip.
		vec2 shoot_id = floor(atlas);
		float maturity = fract(sin(dot(shoot_id, vec2(12.9898, 78.233))) * 43758.5453);
		float green_tip = smoothstep(.66 + maturity * .17, .91, along) * spruce_spring_growth;
		ALBEDO = mix(ALBEDO, ALBEDO * vec3(1.25, 1.24, .69) + vec3(.09, .12, .016), green_tip * .85);
		ROUGHNESS = mix(ROUGHNESS, .90, green_tip);
	}
	if (use_leaf_silhouette) {
		vec4 oak = texture(leaf_silhouette, UV2);
		ALPHA = oak.a;
		// Adjacent shoots share a tone, with lighter yellow-green growth in patches.
		float clusters = sin(dot(rest_position, vec3(2.4, 1.5, 1.3)))
			* sin(dot(rest_position, vec3(-1.1, 2.1, 2.7)));
		float new_growth = smoothstep(-.45, .70, clusters);
		vec3 shoot_tint = mix(vec3(.79, .88, .85), vec3(1.33, 1.13, .70), new_growth);
		ALBEDO *= mix(vec3(1.0), shoot_tint, oak_canopy_variation);
		float veins = (1.0 - oak.r) * oak_veins;
		ALBEDO = mix(ALBEDO, ALBEDO * 1.18 + vec3(0.045, 0.035, 0.012), veins);
		ROUGHNESS = mix(ROUGHNESS, 0.94, veins);
		// The thin blade transmits more light than the thicker veins and midrib.
		if (!FRONT_FACING) {
			vec3 underside = ALBEDO * vec3(1.02,1.10,.86) + vec3(.061,.079,.026);
			ALBEDO = mix(ALBEDO, underside, oak_translucency * .61);
			ROUGHNESS = mix(ROUGHNESS, .96, oak_translucency);
		}
		BACKLIGHT = leaf_color.rgb * vec3(.69,1.0,.29)
			* mix(.39,.72,grain) * (1.0 - veins*.68) * oak_translucency;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.42;
}
