shader_type spatial;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D surface : hint_default_white, filter_linear_mipmap;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(0.0);
uniform vec3 origin;
uniform vec3 span;
uniform vec4 lamps;
uniform vec4 rear_glass;
uniform vec4 rear_indicator;
uniform vec4 rear_reverse;
uniform vec4 rear_frame = vec4(0.0);
uniform bool classic_enamel;
uniform bool conversion_van;
uniform bool tourer;
uniform bool white_roadster;
uniform bool glazed_loader;
uniform bool two_door;
uniform bool orange_registration;
uniform sampler2D registration_plate : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D skyline : source_color, filter_linear, repeat_enable;
uniform bool blue_coupe;
uniform bool round_tail_pair;
uniform bool striped_fastback;
uniform bool black_coupe;
uniform bool roadside;
uniform bool pumper;
uniform bool medical_van;
uniform bool response_suv;
uniform bool supercar_lamps;
uniform bool patrol_wrap;
uniform bool patrol_decals;
uniform bool fitted_suv;
uniform bool executive_paint;
uniform bool stainless;
uniform bool golf_cart;
uniform sampler2D service_panel : source_color, filter_linear_mipmap, repeat_disable;
uniform bool rally_livery;
uniform sampler2D rally_panel : source_color, filter_linear_mipmap, repeat_disable;
uniform float rear_offset;
uniform float rear_depth;
uniform vec2 front_glass;
uniform vec4 headlamps;
uniform float front_offset;
uniform float second_pair;
uniform vec2 beam_depth;
uniform vec2 signal_depth;
uniform vec4 beacon;
uniform vec2 beacon_depth;
uniform bool amber_beacon;
uniform bool retract_hitch;
uniform bool pickup_lamps;
uniform bool pickup_trim;
uniform bool sedan_lamps;
uniform float front_beam;
varying vec3 local;
varying float rear_facing;
void vertex() {
	// Ease the scanned bumper onto one plate plane and straighten the grille.
	if (pickup_trim && VERTEX.z < -2.06) {
		float across = abs(VERTEX.x-.145);
		if (VERTEX.y >= 2.07 && VERTEX.y <= 2.30 && VERTEX.z < -2.26) {
			float weight = .8*smoothstep(2.26,2.38,-VERTEX.z)*(1.0-smoothstep(.29,.83,across));
			VERTEX.z = mix(VERTEX.z,-2.39,weight);
		} else if (VERTEX.y > 2.31 && VERTEX.y < 2.8 && across < .86) {
			VERTEX.z = mix(VERTEX.z,-2.182+.105*(VERTEX.y-2.32),
					.7*smoothstep(2.06,2.132,-VERTEX.z)*(1.0-smoothstep(.68,.86,across)));
		}
	}
	local = (VERTEX - origin) / span;
	rear_facing = NORMAL.z;
	// Retract the green tractor's lower arms into the spreader crossmember.
	if (retract_hitch && VERTEX.z > 2.0 && VERTEX.y < 0.75 && abs(VERTEX.x) < 0.45) {
		VERTEX.z = 2.0 + (VERTEX.z - 2.0) * 0.25;
	}
}
bool inside_lens(vec2 point, vec4 zone) {
	return all(lessThan(abs(point-zone.xy),zone.zw));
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
	if (stainless && tint.a == 0.0) {
		// Keep the moulded fascias, lamp lenses and dark trim out of the satin finish.
		float panel = smoothstep(.19,.46,min(base.r,min(base.g,base.b)));
		panel *= smoothstep(.038,.054,local.z) * (1.0-smoothstep(.924,.949,local.z));
		ALBEDO *= mix(vec3(1.0),vec3(.62,.65,.68),panel);
		METALLIC = mix(METALLIC,.74,panel);
		ROUGHNESS = mix(ROUGHNESS,clamp(orm.g,.41,.49),panel);
	}
	if (executive_paint) {
		vec3 body = origin + local * span;
		float upper = smoothstep(.957, 1.016, body.y - .026 * body.z);
		ALBEDO *= mix(vec3(1.0), vec3(.26, .31, .38), upper);
		float outer = abs(body.x);
		if (outer > .84 && body.z > -1.42 && body.z < 1.155) {
			// Follow the rising rocker crease between the two wheel arches.
			float sill = body.y - .024*body.z;
			float ends = min(body.z+1.42, 1.155-body.z);
			float weight = smoothstep(.0,.09,ends)*smoothstep(.84,.9,outer);
			if (sill < .625) {
				float lower = smoothstep(.0,.28,ends)*weight*smoothstep(.22,.27,sill)*(1.0-smoothstep(.48,.625,sill));
				float shadow = smoothstep(.11,.29,OUTPUT_IS_SRGB ? base.r : sqrt(base.r));
				lower *= shadow;
				float fold = smoothstep(.419,.466,sill-.022*body.z);
				vec3 copper = vec3(.59,.465,.4)*(.78+.18*fold);
				vec3 axis = vec3(sign(body.x),-.33+.45*fold,-.01);
				ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? copper : copper*copper,.89*lower);
				NORMAL = normalize(mix(NORMAL,mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*axis,.96*lower));
				NORMAL_MAP_DEPTH *= 1.0-lower;
				ROUGHNESS = mix(ROUGHNESS,.35,lower);
			}
			// A bright sill insert and window surround with a dark lower lip.
			float rail = sill-.303;
			float belt = body.y-1.008-.019*body.z+.009*body.z*body.z;
			float strip = abs(rail) < abs(belt) ? rail : belt;
			float trim = weight*(1.0-smoothstep(.009,.014,abs(strip)));
			vec3 chrome = vec3(.93,.95,.98)*(.17+.83*smoothstep(-.01,-.003,strip));
			ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? chrome : chrome*chrome,trim);
			METALLIC = mix(METALLIC,.32,trim);
			ROUGHNESS = mix(ROUGHNESS,.22,trim);
		}
	}
	if (fitted_suv) {
		// Tone down the baked highlights on the pressed doors and remove the fender badge.
		vec3 body = origin + local * span;
		if (abs(body.x) > .84 && body.y < 1.1 && abs(body.z) < 2.08) {
			float paint_weight = smoothstep(.032, .10, base.g) * (1.0 - smoothstep(.94, 1.10, body.y));
			ALBEDO = mix(ALBEDO, vec3(.145, .15, .16), .56 * paint_weight);
			float badge = 1.0 - smoothstep(.62, 1.0, length((body.yz - vec2(.87, -.923)) / vec2(.054, .15)));
			ALBEDO = mix(ALBEDO, vec3(.14, .145, .153), badge);
			ROUGHNESS = mix(ROUGHNESS, .55, badge);
		}
	}
	if (patrol_decals) {
		vec3 panel = origin + local * span;
		// Follow the rising sill without touching the unit crest or the door text.
		float stripe = panel.y - .024 * panel.z;
		if (abs(panel.x) > .76 && abs(panel.z) < .96 && stripe > .415 && stripe < .645) {
			float middle = abs(panel.z - .029);
			vec3 vinyl = middle < .317 ? vec3(.90, .95, .012) : vec3(.024, .158, .57);
			float edge = smoothstep(.415, .435, stripe) * (1.0 - smoothstep(.625, .645, stripe));
			vinyl = mix(vec3(.83), vinyl, smoothstep(.002, .009, abs(stripe - .53)));
			ALBEDO = mix(ALBEDO, vinyl * (.85 + .15 * base.g), edge);
			ROUGHNESS = mix(ROUGHNESS, .41, edge);
		}
	}
	if (patrol_wrap) {
		// Body-space vinyl stays registered on both sides, independent of atlas seams.
		vec3 panel = origin + local * span;
		float y = panel.y;
		float z = panel.z;
		vec3 blue = vec3(0.008, 0.079, 0.395);
		vec3 yellow = vec3(0.92, 0.97, 0.024);
		vec3 enamel = vec3(0.89, 0.92, 0.95);
		bool flank = abs(panel.x) > 0.82 && y < 1.015 && abs(z) < 2.19;
		bool bonnet = z < -1.02 && y > 0.91 && x < 0.73;
		bool tail = z > 2.29 && y > 0.43 && y < 0.94;
		vec3 wrap = enamel;
		if (flank) {
			float stripe = y - 0.045 * z;
			if (stripe > 0.385 && stripe < 0.637) {
				wrap = mod(floor((z + 0.83) / 0.54) + floor((stripe - 0.385) / 0.126), 2.0) < 1.0 ? blue : yellow;
			} else if (z > 0.61 || z < -0.91) {
				wrap = stripe > 0.823 ? blue : yellow;
			}
		} else if (bonnet && x > 0.38 && x < 0.62) {
			wrap = blue;
		} else if (tail && y < 0.57) {
			wrap = mod(floor(panel.x * 2.6), 2.0) < 1.0 ? blue : yellow;
		}
		if (flank || bonnet || tail || y > (fitted_suv ? 1.637 : 1.54)) {
			float mask = smoothstep(0.027, 0.10, min(base.r, min(base.g, base.b)));
			ALBEDO = mix(ALBEDO, wrap * clamp(base.g * 1.6 + 0.61, 0.65, 1.0), mask);
			METALLIC *= 1.0 - mask;
		}
	}
	// Projected markings need a stable mip footprint even where neighbouring
	// fragments skip the texture lookup or mirror a section of lettering.
	vec3 dx = dFdx(local);
	vec3 dy = dFdy(local);
	// Return the old printed mount to plain moulded trim behind the raised plate.
	if (white_roadster && local.z < .018 && x < .29) {
		vec3 point = origin + local * span;
		if (point.z < -1.99 && abs(point.x) < .263 && abs(point.y-.393) < .083) {
			ALBEDO = OUTPUT_IS_SRGB ? vec3(.93,.94,.95) : vec3(.848,.87,.89);
			NORMAL_MAP_DEPTH = 0.0;
			METALLIC = 0.0;
			ROUGHNESS = .46;
			NORMAL = normalize(mat3(VIEW_MATRIX * MODEL_MATRIX) * vec3(0.0,0.0,-1.0));
		}
	}
	if (orange_registration && tint.a == 0.0) {
		// The separate rear lamp surrounds leave a narrower opening than the bumper.
		vec3 point = origin + local * span;
		// Follow the wrapped windscreen between the scuttle and roof seals.
		if (point.y > .97 && point.y < 1.36 && point.z < -.18 && point.z > -.83) {
			float width = abs(point.x);
			float bottom = point.y-.984-.048*width*width;
			float top = 1.343-.08*width*width-point.y;
			float side_edge = .628-.24*(point.y-1.0)-width;
			float edge = min(min(bottom,top),side_edge);
			vec3 rgb = OUTPUT_IS_SRGB ? base : sqrt(base);
			float pane = smoothstep(.001,.015,edge)*(1.0-smoothstep(.04,.16,rgb.r-rgb.b));
			pane *= 1.0-smoothstep(.045,.082,abs(point.z+.59-1.12*(point.y-1.14)-.65*width*width));
			if (pane > 0.0) {
				vec3 curve = vec3(1.3*point.x,1.12+.42*(point.y-1.14),-1.0);
				vec3 normal = normalize(mat3(MODEL_MATRIX)*curve);
				vec3 ray = reflect(mat3(INV_VIEW_MATRIX)*-VIEW,normal);
				vec2 uv = vec2(atan(ray.x,-ray.z)/TAU+.5,acos(clamp(ray.y,-1.0,1.0))/PI);
				vec3 sky = textureLod(skyline,uv,0.0).rgb;
				vec3 glass = vec3(.009,.021,.027)+.19*sky/(1.0+sky);
				glass *= (.52+.48*smoothstep(.02,.23,bottom))*(.55+.45*smoothstep(.032,.045,top));
				ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? sqrt(glass) : glass,pane);
				ROUGHNESS = mix(ROUGHNESS,.32,pane);
				METALLIC *= 1.0-pane;
				NORMAL_MAP_DEPTH *= 1.0-pane;
				NORMAL = normalize(mix(NORMAL,mat3(VIEW_MATRIX)*normal,pane));
			}
		}
		bool tail = point.z > 2.05;
		vec2 center = tail ? vec2(.0108, .633) : vec2(.009, .412);
		vec2 delta = point.xy - center;
		if ((tail || point.z < -2.175) && abs(delta.x) < .252 && abs(delta.y) < .061) {
			vec2 scale = vec2(tail ? 1.0 : -1.0, -1.0) / (tail ? vec2(.419,.089) : vec2(.452,.096));
			vec2 uv = delta * scale + .5;
			vec2 slope = scale * span.xy;
			vec3 trim = OUTPUT_IS_SRGB ? vec3(.098, .129, .169) : vec3(.0097, .0152, .0242);
			ALBEDO = any(greaterThan(abs(uv - .5), vec2(.5))) ? trim
					: textureGrad(registration_plate, uv, dx.xy * slope, dy.xy * slope).rgb;
			ROUGHNESS = .40;
			METALLIC = .04;
			NORMAL_MAP_DEPTH = 0.0;
			vec3 outward = vec3(0.0, .1, tail ? 1.0 : -1.0);
			NORMAL = normalize(mat3(VIEW_MATRIX * MODEL_MATRIX) * outward);
		}
	}

	if (medical_van && x > 0.705 && local.y < .48 && local.y > .12) {
		// Side elevation at 100 px/m, measured from road level.
		vec2 p = vec2(480.0,300.0) - (origin.zy + local.zy * span.zy) * 100.0;
		bool handles = (p.x > 248.0 && p.x < 380.0 && abs(p.y-175.0) < 1.7)
				|| (p.x > 477.0 && p.x < 563.0 && abs(p.y-169.0) < 7.0);
		float hardware = handles ? 1.0 - smoothstep(0.10, 0.40, base.r) : 0.0;
		if (side < 0.0) {
			if (p.x > 381.0 && p.x < 478.0 && p.y < 172.0) {
				p.x = 862.0-p.x;
			} else if (p.x > 654.0 && p.x < 719.0 && p.y < 188.0) {
				p.x = 1373.0-p.x;
			}
		}
		vec2 uv_scale = span.zy * -100.0 / vec2(600.0,120.0);
		vec4 mark = textureGrad(service_panel, (p - vec2(160.0,140.0))/vec2(600.0,120.0),
				dx.zy * uv_scale, dy.zy * uv_scale);
		float coverage = mark.a * (1.0-hardware) * (1.0-smoothstep(0.71,0.94,abs(rear_facing)));
		// Blend the edges of the film into the body above and below the stripe.
		float margin = min(smoothstep(150.0,156.0,p.y),1.0-smoothstep(240.0,246.0,p.y));
		coverage *= margin;
		ALBEDO = mix(ALBEDO, mark.rgb, coverage);
		METALLIC *= 1.0-coverage;
		ROUGHNESS = mix(ROUGHNESS, 0.38, coverage);
		NORMAL_MAP_DEPTH *= 1.0-coverage;
	}
	if (pumper && x > 0.65) {
		// Side elevation at 100 px/m. Reverse only the lettering on the far side.
		vec2 p = vec2(480.0,178.0) + (local.zy - vec2(0.5)) * span.zy * vec2(100.0,-100.0);
		if (side > 0.0) {
			if (p.y < 117.0 && p.x > 585.0 && p.x < 810.0) {
				p.x = 1395.0 - p.x;
			} else if (p.x > 285.0 && p.x < 366.0) {
				p.x = 651.0 - p.x;
			} else if (p.x > 783.0 && p.x < 823.0 && p.y > 150.0 && p.y < 210.0) {
				p.x = 1606.0 - p.x;
			}
		}
		vec2 uv_scale = span.zy * vec2(100.0,-100.0) / vec2(768.0,224.0);
		vec4 mark = textureGrad(service_panel, (p - vec2(96.0,64.0))/vec2(768.0,224.0),
				dx.zy * uv_scale, dy.zy * uv_scale);
		mark.a *= 1.0-smoothstep(0.52,0.86,abs(rear_facing));
		ALBEDO = mix(ALBEDO,mark.rgb,mark.a);
		METALLIC *= 1.0-mark.a;
		ROUGHNESS = mix(ROUGHNESS,0.39,mark.a);
		NORMAL_MAP_DEPTH *= 1.0-mark.a;
	}
	if (rally_livery && x > 0.54) {
		// Side elevation centred on the shell bounds, in pixels at 200 px/m.
		vec2 p = vec2(480.0, 150.0) + (vec2(0.5) - local.zy) * span.zy * 200.0;
		if (x > 0.69 && p.y > 110.0 && p.y < 250.0 && p.x > 96.0 && p.x < 817.0) {
			if (side < 0.0 && p.x > 487.0 && p.x < 585.0 && p.y > 134.0 && p.y < 214.0) {
				p.x = 1072.0 - p.x;
			}
			vec2 uv_scale = span.zy * -200.0 / vec2(800.0,512.0);
			vec4 mark = textureGrad(rally_panel, (p + vec2(-80.0,240.0))/vec2(800.0,512.0),
					dx.zy * uv_scale, dy.zy * uv_scale);
			mark.a *= 1.0-smoothstep(0.52,0.83,abs(rear_facing));
			mark.rgb *= vec3(0.88,0.87,0.85);
			ALBEDO = mix(ALBEDO, mark.rgb, mark.a);
			METALLIC *= 1.0-mark.a;
			ROUGHNESS = mix(ROUGHNESS,0.42,mark.a);
			NORMAL_MAP_DEPTH *= 1.0-mark.a;
		} else if (p.y < 124.0 && p.y > 46.0 && p.x > 255.0 && p.x < 549.0) {
			float sill = 110.0 + (p.x-255.0)*0.051;
			float top = max(49.0,max(337.0-0.91*p.x, p.x-450.0));
			float pane = smoothstep(0.0,4.0,min(sill-p.y,p.y-top)) * smoothstep(4.0,9.0,abs(p.x-382.0));
			ALBEDO = mix(ALBEDO,vec3(0.074,0.135,0.183)+base*0.10+vec3(0.055)*(1.0-smoothstep(48.0,108.0,p.y)),pane);
			ROUGHNESS = mix(ROUGHNESS,0.34,pane);
			METALLIC *= 1.0-pane;
			NORMAL_MAP_DEPTH *= 1.0-pane;
		}
	}
	if (blue_coupe) {
		// Blue enamel and plated trim share a high metallic channel in this scan.
		float enamel = smoothstep(0.025, 0.12, base.b - base.r);
		float plated = (1.0 - enamel) * smoothstep(0.72, 0.95, orm.b);
		METALLIC = mix(0.035, 0.76, plated);
		ROUGHNESS = mix(ROUGHNESS, clamp(orm.g, 0.29, 0.43), max(enamel, plated));
		NORMAL_MAP_DEPTH = mix(0.16, 0.075, enamel);
	}
	if (black_coupe) {
		// Keep the gold mouldings reflective without treating black lacquer as metal.
		float gold = smoothstep(0.035, 0.18, base.r - base.b);
		float trim = max(gold, smoothstep(0.38, 0.72, min(base.r, base.b))) * smoothstep(0.3, 0.7, orm.b);
		METALLIC = trim * 0.68;
		SPECULAR = mix(0.22, 0.38, trim);
		ROUGHNESS = mix(clamp(orm.g, 0.42, 0.68), 0.34, trim);
		NORMAL_MAP_DEPTH = 0.075;
		// The scan baked a bright sky into both panes and marked them as chrome.
		bool windshield = local.z > 0.37 && local.z < 0.51;
		bool backlight = local.z > 0.77 && local.z < 0.88;
		if ((windshield || backlight) && local.y > 0.65 && x < 0.76) {
			float facing = windshield ? -rear_facing : rear_facing;
			float pane = smoothstep(0.18, 0.46, facing) * (1.0 - smoothstep(0.63, 0.76, x));
			vec3 glass = vec3(0.012, 0.024, 0.033) + base * 0.085;
			ALBEDO = mix(ALBEDO, OUTPUT_IS_SRGB ? sqrt(glass) : glass, pane);
			METALLIC *= 1.0 - pane;
			SPECULAR = mix(SPECULAR, 0.20, pane);
			ROUGHNESS = mix(ROUGHNESS, 0.38, pane);
		}
	}
	if (white_roadster && x < .795 && local.y > .61 && local.z > .54 && local.z < .913) {
		vec3 p = origin + local * span;
		float gray = OUTPUT_IS_SRGB ? base.r : sqrt(base.r);
		float cloth = (1.0-smoothstep(.29,.50,gray))*smoothstep(.82,.88,p.y);
		if (cloth > 0.0) {
			// The aft deck seam rolls down both rear quarters to the beltline.
			float crown = 1.278 - .08*p.x*p.x + 1.7*(p.y-1.224);
			float fold = mix(crown, .94 + (p.y-.89)*1.02, smoothstep(.40,.55,abs(p.x)));
			float seam = p.z-fold;
			float outer = max(smoothstep(.42,.51,abs(p.x)),smoothstep(1.05,1.14,p.z));
			float bow = min(abs(p.z-.406), abs(p.z-.864));
			float side_fade = smoothstep(1.12,1.21,p.y);
			// Bound window opening, measured on the exterior surface in metres.
			vec2 edge = abs(vec2(p.x,p.y-1.063))-vec2(.338,.038);
			float rim = length(max(edge,0.0))+min(max(edge.x,edge.y),0.0)-.071;
			vec3 pixel = (abs(dx)+abs(dy))*span;
			float aa = max(.001,min(.030,pixel.z+pixel.y));
			float crease = 1.0-smoothstep(.002,.006+aa,abs(seam));
			float piping = 1.0-smoothstep(.001,.005+aa,abs(seam+.01));
			float rod = (1.0-smoothstep(.002,.006+aa,bow))*side_fade;
			float hem = p.z > 1.24 ? 1.0-smoothstep(.002,.006+aa,abs(rim)) : 0.0;
			float binding = p.z > 1.24 ? 1.0-smoothstep(.0,.012,rim) : 0.0;
			float fade = 1.0-smoothstep(.009,.028,aa);
			float dye = .100+.36*gray - .008*outer*smoothstep(-.04,.01,seam);
			dye += fade*((.046*piping-.070*crease)*outer-.032*rod-.062*hem)-.025*binding;
			// Fade the diagonal canvas weave below two pixels per repeat.
			float weave = 1.0-smoothstep(.0008,.0018,pixel.x+pixel.y+pixel.z);
			if (weave > 0.0) {
				dye += .015*weave*cos((p.x+p.y+p.z)*TAU/.0036);
			}
			vec3 canvas = vec3(.89,.94,1.0)*max(.036,dye);
			ALBEDO = mix(ALBEDO, OUTPUT_IS_SRGB ? canvas : canvas*canvas, cloth);
			NORMAL_MAP_DEPTH *= 1.0-.82*cloth;
			ROUGHNESS = mix(ROUGHNESS, .88-.26*binding, cloth);
			SPECULAR = mix(SPECULAR, .16, cloth);
			METALLIC *= 1.0-cloth;
		}
	}

	if (tourer && local.y > 0.62 && local.z > 0.32 && local.z < 0.91) {
		// Isolate neutral baked sky inside the black seals.
		float y = local.y;
		float z = local.z;
		bool front = z < .51 && x < .776 - .71 * (y-.64);
		bool rear = z > .71 && x < .673 - .43 * (y-.71);
		bool flank = !front && !rear && x > .766 - .74 * (y-.62) && z > .405 && z < .79;
		float edge = front ? min(z - (.329+.054*x*x), .47+.044*x*x-z)
				: rear ? min(z - (.742-.014*x*x), .899-.052*x*x-.14*pow(max(x-.49,0.0),2.0)-z)
				: min(y - (.636+.15*(z-.48)), .942-y);
		vec3 rgb = OUTPUT_IS_SRGB ? base : sqrt(base);
		float pane = smoothstep(.12, .29, rgb.g) * (1.0-smoothstep(.04,.14,abs(rgb.r-rgb.g)));
		pane *= smoothstep(-.002,.001,edge);
		if ((front || rear || flank) && pane > 0.0) {
			vec3 plane = front ? vec3(.34*side, 1.94,-1.0)
					: rear ? vec3(.24*side, 2.45, 1.0) : vec3(sign(side), .55, (z-.59)*1.3);
			vec3 normal = normalize(mat3(MODEL_MATRIX) * plane);
			vec3 ray = reflect(mat3(INV_VIEW_MATRIX) * -VIEW, normal);
			vec2 uv = vec2(atan(ray.x, -ray.z) / TAU + 0.5, acos(clamp(ray.y, -1.0, 1.0)) / PI);
			vec3 sky = textureLod(skyline, uv, 0.0).rgb;
			vec3 glass = vec3(.005,.017,.024) + sky/(1.0+sky)*.11 + .019*rgb.g*rgb.g;
			glass *= .41 + .62*smoothstep(.68,.92,y);
			if (rear) {
				// Fade the heating filaments before they alias.
				float line = abs(fract((y-.7+.026*x*x)*52.)-.5);
				float coverage = 1.0-smoothstep(.08,.38,52.*(abs(dx.y)+abs(dy.y)));
				glass += vec3(.024,.014,.006) * (1.0-smoothstep(.018,.1,line)) * coverage;
			}
			if (!flank) glass *= .20+.80*smoothstep(.002,.006,edge);
			ALBEDO = mix(ALBEDO, OUTPUT_IS_SRGB ? sqrt(glass) : glass, pane);
			NORMAL = normalize(mix(NORMAL, mat3(VIEW_MATRIX) * normal, pane));
			ROUGHNESS = mix(ROUGHNESS, .38, pane);
			SPECULAR = mix(SPECULAR, .085, pane);
			METALLIC *= 1.0-pane;
			NORMAL_MAP_DEPTH *= 1.0-pane;
		}
	}

	if (glazed_loader) {
		vec3 cab = origin + local * span;
		float width = abs(cab.x);
		if (width < .79 && cab.z < -3.92 && cab.y > 1.21 && cab.y < 1.68) {
			// Horizontal grille slats follow the shallow bow of the truck nose.
			vec2 edge = abs(cab.xy - vec2(.015,1.437)) - vec2(.71,.151);
			float rim = length(max(edge,vec2(0.0)));
			float row = fract((cab.y-1.437)/.061);
			float rib = smoothstep(.18,.35,row)*(1.0-smoothstep(.55,.78,row));
			float brace = 1.0-smoothstep(.008,.015,abs(abs(cab.x-.015)-.38));
			float paint_weight = 1.0-smoothstep(.039,.052,rim);
			float value = .009+.025*max(rib,brace)+.028*rib*smoothstep(.39,.55,row);
			ALBEDO = mix(ALBEDO,vec3(OUTPUT_IS_SRGB ? sqrt(value) : value),paint_weight);
			ROUGHNESS = mix(ROUGHNESS,.54,paint_weight);
			NORMAL_MAP_DEPTH *= 1.0-paint_weight;
			vec3 outward = vec3(.12*cab.x,.24*rib,-1.0);
			NORMAL = normalize(mix(NORMAL,mat3(VIEW_MATRIX * MODEL_MATRIX)*outward,paint_weight));
		}
		if (width < 1.08 && cab.z < -3.88 && cab.y > 1.79 && cab.y < 2.0) {
			// A pressed scuttle below the two parked blades.
			float lip = 1.925 + .012 * width * width;
			float band = smoothstep(lip-.005,lip+.005,cab.y);
			float weight = smoothstep(1.79,1.825,cab.y)*(1.0-smoothstep(1.0,1.08,width));
			vec3 scuttle = mix(vec3(.115,.44,.085),vec3(.024,.031,.033),band);
			ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? sqrt(scuttle) : scuttle,weight);
			ROUGHNESS = mix(ROUGHNESS,.43+.19*band,weight);
			NORMAL_MAP_DEPTH *= 1.0-weight;
			vec3 outward = vec3(.11*cab.x,.30*band,-1.0);
			NORMAL = normalize(mix(NORMAL,mat3(VIEW_MATRIX * MODEL_MATRIX)*outward,weight));
		}
		if (width < 1.09 && cab.z < -3.79 && cab.y > 2.72) {
			float shade = 1.0-smoothstep(2.879,2.89,cab.y+.022*width*width);
			shade *= 1.0-smoothstep(1.02,1.09,width);
			float marker = 1.0-smoothstep(.011,.016,length(max(abs(vec2(width-.89,cab.y-2.794))-vec2(.064,.009),vec2(0.0))));
			vec3 visor = mix(vec3(.029,.033,.043),vec3(.78,.8,.82),marker);
			ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? sqrt(visor) : visor,shade);
			ROUGHNESS = mix(ROUGHNESS,.36,shade);
			NORMAL_MAP_DEPTH *= 1.0-shade;
			vec3 outward = vec3(.11*cab.x,.19,-1.0);
			NORMAL = normalize(mix(NORMAL,mat3(VIEW_MATRIX * MODEL_MATRIX)*outward,shade));
		}
	}
	if (two_door && local.z < .09 && x < .46) {
		// Ten horizontal radiator slats over five recessed supports.
		vec2 grille = (origin.xy + local.xy * span.xy - vec2(.003,.730)) / vec2(.895,.269);
		float edge = max(abs(grille.x),abs(grille.y));
		if (edge < .50) {
			float pitch = (abs(dx.y)+abs(dy.y))*span.y*11.0/.269;
			float row = fract((grille.y+.5)*11.0+.5);
			float rib = 1.0-smoothstep(.04,.10+.45*pitch,abs(row-.5));
			rib = mix(rib,.138,smoothstep(.10,.52,pitch));
			float brace = 1.0-smoothstep(.012,.036,abs(fract(grille.x*6.0+.5)-.5));
			float rim = smoothstep(.482,.498,edge);
			vec3 dark = vec3(.047,.054,.062) + .043*brace + .19*rib + .24*rim;
			ALBEDO = OUTPUT_IS_SRGB ? dark : dark*dark;
			NORMAL = normalize(mat3(VIEW_MATRIX * MODEL_MATRIX) * vec3(0.0,.085,-1.0));
			NORMAL_MAP_DEPTH = 0.0;
			METALLIC = .38*rim;
			ROUGHNESS = .57 - .14*rib - .24*rim;
		}
	}
	if (two_door && x > .74 && local.y < .64) {
		// The long chrome moulding follows the gentle fall of the wings.
		vec3 point = origin + local * span;
		float y = point.y;
		float z = point.z;
		float strip = y - (.846 - .011*(z-.23)*(z-.23) + .002*z + .010*max(z-.65,0.0));
		float flank = smoothstep(.760,.849,abs(point.x)) * (1.0-smoothstep(.35,.68,abs(rear_facing)));
		vec3 rgb = OUTPUT_IS_SRGB ? base : sqrt(base);
		float orange = smoothstep(.08,.23,rgb.r-rgb.b) * smoothstep(.72,.969,rgb.r);
		float width = max(.001, abs(dx.y)+abs(dy.y)) * span.y;
		float trim = (1.0-smoothstep(.008, .008+width,abs(strip))) * smoothstep(-2.01,-1.98,z) * (1.0-smoothstep(2.222,2.24,z));
		float seam = min(abs(z-.492),abs(z+.676));
		float mask = flank * max(orange,trim);
		if (mask > 0.0 && y > .272 && y < 1.01 && z > -2.05 && z < 2.26) {
			float border = smoothstep(.28,.39,y) * (1.0-smoothstep(.918,1.01,y));
			float coverage = max(trim,border*orange*.76);
			vec3 enamel = vec3(.97,.64,.26) * (.79 + .19*rgb.r + .05*smoothstep(.52,.85,y));
			vec3 chrome = mix(vec3(.18,.16,.13),vec3(.94,.95,.98),smoothstep(-.008,.001,strip));
			chrome *= 1.0-.38*smoothstep(.002,.009,strip);
			vec3 colour = mix(enamel,chrome,trim*smoothstep(.003,.011,seam));
			ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? colour : colour*colour,coverage*flank);
			vec3 normal = normalize(mat3(VIEW_MATRIX * MODEL_MATRIX) * vec3(sign(side),.056+.54*(y-.66),-.043*z));
			NORMAL = normalize(mix(NORMAL,normal,coverage*flank*.87));
			NORMAL_MAP_DEPTH *= 1.0-coverage*flank;
			ROUGHNESS = mix(ROUGHNESS,mix(.32,.23,trim),coverage*flank);
			METALLIC = mix(METALLIC,trim*.32,coverage*flank);
		}
	}

	if (conversion_van) {
		vec3 body = origin + local * span;
		float across = abs(body.x);
		// The rear doors meet between the wiper and the latch. Follow the
		// sloped glass up to the drip rail and soften the split at distance.
		bool split = body.z > 2.34 && across < .18 && body.y > .747 && body.y < 2.044;
		float post = 0.0;
		if (split) {
			float pixel = clamp((abs(dx.x) + abs(dy.x))*span.x, .001, .026);
			float corner = max(abs(body.y-1.727)-.252,0.0);
			float border = length(vec2(max(.147-across,0.0),corner)) - .058;
			float window = 1.0-smoothstep(.306,.326,abs(body.y-1.727));
			post = smoothstep(-pixel,pixel,border)*window;
			float rubber = 1.0-smoothstep(.013-pixel,.013+pixel,border);
			float gap = 1.0-smoothstep(.003-pixel,.003+pixel,across);
			vec3 ivory = OUTPUT_IS_SRGB ? vec3(.79,.755,.675) : vec3(.587,.53,.413);
			vec3 seal = OUTPUT_IS_SRGB ? vec3(.086,.08,.07) : vec3(.008,.007,.006);
			ALBEDO = mix(mix(ALBEDO,mix(ivory,seal,rubber),post),seal,gap);
			METALLIC *= 1.0-max(post,gap);
			ROUGHNESS = mix(ROUGHNESS,mix(.32,.68,rubber),post);
			vec3 bevel = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(0.0,.22,1.0));
			NORMAL = normalize(mix(NORMAL,bevel,post*.93));
			NORMAL_MAP_DEPTH *= 1.0-post;
		}
		if (body.z > 2.58 && body.y > .40 && body.y < .69) {
			// A pressed chrome strip with a rounded upper lip and lower return.
			float face = smoothstep(2.58,2.63,body.z)*(1.0-smoothstep(.88,1.0,across));
			face *= smoothstep(.16,.27,across);
			float slope = smoothstep(.56,.675,body.y)-smoothstep(.0,.11,.532-body.y);
			vec3 strip = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(0.0,slope,1.0));
			NORMAL = normalize(mix(NORMAL,strip,face*.96));
			METALLIC = mix(METALLIC,.46,face);
			ROUGHNESS = mix(ROUGHNESS,.29,face);
			NORMAL_MAP_DEPTH *= 1.0-face;
		}
		// Isolate neutral glazing from the brown stripe and cream door panels.
		bool doors = local.z > 0.94 && x < 0.56 && local.y > 0.57 && local.y < 0.91;
		bool sides = x > 0.72 && local.z > 0.31 && local.z < 0.87 && local.y > 0.40 && local.y < 0.91;
		float brightness = OUTPUT_IS_SRGB ? base.r : sqrt(base.r);
		float pane = (1.0 - smoothstep(0.50, 0.63, brightness)) * smoothstep(0.06, 0.16, brightness);
		pane *= 1.0 - smoothstep(0.028, 0.085, abs(base.r - base.b));
		pane *= 1.0-post;
		if ((doors || sides) && pane > 0.0) {
			// Use the panel planes so ripples in the scanned mesh do not bend the horizon.
			vec3 plane = doors ? vec3(0.0, 0.13, 1.0) : vec3(sign(side), 0.10, 0.0);
			vec3 normal = normalize(mat3(MODEL_MATRIX) * plane);
			vec3 ray = reflect(mat3(INV_VIEW_MATRIX) * -VIEW, normal);
			NORMAL = normalize(mix(NORMAL, mat3(VIEW_MATRIX) * normal, pane));
			vec2 uv = vec2(atan(ray.x, -ray.z) / TAU + 0.5, acos(clamp(ray.y, -1.0, 1.0)) / PI);
			vec3 sky = textureLod(skyline, uv, 0.0).rgb;
			vec3 glass = vec3(0.014, 0.026, 0.035) + sky / (1.0 + sky) * 0.24;
			glass = OUTPUT_IS_SRGB ? sqrt(glass) : glass;
			ALBEDO = mix(ALBEDO, glass, pane);
			ROUGHNESS = mix(ROUGHNESS, 0.19, pane);
			METALLIC *= 1.0 - pane;
			NORMAL_MAP_DEPTH *= 1.0 - pane;
		}
	}
	if (classic_enamel) {
		// The coupe's scan encodes both glazing and plating as metal.
		// Preserve the two paint colours and recover the washed-out side spear.
		float yellow = smoothstep(0.06, 0.25, base.r-base.b);
		float enamel = smoothstep(0.32, 0.75, base.g);
		float glass = smoothstep(0.60, 0.68, local.y) * smoothstep(0.19, 0.37, orm.b)
				* (1.0-smoothstep(0.54, 0.78, orm.b));
		float spear = step(0.83, x) * step(0.09, local.z) * step(local.z, 0.605)
				* step(0.375, local.y) * step(local.y, 0.46) * (1.0-yellow);
		float chrome = max(spear, smoothstep(0.22, 0.80, orm.b)) * (1.0-glass);
		vec3 enamel_tint = mix(vec3(0.72,0.72,0.71),vec3(0.84,0.81,0.69),yellow);
		ALBEDO = base * mix(vec3(0.88),enamel_tint,enamel);
		ALBEDO = mix(ALBEDO,base*vec3(0.82,0.85,0.90),chrome);
		ALBEDO = mix(ALBEDO,base*vec3(0.36,0.43,0.50),glass);
		METALLIC = chrome * 0.51;
		ROUGHNESS = mix(0.51,0.32,enamel) - 0.11*chrome - 0.09*glass;
		NORMAL_MAP_DEPTH = 0.07;
	}
	if (local.z > rear_depth) {
		// Project the competition panel onto the existing wing support.
		if (rally_livery && rear_facing > 0.3 && local.z > 0.94 && local.y > 0.62 && local.y < 0.88 && abs(side) < 0.65) {
			vec2 uv_scale = vec2(1.0, -600.0/512.0);
			vec4 mark = textureGrad(rally_panel, vec2(local.x, (1.0-local.y)*600.0/512.0),
					dx.xy * uv_scale, dy.xy * uv_scale);
			ALBEDO = mix(ALBEDO, mark.rgb, mark.a);
			ROUGHNESS = mix(ROUGHNESS, 0.39, mark.a);
			NORMAL_MAP_DEPTH *= 1.0-mark.a;
		}
		vec2 rear = vec2(abs(side-rear_offset),local.y);
		if (pickup_lamps && inside_lens(rear,rear_glass)) {
			vec2 lens = (rear-rear_glass.xy)/rear_glass.zw;
			// The pickup has a separate white strip below each tall red lens.
			if (lens.y < -0.81) {
				EMISSION = vec3(lamps.y);
			} else if (lens.y > 0.56 && lamps.z*side > 0.0) {
				EMISSION = vec3(2.5,0.83,0.02);
			} else if (lens.y > -0.74) {
				EMISSION = vec3(1.0,0.025,0.01)*lamps.x;
			}
		} else if (!pickup_lamps) {
			bool brake = inside_lens(rear,rear_glass);
			float brake_energy = lamps.x;
			bool indicator = inside_lens(rear,rear_indicator);
			bool reverse = inside_lens(rear,rear_reverse);
			if (golf_cart) {
				// The right lens is lower. The separate bumper reflectors stay passive.
				rear.y += side > 0.0 ? .004 : -.004;
				indicator = length((rear - rear_indicator.xy) / rear_indicator.zw) < 1.0;
				reverse = length((rear - rear_reverse.xy) / rear_reverse.zw) < 1.0;
				brake = length((rear - rear_glass.xy) / rear_glass.zw) < 1.0;
				if (reverse) {
					ALBEDO = vec3(.52, .55, .57);
				} else if (indicator) {
					ALBEDO = vec3(.56, .125, .015);
				}
			}
			if (classic_enamel) {
				// The coupe has domed stop lenses and two smaller apertures below.
				// Leave room for braking to brighten both lenses at night.
				if (lamps.x < 1.0) { brake_energy *= 0.40; }
				brake = length((rear - rear_glass.xy) / rear_glass.zw) < 1.0;
				indicator = length((rear - rear_indicator.xy) / rear_indicator.zw) < 1.0;
				reverse = length((rear - rear_reverse.xy) / rear_reverse.zw) < 1.0;
			}
			if (supercar_lamps && abs(rear.y - rear_glass.y) < 0.05) {
				// Three mirrored light guides per side, rising toward the centre.
				vec2 cell = (rear - rear_glass.xy) * vec2(400.0,600.0);
				float index = clamp(round((cell.x + 5.0) / 37.0), -1.0, 1.0);
				cell.x += 5.0 - 37.0 * index;
				cell.y += 0.18 * cell.x + 6.5 * index;
				float stem = max(abs(cell.y)-2.6,abs(cell.x-5.0)-11.0);
				float fork = max(abs(cell.x+5.0+abs(cell.y)*0.66)-2.8,abs(cell.y)-15.0);
				float guide = 1.0 - smoothstep(-1.0,1.0,min(stem,fork));
				brake = false;
				if (guide > 0.0) {
					ALBEDO = mix(ALBEDO,vec3(0.54,0.008,0.012),guide);
					EMISSION = vec3(1.0,0.012,0.008)*lamps.x*guide;
				}
			}
			if (response_suv) {
				// Follow the tapered red light guides up the rear pillars.
				vec3 p = origin + local * span;
				float guide = abs(p.x) - (.733 - .318 * (p.y - 1.17));
				bool red_lens = base.r > 1.7 * max(base.g,base.b);
				brake = brake || (red_lens && p.y > 1.12 && p.y < 1.59 && abs(guide) < .034);
				brake = brake || (lamps.x > 2.0 && red_lens && abs(p.x) < .18 && abs(p.y-1.645) < .026);
			}
			if (striped_fastback) {
				// Three vertical red cells per side with a separate lower reversing pod.
				float column = abs(rear.x - rear_glass.x);
				brake = brake && abs(column-0.05) < 0.026;
				reverse = length((rear-rear_reverse.xy)/rear_reverse.zw) < 1.0;
			}
			if (round_tail_pair) {
				brake = length((rear - rear_glass.xy) / rear_glass.zw) < 1.0;
				indicator = length((rear - rear_indicator.xy) / rear_indicator.zw) < 1.0;
				brake = brake || indicator;
			}
			// Keep the original wraparound lenses on the quarter panels.
			if (sedan_lamps && rear_facing < 0.55) {
				brake = false;
				reverse = false;
				indicator = false;
			} else if (sedan_lamps && inside_lens(rear,rear_frame)) {
				// The clear reversing lens sits above the middle red cell.
				vec2 p = (rear - rear_frame.xy) * vec2(400.0,600.0);
				float seam = min(abs(p.x+38.0),abs(p.x-14.0));
				float edge = min(min(98.0-abs(p.x),39.0-abs(p.y)),min(seam,abs(p.y)));
				float lens = smoothstep(0.5,2.4,edge);
				vec3 colour = indicator ? vec3(0.78,0.19,0.007) : (reverse ? vec3(0.57,0.58,0.56) : vec3(0.42,0.006,0.012));
				float rib = 0.94 + 0.06*cos(p.x*1.35);
				ALBEDO = mix(vec3(0.018),colour*rib,lens);
				METALLIC = 0.0;
				ROUGHNESS = mix(0.48,0.27,lens);
				NORMAL_MAP_DEPTH = 0.0;
				brake = brake && lens > 0.5;
			} else if (inside_lens(rear,rear_frame) && (!rally_livery || rear_facing > 0.3)) {
				ALBEDO = vec3(0.035);
				if (brake) {
					ALBEDO = vec3(0.40,0.008,0.006);
				} else if (indicator) {
					ALBEDO = vec3(0.64,0.16,0.01);
				} else if (reverse) {
					ALBEDO = vec3(0.42);
				}
				if (rally_livery && (brake || indicator || reverse)) {
					float rib = 0.91 + 0.09*cos(rear.x*490.0);
					ALBEDO *= rib;
					NORMAL_MAP_DEPTH = 0.0;
				}
				ROUGHNESS = 0.29;
			}
			if (indicator && lamps.z*side > 0.0) {
				EMISSION = vec3(2.5,0.83,0.02);
			} else if (reverse && lamps.y > 0.0) {
				EMISSION = vec3(lamps.y);
			} else if (brake) {
				EMISSION = vec3(1.0,0.025,0.01)*brake_energy;
			}
		}
	}
	if (pickup_lamps && local.z < 0.145) {
		// The grille and tailgate are offset in opposite directions on this shell.
		vec2 front = vec2(abs(side-front_offset),local.y)-headlamps.xy;
		if (pickup_trim) {
			vec3 point = origin + local * span;
			float across = abs(point.x-.145);
			vec2 pixel = clamp((abs(dx.xy)+abs(dy.xy))*span.xy,vec2(.001),vec2(.03));
			if (point.z < -2.04 && across < .829 && point.y > 2.295 && point.y < 2.79) {
				// A gold surround and eight columns of louvres on the inset radiator.
				vec2 pitch = vec2(.196,.10);
				vec2 cell = (fract((point.xy-vec2(.145,2.54))/pitch+.5)-.5)*pitch;
				vec2 bars = 1.0-smoothstep(vec2(.012)-pixel,vec2(.012)+pixel,abs(cell));
				float rim = max(across-.783,abs(point.y-2.54)-.20);
				float gold = max(max(bars.x,bars.y),smoothstep(.0,.005,rim));
				vec3 brass = OUTPUT_IS_SRGB ? vec3(.96,.67,.19) : vec3(.91,.41,.035);
				vec3 black = OUTPUT_IS_SRGB ? vec3(.065,.073,.085) : vec3(.006,.007,.009);
				float fillet = 1.0-smoothstep(.001,.010,abs(rim-.014));
				float highlight = clamp(cell.y*46.0,-.4,.4)*bars.y;
				ALBEDO = mix(black,brass*(.94+fillet*.28+highlight),gold);
				METALLIC = mix(.10,.45,gold);
				ROUGHNESS = mix(.65,.29,gold);
				NORMAL_MAP_DEPTH = .0;
				vec2 bevel = bars * cell * vec2(54.0,61.0);
				bevel *= 1.0-smoothstep(vec2(.004),vec2(.017),pixel);
				NORMAL = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(bevel,-1.0));
			}
			if (point.z < -2.184 && point.y > 2.018 && point.y < 2.324) {
				vec2 delta = point.xy-vec2(.145,2.183);
				float rubber = 1.0-smoothstep(.024-pixel.y,.024+pixel.y,abs(delta.y+.017));
				vec3 chrome = OUTPUT_IS_SRGB ? vec3(.84,.86,.89) : vec3(.67,.71,.76);
				float lip = smoothstep(.02,.085,delta.y)-smoothstep(.078,.132,delta.y);
				ALBEDO = mix(chrome*(.91+.28*lip),vec3(.048),rubber);
				METALLIC = .43*(1.0-rubber);
				ROUGHNESS = mix(.24,.69,rubber);
				NORMAL_MAP_DEPTH = .0;
				float pitch = smoothstep(.042,.132,delta.y)-smoothstep(.05,.143,-delta.y);
				vec3 strip = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(0.0,pitch,-1.0));
				NORMAL = normalize(mix(strip,NORMAL,smoothstep(.87,1.05,across)));
				// Project the plate onto a plane across the recessed centre of the bumper.
				vec3 eye = VIEW * mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
				delta += eye.xy * ((point.z+2.39)/max(.2,-eye.z));
				if (eye.z < -.2 && abs(delta.x) < .26 && abs(delta.y) < .055) {
					vec2 scale = vec2(-1.0/.52,-1.0/.11);
					ALBEDO = textureGrad(registration_plate, .5+delta*scale,
							dx.xy*span.xy*scale,dy.xy*span.xy*scale).rgb;
					METALLIC = .04;
					ROUGHNESS = .47;
				}
			}
		}
		vec2 uv = front / headlamps.zw;
		vec2 corner = max(abs(uv)-vec2(0.76),vec2(0.0));
		float edge = length(corner);
		if (edge < 0.36) {
			float glass = 1.0-smoothstep(0.18,0.23,edge);
			float rib = 0.04*cos(uv.x*31.4);
			ALBEDO = mix(vec3(0.05),vec3(0.43,0.5,0.57)*(1.0-0.32*uv.y*uv.y+rib),glass);
			ROUGHNESS = 0.24;
			float focus = max(0.0, 1.0-dot(uv,uv));
			EMISSION = vec3(1.0,0.93,0.78)*front_beam*glass*(0.10+rib+0.5*focus*focus);
		}
		if (abs(front.x)<0.041 && abs(front.y+0.060)<0.006) {
			ALBEDO = vec3(0.85,0.28,0.015);
			if (lamps.z*side > 0.0) {
				EMISSION = vec3(2.5,0.83,0.02);
			}
		}
	} else if (blue_coupe && local.z < .07) {
		// Round sealed beams sit above rectangular combination lamps in the bumper.
		vec2 face = vec2(x,local.y);
		vec2 optic = (face-headlamps.xy)/headlamps.zw;
		vec2 marker = (face-front_glass-vec2(.006*sign(side),0.0))/vec2(.060,.028);
		vec2 pixel = (abs(dx.xy)+abs(dy.xy))*vec2(2.0,1.0);
		float radius = length(optic);
		if (abs(local.y-headlamps.y) < .068 && x < .924) {
			// Narrow horizontal slats with bright upper and lower rails.
			vec2 pitch = vec2(.059,.0135);
			vec2 cell = abs(fract((face-vec2(0.0,headlamps.y))/pitch)-.5)*pitch;
			vec2 bars = 1.0-smoothstep(vec2(.0013)-pixel*.5,vec2(.0013)+pixel*.5,cell);
			bars = mix(bars,vec2(.0026)/pitch,smoothstep(.35*pitch,pitch,pixel));
			float grille = .042+max(.16*bars.x,.28*bars.y);
			float rail = smoothstep(.050,.057,abs(local.y-headlamps.y));
			vec2 housing = max(abs(optic)-vec2(.75,.77),vec2(0.0));
			float surround = smoothstep(.40,.47,length(housing));
			vec3 trim = vec3(mix(.055,mix(grille,.79,rail),surround));
			ALBEDO = OUTPUT_IS_SRGB ? trim : trim*trim;
			METALLIC = mix(.13,.5,rail);
			ROUGHNESS = mix(.5,.3,rail);
			NORMAL_MAP_DEPTH = 0.0;
			NORMAL = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(.18*sign(side),.1,-1.0));
		}
		if (radius < 1.12) {
			float aa = clamp(max(pixel.x/headlamps.z,pixel.y/headlamps.w),.018,.16);
			float glass = 1.0-smoothstep(.90-aa,.90+aa,radius);
			float ring = 1.0-smoothstep(.034,.034+aa,abs(radius-.99));
			float ribs = cos(45.0*optic.x)*(1.0-smoothstep(.03,.085,aa));
			float focus = max(0.0,1.0-radius*radius);
			float band = 1.0-smoothstep(.025,.07+aa,abs(abs(optic.y)-.23));
			float bowl = 1.0-smoothstep(.23,.36,radius);
			float lens = .62+.12*focus-.21*optic.y+.08*ribs+.21*band-.31*bowl;
			lens += .53*(1.0-smoothstep(.04,.19+aa,radius));
			vec3 silver = vec3(.08)+ring*vec3(1.05,1.08,1.12);
			vec3 paint_lens = mix(silver,vec3(.91,.97,1.0)*lens,glass);
			ALBEDO = OUTPUT_IS_SRGB ? paint_lens : paint_lens*paint_lens;
			vec3 dome = vec3(sign(side)*optic.x,optic.y,-4.0);
			NORMAL = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*dome);
			METALLIC = ring*.38;
			ROUGHNESS = .25;
			NORMAL_MAP_DEPTH = 0.0;
			EMISSION = vec3(1.0,.90,.72)*front_beam*glass*(.09+.36*focus*focus+.038*ribs);
		} else if (max(abs(marker.x),abs(marker.y)) < 1.25) {
			vec2 edge = abs(marker)-vec2(.82,.74);
			float dist = length(max(edge,vec2(0.0)))+min(max(edge.x,edge.y),0.0)-.21;
			float aa = clamp(max(pixel.x/.060,pixel.y/.028),.025,.18);
			float glass = 1.0-smoothstep(-aa,aa,dist);
			float ribs = cos(35.0*marker.x)*(1.0-smoothstep(.035,.10,aa));
			float focus = max(0.0,1.0-dot(marker,marker));
			vec3 fluted = vec3(1.0,.51,.08)*(.91+.25*focus+.10*ribs);
			ALBEDO = mix(vec3(.045),OUTPUT_IS_SRGB ? fluted : fluted*fluted,glass);
			ROUGHNESS = .31;
			METALLIC = .04;
			NORMAL_MAP_DEPTH = 0.0;
			if (lamps.z*side > 0.0) {
				EMISSION = vec3(2.6,.67,.012)*glass*(.5+.5*focus+.1*ribs);
			}
		}
	} else if (orange_registration && local.z < .15) {
		// The lamp bottoms and bonnet define the taper of the grille.
		vec3 p = origin + local * span;
		float across = abs(p.x);
		if (p.z < -1.86 && across < .71 && p.y > .524 && p.y < .684) {
			float h = (p.y-.604)/.08;
			float pixel = clamp(max((abs(dx.x)+abs(dy.x))*span.x,(abs(dx.y)+abs(dy.y))*span.y),.001,.025);
			float border = .284+.020*h;
			vec3 rgb = vec3(.05);
			float metal = .04;
			if (across < border) {
				// Three narrow side vents frame the divided centre intake.
				float inset = border-across;
				float rail = min(inset, .08*(1.0-abs(h)));
				float vents = abs(fract((inset-.008)/.029)-.5)*.029;
				float slot = smoothstep(.001,.004, .0145-vents);
				float centre = smoothstep(.094,.102,inset);
				float seam = min(abs(inset-.098),abs(h-.18)*.08);
				vec2 cell = abs(fract((p.xy-vec2(0.0,.62))/vec2(.035,.015))-.5);
				float grid = 1.0-smoothstep(.0,.15,.5-max(cell.x,cell.y));
				float shadow = .047+.16*grid*(1.0-smoothstep(.002,.009,pixel));
				float chrome = mix(1.0-slot,0.0,centre);
				chrome = max(chrome,1.0-smoothstep(.004,.004+pixel,rail));
				if (inset > .094) {
					chrome = max(chrome,1.0-smoothstep(.004,.004+pixel,seam));
				}
				rgb = mix(vec3(h > .18 && inset > .10 ? shadow : .04),vec3(1.04,1.06,1.09),chrome);
				metal = .28*chrome;
			} else if (across < .602) {
				float edge = min(min(across-border,.602-across),.08*(1.0-abs(h)));
				float glass = smoothstep(.006,.006+pixel,edge);
				vec2 uv = vec2((across-.466)/.122,h);
				float ribs = cos(uv.x*55.0)*(1.0-smoothstep(.003,.009,pixel));
				float reflector = max(0.0,1.0-dot(uv,uv));
				float band = 1.0-smoothstep(.04,.18,abs(abs(h)-.45));
				float frame = 1.0-smoothstep(.017,.017+pixel,abs(edge-.019));
				float shine = .59-.11*h+.09*ribs+.16*band+.24*reflector+.20*frame;
				rgb = mix(rgb,vec3(.92,.97,1.0)*shine,glass);
				EMISSION = vec3(1.0,.94,.82)*front_beam*glass*(.10+.47*reflector*reflector+.035*ribs);
			} else {
				// The amber upper lens wraps around the wing above a clear lower lens.
				float edge = min(min(across-.602, -1.86-p.z),.08*(1.0-abs(h)));
				float glass = smoothstep(.005,.005+pixel,min(edge,abs(h)*.08));
				float ribs = .075*cos(h*40.0)*(1.0-smoothstep(.003,.009,pixel));
				vec3 lens = h > 0.0 ? vec3(.98,.55,.09) : vec3(.77,.80,.83);
				rgb = mix(rgb,lens*(.94+ribs),glass);
				if (lamps.z*side > 0.0 && h > 0.0) {
					EMISSION = vec3(2.6,.76,.018)*glass*(.92+ribs);
				}
			}
			ALBEDO = OUTPUT_IS_SRGB ? rgb : rgb*rgb;
			METALLIC = metal;
			ROUGHNESS = .28;
			NORMAL_MAP_DEPTH = 0.0;
			float corner = smoothstep(.59,.71,across);
			NORMAL = normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(sign(side)*(.18+corner*1.6),.08*h,-1.0));
		}
	} else if (!pickup_lamps && !blue_coupe && !pumper && !roadside && local.z < 0.4) {
		float lateral = abs(side-front_offset);
		if (front_beam > 0.0 && local.z > beam_depth.x && local.z < beam_depth.y) {
			float dx = abs(lateral-headlamps.x);
			// The stainless coupe's inner units are high-beam only.
			if (second_pair > 0.0 && (!stainless || front_beam > 3.0)) {
				dx = min(dx,abs(lateral-second_pair));
			}
			vec2 uv = vec2(dx,local.y-headlamps.y)/headlamps.zw;
			if (golf_cart) {
				uv.y -= .35*(lateral-headlamps.x)/headlamps.z;
			}
			float focus = max(0.0,1.0-dot(uv,uv));
			if (striped_fastback) {
				vec2 lower = (vec2(lateral,local.y)-vec2(.105,.273))/vec2(.071,.064);
				focus = max(focus,1.0-dot(lower,lower));
			}
			EMISSION = vec3(1.0,0.94,0.84)*front_beam*focus*(0.24+0.46*focus);
		}
		if (lamps.z*side > 0.0 && local.z > signal_depth.x && local.z < signal_depth.y) {
			vec2 signal_uv = (vec2(lateral,local.y)-front_glass)/vec2(0.039,striped_fastback ? .028 : .011);
			if (golf_cart) {
				signal_uv *= vec2(.79,.74);
			}
			float radius_sq = dot(signal_uv,signal_uv);
			if (radius_sq < 1.0) {
				float coverage = 1.0 - smoothstep(.52,1.0,radius_sq);
				vec3 amber = vec3(3.0,1.0,.02);
				if (golf_cart) {
					// The clear outer lens sits next to the dipped projector.
					ALBEDO *= 1.0 - .88 * coverage;
					amber = vec3(2.4,.42,.004);
				}
				EMISSION = mix(EMISSION,amber*(1.0-.4*radius_sq),coverage);
			}
		}
	}
	bool flash = lamps.w == 2.0 || side*lamps.w > 0.0;
	if (roadside) {
		// Side drawing at 125 units per metre, packed between the two end panels.
		vec3 body = origin + local * span;
		vec2 elevation = vec2(480.0,210.0) + (local.zy - .5) * span.zy * vec2(125.0,-125.0);
		if (abs(body.x) > 1.055 && elevation.y > 112.0 && elevation.y < 282.0) {
			vec2 uv = (vec2(4.0,136.0) + elevation * .62) / 560.0;
			vec2 scale = span.zy * vec2(77.5,-77.5) / 560.0;
			vec4 mark = textureGrad(service_panel, uv, dx.zy * scale, dy.zy * scale);
			// Keep the recessed black handle and the gaps between locker rails.
			float tone = max(base.r, max(base.g, base.b));
			float coverage = mark.a * smoothstep(1.055,1.13,abs(body.x));
			if (elevation.y > 190.0) {
				coverage *= smoothstep(.10,.29,OUTPUT_IS_SRGB ? tone : sqrt(tone));
			}
			ALBEDO = mix(ALBEDO, mark.rgb, coverage);
			METALLIC *= 1.0-coverage;
			ROUGHNESS = mix(ROUGHNESS, .38, coverage);
		}
		// Project from opposite ends onto the two header panels. Coordinates
		// follow the 190 px/m elevation drawing in roadside_panels.svg.
		bool front = local.z < 0.13;
		bool header = local.z > 0.85 && local.y > 0.71 && local.y < 0.82;
		bool cab = front && ((local.y > 0.70 && local.y < 0.85) || (local.y > 0.30 && local.y < 0.45));
		if (cab || header) {
			vec2 pixel = vec2(280.0 + (front ? -side : side)*275.5, 310.0+(0.5-local.y)*595.17);
			vec2 uv = (pixel + vec2(0.0, front ? 0.0 : 350.0))/560.0;
			vec2 uv_scale = vec2(front ? -551.0 : 551.0, -595.17) / 560.0;
			vec4 mark = textureGrad(service_panel, uv, dx.xy * uv_scale, dy.xy * uv_scale);
			ALBEDO = mix(ALBEDO, mark.rgb, mark.a);
			NORMAL_MAP_DEPTH *= 1.0-mark.a;
			ROUGHNESS = mix(ROUGHNESS,0.38,mark.a);
			vec2 lens = front ? vec2(pixel.x < 280.0 ? 125.0 : 430.0,137.0)
					: vec2(pixel.x < 280.0 ? 177.0 : 384.0,154.0);
			vec2 offset = abs(pixel-lens);
			if (offset.x < 19.0 && offset.y < 8.0) {
				float diode = .5+.5*cos(offset.x*.898);
				ALBEDO *= vec3(.48,.33,.23);
				ROUGHNESS = .21;
				if (flash) {
					EMISSION = vec3(2.6,.56,.008)*(.63+.55*diode)+vec3(.38,.27,.12)*diode;
				}
			}
		} else if (front && x < 0.72 && local.y > 0.46 && local.y < 0.69 && rear_facing < -0.5) {
			ALBEDO *= vec3(0.48,0.66,0.84);
			ROUGHNESS = 0.22;
			NORMAL_MAP_DEPTH = 0.04;
		}
		// Coordinates in the same 190 px/m elevation as the header artwork.
		// The four driving lights sit off-centre on a separate bumper rail.
		if (front && local.y < .28) {
			vec2 face = vec2(280.0-side*275.5,310.0+(.5-local.y)*594.53);
			if (local.z < .011 && abs(face.y-477.0) < 23.0) {
				float center = face.x < 221.0 ? 198.0 : (face.x < 267.0 ? 244.0 : (face.x < 314.0 ? 289.0 : 340.0));
				vec2 lens = (face-vec2(center,477.0))/20.0;
				float radius = length(lens);
				if (radius < 1.0) {
					float glass = 1.0-smoothstep(.78,.86,radius);
					vec2 cell = fract(lens*1.95+.5)-.5;
					float emitter = max(0.0,1.0-dot(cell,cell)*5.0);
					float detail_weight = 1.0-smoothstep(.14,.55,(abs(dx.x)+abs(dy.x))*54.0);
					float diode = mix(.29,emitter*emitter,detail_weight);
					float rim = smoothstep(.87,.91,radius)*(1.0-smoothstep(.92,.97,radius));
					vec3 rgb = vec3(.09,.11,.14)+vec3(.5*rim);
					rgb += glass*vec3(.78,.88,1.0)*(.15+.45*diode+.22*max(0.0,-lens.y));
					ALBEDO = OUTPUT_IS_SRGB ? rgb : rgb*rgb;
					ROUGHNESS = .24;
					METALLIC = .55*(1.0-glass);
					NORMAL_MAP_DEPTH = .0;
					EMISSION = vec3(.88,.95,1.0)*glass*max(0.0,front_beam-3.0)*(.45+diode);
				}
			} else if (local.z > .014 && local.z < .048) {
				float across = abs(face.x-280.0);
				float rise = (across-180.0)*.12;
				vec2 optic = vec2(across-188.0,face.y-482.0+rise)/vec2(16.0,13.0);
				float focus = max(0.0,1.0-dot(optic,optic));
				float strip = 1.0-smoothstep(1.0,2.7,abs(face.y-498.0+rise));
				strip *= 1.0-smoothstep(25.0,29.0,abs(across-177.0));
				EMISSION = vec3(1.0,.95,.85)*front_beam*(focus*.75+strip*.22);
				vec2 signal_uv = vec2(across-163.0,face.y-530.0+rise)/vec2(23.0,7.0);
				if (lamps.z*side > 0.0) {
					EMISSION += vec3(2.6,.68,.018)*(1.0-smoothstep(.64,1.0,length(signal_uv)));
				}
			}
		}
	} else if (medical_van) {
		vec3 point = origin + local * span;
		float across = abs(point.x);
		// Reuse the side film's AMBULANS lettering on the sloping cab brow.
		if (point.z < -.94 && point.z > -1.42 && point.y > 2.09 && point.y < 2.214 && across < .59) {
			const vec2 density = vec2(-90.0,-185.0);
			vec2 pixel = vec2(428.2,163.0) + vec2(point.x+.026,point.y-2.153)*density;
			vec2 scale = span.xy * density / vec2(600.0,120.0);
			vec4 film = textureGrad(service_panel,(pixel-vec2(160.0,140.0))/vec2(600.0,120.0),
					dx.xy*scale,dy.xy*scale);
			float edge = min(0.55-across, .061-abs(point.y-2.153));
			float ink = film.a * (1.0 - smoothstep(.12,.72,film.r));
			vec3 yellow = vec3(.55,.61,.12);
			vec3 green = vec3(.005,.052,.086);
			if (OUTPUT_IS_SRGB) {
				yellow = vec3(.782,.806,.352);
				green = vec3(.025,.20,.26);
			}
			ALBEDO = mix(ALBEDO,mix(yellow,green,ink),smoothstep(0.0,.017,edge));
		}
		// The rear pair sits 155 mm to the left of the mesh origin. Exclude the center panel.
		bool cab = point.z > -1.02 && point.z < -0.15 && point.y > 2.40 && abs(point.x + .04) > .312;
		bool rear = point.z > 2.08 && point.z < 2.94 && point.y > 2.59 && abs(point.x + .155) > .46;
		if ((cab || rear) && base.b > base.r * 1.08 && base.b > base.g * 1.05) {
			ROUGHNESS = .23;
			ALBEDO *= vec3(.38,.57,.92);
			if (flash) {
				float cell = fract(across * 11.0) - .5;
				float row = (point.y - (cab ? 2.55 : 2.666)) * 19.0;
				float core = max(0.0,1.0 - cell*cell*4.8 - row*row);
				EMISSION = vec3(.014,.21,1.38) + vec3(.75,.95,2.4)*core*core;
			}
		}
	} else if (pumper && local.z < .15) {
		// The roof bar is centred independently of the offset grille.
		bool bar = local.z > beacon_depth.x && local.z < beacon_depth.y;
		bool stack = local.z > .018 && local.z < .038;
		if (bar || stack) {
			vec2 face = vec2(bar ? x : abs(side-front_offset), local.y);
			bool indicator = stack && local.y > .439;
			bool warning = stack && !indicator && local.y > .371;
			bool inner = stack && face.x < .464;
			vec4 zone = bar ? beacon : headlamps;
			if (indicator) {
				zone = vec4(front_glass,.062,.018);
			} else if (stack) {
				if (warning) { zone.y = .405; zone.x = .532; zone.w = .021; }
				if (inner) { zone.x = .401; }
			}
			vec2 uv = (face-zone.xy)/zone.zw;
			vec2 edge = abs(uv) - vec2(.84,.72);
			float rim = length(max(edge,vec2(0.0))*vec2(6.25,3.57));
			if (rim < 1.0) {
				float mask = 1.0-smoothstep(.62,1.0,rim);
				bool blue = bar || (warning && !inner);
				vec3 lens_color = blue ? vec3(.024,.18,.72) : (indicator ? vec3(.94,.44,.038) : vec3(.71,.76,.81));
				float cells = bar ? 12.0 : 4.0;
				float pitch = (abs(dx.x)+abs(dy.x))*cells/zone.z;
				float cell_detail = 1.0-smoothstep(.2,.65,pitch);
				float column = fract((uv.x+1.0)*cells*.5)-.5;
				float core = max(0.0,1.0-column*column*4.0-uv.y*uv.y);
				float lens = .54+.24*(1.0-uv.y*uv.y)+cell_detail*(.38*core-.16);
				vec3 rgb = lens_color*lens+vec3(.18*smoothstep(.48,.78,uv.y));
				ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? rgb : rgb*rgb,mask);
				ROUGHNESS = mix(ROUGHNESS,.19,mask);
				METALLIC *= 1.0-mask;
				NORMAL_MAP_DEPTH *= 1.0-mask;
				float diode = mix(.36,core*core,cell_detail);
				if (blue && flash) {
					EMISSION = mask*(vec3(.018,.19,1.48)+vec3(.71,1.1,2.4)*diode);
				} else if (indicator && lamps.z*side > 0.0) {
					EMISSION = mask*vec3(2.6,.68,.018)*(.74+diode);
				} else if (!blue && !indicator && !warning) {
					float beam = inner ? max(front_beam-3.0,0.0) : front_beam;
					EMISSION = mask*vec3(1.0,.95,.84)*beam*(.39+.38*max(0.0,1.0-dot(uv,uv)));
				}
			}
		}
	} else if (local.z > beacon_depth.x && local.z < beacon_depth.y) {
		// The tractor shell is offset relative to its two beacon stalks.
		float across = amber_beacon ? abs(side + .039) : x;
		vec2 lens = (vec2(across, local.y) - beacon.xy) / beacon.zw;
		float rim = length(max(abs(lens) - vec2(.78,.60), vec2(0.0)) / vec2(.22,.40));
		if (rim < 1.0) {
			float glass = 1.0 - smoothstep(.5,1.0,rim);
			vec3 beacon_color = amber_beacon ? vec3(.95,.28,.012) : vec3(.015,.16,.68);
			ALBEDO = mix(ALBEDO, beacon_color, glass * .68);
			ROUGHNESS = .18;
			if (flash) {
				float cell = fract(lens.x * 2.5 + .5) - .5;
				float core = max(0.0,1.0 - cell*cell*5.0 - lens.y*lens.y*1.6);
				EMISSION = glass * (beacon_color * (1.45 + 3.0*core) + vec3(.5*core*core));
			}
		}
	}
}
