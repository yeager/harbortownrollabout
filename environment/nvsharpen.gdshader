// The MIT License(MIT)
//
// Copyright(c) 2022 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy of
// this software and associated documentation files(the "Software"), to deal in
// the Software without restriction, including without limitation the rights to
// use, copy, modify, merge, publish, distribute, sublicense, and / or sell copies of
// the Software, and to permit persons to whom the Software is furnished to do so,
// subject to the following conditions :
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
// FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.IN NO EVENT SHALL THE AUTHORS OR
// COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
// IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
// CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

// SDR fragment adaptation of NVIDIA Image Scaling SDK v1.0.3 NVSharpen.
// https://github.com/NVIDIAGameWorks/NVIDIAImageScaling/tree/main/NIS
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scene : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 tuning; // Strength min/max and limit min/max from NIS_Config.h.
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

float luminance_at(vec2 uv) {
	return dot(textureLod(scene, uv, 0.0).rgb, LUMA);
}

vec4 contrast(vec4 a, vec4 b, float center) {
	return max(max(a, b), vec4(center)) - min(min(a, b), vec4(center));
}

void fragment() {
	vec2 x = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
	vec2 y = vec2(0.0, SCREEN_PIXEL_SIZE.y);
	vec2 uv = SCREEN_UV;
	vec4 source = textureLod(scene, uv, 0.0);
	float c = dot(source.rgb, LUMA);
	float n = luminance_at(uv - y);
	float s = luminance_at(uv + y);
	float w = luminance_at(uv - x);
	float e = luminance_at(uv + x);
	float nw = luminance_at(uv - x - y);
	float ne = luminance_at(uv + x - y);
	float sw = luminance_at(uv - x + y);
	float se = luminance_at(uv + x + y);

	// Edge map in the 0, 90, 45 and 135 degree directions.
	vec4 g = abs(vec4(nw+n+ne-sw-s-se, nw+w+sw-ne-e-se,
			w+nw+n-s-se-e, w+sw+s-n-ne-e));
	vec2 hi = max(g.xz, g.yw);
	vec2 lo = min(g.xz, g.yw);
	bvec2 detect = greaterThan(hi, max(max(lo * (2254.0 / 1024.0), vec2(0.0625)), lo.yx));
	vec2 weights = vec2(detect);
	if (all(detect)) {
		weights = hi / (hi.x + hi.y);
	}
	vec2 first = step(g.yw, g.xz);
	vec4 direction = vec4(first.x, 1.0-first.x, first.y, 1.0-first.y) * weights.xxyy;

	vec4 a = vec4(n, w, (w+n)*0.5, (s+w)*0.5);
	vec4 b = vec4(s, e, (s+e)*0.5, (e+n)*0.5);
	vec4 left = contrast(vec4(luminance_at(uv-2.0*y), luminance_at(uv-2.0*x), nw, sw), a, c);
	vec4 right = contrast(vec4(luminance_at(uv+2.0*y), luminance_at(uv+2.0*x), se, ne), b, c);
	vec4 ratio = max(left, right) / (min(left, right) + 1.0/255.0);
	vec4 anti_ringing = 1.0 - clamp((ratio - 2.0) / 8.0, 0.0, 1.0);
	float ramp = 1.0 - clamp((c - 0.45) / 0.45, 0.0, 1.0);
	float strength = mix(tuning.x, tuning.y, ramp);
	float limit = mix(tuning.z, tuning.w, ramp) * c;
	vec4 usm = clamp((2.0*c - a - b) * (0.6001 * strength), -limit, limit);
	COLOR = vec4(clamp(source.rgb + dot(direction, usm * anti_ringing), 0.0, 1.0), source.a);
}
