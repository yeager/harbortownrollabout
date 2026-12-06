shader_type spatial;
render_mode cull_disabled;

uniform sampler2D fabric_tile : filter_linear_mipmap, repeat_enable;
uniform float wind_time = 0.0;
uniform float wind_load : hint_range(0.0, 1.0) = 0.58;
uniform bool stitched_panels = true;
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform vec4 orange : source_color = vec4(0.94, 0.33, 0.15, 1.0);
uniform vec4 white : source_color = vec4(1.0, 0.96, 0.86, 1.0);
varying float along_cloth;

void vertex() {
	float t = clamp(VERTEX.x / 1.6, 0.0, 1.0);
	along_cloth = t;
	// Bend along a circular arc so the cloth hangs without losing its length.
	float inflation = smoothstep(0.10, 0.88, wind_load);
	float curvature = mix(1.43, 0.11, inflation);
	float angle = curvature * t;
	float sine = sin(angle);
	float cosine = cos(angle);
	mat2 crease = mat2(vec2(cosine, -sine), vec2(sine, cosine));
	vec2 cross_section = vec2(VERTEX.x - t * 1.6, VERTEX.y);
	VERTEX.xy = vec2(sine, cosine - 1.0) * (1.6 / curvature) + crease * cross_section;
	NORMAL.xy = crease * NORMAL.xy;

	float phase = wind_time * mix(2.5, 5.3, inflation) - t * 9.0;
	float amplitude = mix(0.019, 0.063, inflation);
	vec2 wave = vec2(sin(phase), 0.64 * cos(phase));
	VERTEX.yz += t * t * amplitude * wave;
	vec2 slope = 2.0 * t * amplitude * wave;
	slope += t * t * amplitude * vec2(-9.0 * cos(phase), 5.76 * sin(phase));
	NORMAL.x -= dot(NORMAL.yz, slope / 1.6);
	NORMAL = normalize(NORMAL);
}

void fragment() {
	float band = along_cloth * 5.0;
	float stripe = sin(PI * band);
	float antialias = max(fwidth(stripe), 0.001);
	vec3 tint = mix(white.rgb, orange.rgb, smoothstep(-antialias, antialias, stripe));
	tint = mix(tint, orange.rgb, smoothstep(0.98, 0.997, along_cloth));
	float fiber = texture(fabric_tile, vec2(UV.x * 5.0, along_cloth * 8.0)).r;
	float stitch = 1.0 - smoothstep(0.012, 0.030, abs(fract(band + 0.5) - 0.5));
	ALBEDO = tint * (0.82 + fiber * 0.24 - stitch * 0.10);
	if (stitched_panels) {
		// Two rows of thread straddle each joined panel. UV.x follows the circumference.
		float seam = abs(fract(band + 0.5) - 0.5);
		float seam_pixel = max(fwidth(band), 0.0007);
		float folded_edge = 1.0 - smoothstep(0.005 - seam_pixel, 0.010 + seam_pixel, seam);
		float row_dist = abs(seam - 0.022);
		float row = 1.0 - smoothstep(0.002 - seam_pixel, 0.006 + seam_pixel, row_dist);
		float pitch = UV.x * 112.0;
		float pitch_pixel = max(fwidth(pitch), 0.001);
		float stagger = fract(pitch + 0.31 * step(0.5, fract(band)));
		float thread = (1.0 - smoothstep(0.25 - pitch_pixel, 0.39 + pitch_pixel, abs(stagger - 0.5)));
		thread *= row * (1.0 - smoothstep(0.28, 0.75, pitch_pixel));
		float panel_edges = smoothstep(0.075, 0.16, along_cloth)
			* (1.0 - smoothstep(0.87, 0.95, along_cloth));
		vec3 seam_tint = tint * (0.77 + fiber * 0.25 - folded_edge * 0.07);
		seam_tint = mix(seam_tint, tint * 0.58 + vec3(0.25), 0.76 * thread);
		ALBEDO = mix(ALBEDO, seam_tint, panel_edges);
	}
	float header = 1.0 - smoothstep(0.033, 0.042, along_cloth);
	float seam_distance = min(abs(along_cloth - 0.011), abs(along_cloth - 0.034));
	float hem = 1.0 - smoothstep(0.001, 0.0035, seam_distance);
	ALBEDO *= 1.0 - header * 0.12 + hem * 0.13;
	float outlet = smoothstep(0.951, 0.972, along_cloth);
	float outlet_stitch = 1.0 - smoothstep(0.07, 0.20, abs(fract(along_cloth * 100.0 + 0.5) - 0.5));
	ALBEDO *= 1.0 - outlet * 0.17 + outlet * outlet_stitch * 0.12;
	float moisture = wet * mix(0.46, 0.83, fiber);
	ALBEDO *= 1.0 - moisture * 0.25;
	ROUGHNESS = mix(0.91, 0.61, moisture);
}
