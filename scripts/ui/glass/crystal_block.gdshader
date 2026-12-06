shader_type canvas_item;
// Crystal Glass sand vessel (rendering only; CrystalBlock feeds every value).
// The node draws one rect covering the block bounds plus a margin; everything below is derived
// from one signed distance to the block's cell union, so any shape (dot .. T, L3) becomes one
// seamless vessel: no grid lines between cells, rounded outer corners, filleted inner corners.
//
// Signed distance: only the 2x2 cells around the nearest grid vertex can hold an edge closer than
// half a cell, so the distance is exact wherever |d| < cell/2 (all effects live within ~0.3 cell).
// Cells come in as a bitmask (bit y*4+x, shapes are at most 4x4).
//
// Layers, back to front: board shadow, selection glow, cavity glass, sand, inner walls,
// glass wall (bevel, rim, corner glints), front reflections, completion sparkle.
//
// Variants (Glass.VARIANTS) are parameter presets of this one shader:
//   crystal = 0: Phase 2 model (A, B): wall = one bevel band + identity outline; cavity alpha
//                cav_a, gloss / contour scale the reflections. A's values reproduce Phase 2.
//   crystal = 1: Phase 2.1 crystal model (C, D): clear cavity tinted only toward its walls, a
//                thick wall with two surfaces (outer bevel lit on the light side, inner bevel lit
//                on the far side, darker glass between, dark lines at both surfaces), reflections
//                that follow the contour, a colored inner identity line.

uniform int mask = 1;
uniform ivec2 grid = ivec2(1, 1);
uniform float cell = 80.0;
uniform float k = 1.0;            // cell / 80: sizes below are authored for an 80 px cell
uniform float inset = 3.0;        // gap between the vessel and its board cells
uniform float wall = 7.0;         // glass thickness
uniform float radius = 17.0;      // outer corner radius
uniform float fillet = 7.0;       // inner (concave) corner radius
uniform vec4 tint : source_color = vec4(1.0);   // target sand color (exact palette color)
uniform vec4 rim : source_color = vec4(0.5);    // identity rim: sand color pulled darker
uniform vec4 shadow_col : source_color = vec4(0.30, 0.25, 0.48, 1.0);
uniform float fill_y = 100000.0;  // sand surface (block-local px); below = sand
uniform float pour_x = 0.0;       // where grains are landing (block-local x)
uniform float pour = 0.0;         // 0..1 small heap under the landing point while collecting
uniform float sel = 0.0;          // 0..1 selected / dragged highlight
uniform float lift = 0.0;         // px the vessel is raised (shadow stays on the board)
uniform float intake = 0.0;       // 0..1 top opening glow while collecting
uniform float done = -1.0;        // completion 0..1 (< 0 = off)
uniform float sweep = -1.0;       // shine sweep 0..1 (< 0 = off)
uniform float grain = 5.0;        // sand grain size in px (one landscape cell)
uniform float seed = 0.0;
uniform float clip_top = -100000.0; // block-local y of the board top: glow/shadow never go above
uniform bool hq = true;           // false: cheaper normals (screen derivatives), no corner glints
uniform float crystal = 0.0;      // 0 = Phase 2 model, 1 = crystal model
uniform float cav_a = 0.85;       // cavity glass opacity (top; +0.10 toward the bottom)
uniform float cav_tint = 0.50;    // cavity tint amount (white -> sand color)
uniform float gloss = 1.0;        // static diagonal gloss streak strength
uniform float contour = 0.60;     // reflection along the lit inner edge
uniform float id_inner = 0.0;     // colored inner identity line (crystal model)
uniform vec4 id_col : source_color = vec4(0.5); // identity line color (vivid sand color)

varying vec2 lp;

void vertex() {
	lp = VERTEX;
}

bool occ(ivec2 c) {
	if (c.x < 0 || c.y < 0 || c.x >= grid.x || c.y >= grid.y) {
		return false;
	}
	return ((mask >> (c.y * 4 + c.x)) & 1) != 0;
}

// Quarter plane m.x <= 0, m.y <= 0 with its corner rounded by r.
float corner(vec2 m, float r) {
	vec2 q = m + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float sd(vec2 p) {
	vec2 v = round(p / cell);
	ivec2 iv = ivec2(v);
	vec2 l = p - v * cell;
	bool a = occ(iv + ivec2(-1, -1));
	bool b = occ(iv + ivec2(0, -1));
	bool c = occ(iv + ivec2(-1, 0));
	bool d = occ(iv);
	int n = int(a) + int(b) + int(c) + int(d);
	float h = cell * 0.5;
	if (n == 0) {
		return h;
	}
	if (n == 4) {
		return -h;
	}
	if (n == 2) {
		if (a && b) return l.y;
		if (c && d) return -l.y;
		if (a && c) return l.x;
		if (b && d) return -l.x;
		if (a && d) return min(corner(l, radius), corner(-l, radius));
		return min(corner(vec2(-l.x, l.y), radius), corner(vec2(l.x, -l.y), radius));
	}
	if (n == 1) {
		vec2 m = a ? l : (b ? vec2(-l.x, l.y) : (c ? vec2(l.x, -l.y) : -l));
		return corner(m, radius);
	}
	vec2 m = !a ? l : (!b ? vec2(-l.x, l.y) : (!c ? vec2(l.x, -l.y) : -l));
	return -corner(m, fillet);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Paints `src` over `dst` (straight alpha).
vec4 over(vec4 dst, vec4 src) {
	float a = src.a + dst.a * (1.0 - src.a);
	vec3 c = (src.rgb * src.a + dst.rgb * dst.a * (1.0 - src.a)) / max(a, 0.0001);
	return vec4(c, a);
}

float star(vec2 d, float size) {
	d = abs(d) / size;
	float arms = max(0.0, 1.0 - d.x - d.y * 7.0) + max(0.0, 1.0 - d.y - d.x * 7.0);
	float core = max(0.0, 1.0 - length(d) * 2.2);
	return clamp(arms + core, 0.0, 1.0);
}

void fragment() {
	vec2 p = lp;
	float s = sd(p) + inset;               // > 0 outside the vessel
	float aa = max(fwidth(s), 0.35) * 0.8;
	vec2 ds = vec2(dFdx(s), dFdy(s));      // before any branch: derivatives need uniform flow
	vec3 white = vec3(1.0);
	vec2 box = vec2(grid) * cell;
	vec4 col = vec4(0.0);
	float above = step(clip_top, p.y);     // at or below the board top: nothing is drawn above it

	if (s > -aa) {
		// Shadow on the board: stays where the block rests, softer and wider while lifted.
		float sh_off = 4.0 * k + lift;
		float ss = sd(p - vec2(0.0, sh_off)) + inset;
		float blur = (5.0 + lift * 1.2) * k;
		float sh = (0.20 - 0.07 * sel) * (1.0 - smoothstep(-blur, blur, ss));
		col = vec4(shadow_col.rgb, sh * smoothstep(-aa, aa, s));
		// Selection glow outside the rim, in the vessel's own color.
		if (sel > 0.0 && s > 0.0) {
			float g = sel * 0.55 * exp(-s / (4.5 * k));
			col = over(col, vec4(mix(tint.rgb, white, 0.15), g));
		}
	}

	float fade = done >= 0.0 ? 1.0 - smoothstep(0.55, 1.0, done) : 1.0;
	float cov = 1.0 - smoothstep(-aa, aa, s);
	if (cov > 0.0) {
		float t = -s;                    // depth from the outer surface
		// Outward normal of the glass and how much it faces the light (top-left). The exact
		// normal (4 more distance samples) only where it shows: walls and near them.
		vec2 n;
		if (hq && t < wall + 9.0 * k) {
			float e = 1.0;
			n = vec2(sd(p + vec2(e, 0.0)) - sd(p - vec2(e, 0.0)), sd(p + vec2(0.0, e)) - sd(p - vec2(0.0, e)));
		} else {
			n = ds;
		}
		n = normalize(n + vec2(0.00001));
		vec2 L = normalize(vec2(-0.55, -0.83));
		float facing = dot(n, L);
		float lit = clamp(facing, 0.0, 1.0);
		float shade = clamp(-facing, 0.0, 1.0);
		float vy = clamp(p.y / box.y, 0.0, 1.0);
		float boost = 1.0 + 0.7 * sel;   // reflections sharpen while selected / dragged
		vec4 body;

		if (t > wall) {
			// ---- cavity
			float ti = t - wall;
			if (crystal < 0.5) {
				body = vec4(mix(white, tint.rgb, cav_tint), cav_a + 0.10 * vy);
				body.rgb = mix(body.rgb, white, 0.40 * (1.0 - vy));
				float wsh = exp(-ti / (5.0 * k));
				body = over(body, vec4(mix(tint.rgb, rim.rgb, 0.55), 0.30 * wsh));
			} else {
				// Clear inside: the tint gathers toward the walls (glass seen at a grazing angle),
				// the middle stays nearly clear.
				float edge_t = exp(-ti / (8.0 * k));
				body = vec4(mix(white, tint.rgb, cav_tint), cav_a + 0.08 * vy);
				body = over(body, vec4(mix(white, tint.rgb, 0.8), 0.36 * edge_t));
				// Identity: the target color glows softly from the walls inward (color seen through
				// thick glass edges), no hard line.
				float glow_id = exp(-ti / (3.5 * k));
				body = over(body, vec4(id_col.rgb, id_inner * 0.42 * glow_id));
				// Inner surface of the wall: a faint refraction line.
				float line_dark = exp(-pow(ti / (0.8 * k), 2.0));
				body = over(body, vec4(rim.rgb, 0.22 * line_dark));
			}
			// Light focused through the glass onto the inner bottom walls.
			float caus = exp(-ti / (2.2 * k)) * clamp(-facing - 0.2, 0.0, 1.0);
			body = over(body, vec4(white, 0.55 * caus));

			// ---- sand: fine colored grains settled from the bottom
			float wave = 1.1 * k * sin(p.x * 0.11 / k + seed * 6.28);
			float heap = pour * 4.0 * k * exp(-pow((p.x - pour_x) / (cell * 0.32), 2.0));
			float surf = fill_y - heap - wave;
			if (p.y > surf) {
				vec2 gcell = floor((p + vec2(seed * 31.0, 0.0)) / grain);
				float hgr = hash(gcell);
				vec3 sand = tint.rgb * (0.95 + 0.09 * hash(gcell + 7.7));
				if (hgr < 0.14) {
					sand *= 0.9;
				} else if (hgr > 0.93) {
					sand = mix(sand, white, 0.22);
				}
				float below = p.y - surf;
				sand = mix(sand, white, 0.20 * (1.0 - smoothstep(0.0, 2.6 * k, below)));      // lit crest
				sand *= 1.0 - 0.08 * smoothstep(2.6 * k, 3.6 * k, below) * (1.0 - smoothstep(3.6 * k, 6.0 * k, below));
				sand *= 1.0 - 0.13 * exp(-ti / (3.5 * k));                                     // against the wall
				float sa = smoothstep(-0.6, 0.6, below);
				body = over(body, vec4(sand, sa));
			}
			// Front reflections over the sand: a streak along the lit inner edge, a gentle sheen on
			// the upper part, the diagonal gloss (variant strength).
			float streak = exp(-pow((ti - 4.0 * k) / (1.8 * k), 2.0)) * clamp(facing * 1.4, 0.0, 1.0);
			body = over(body, vec4(white, min(1.0, contour * streak * (crystal > 0.5 ? boost : 1.0))
				+ 0.10 * (1.0 - smoothstep(0.0, 0.5, vy))));
			if (crystal > 0.5) {
				// Soft corner reflections: the rounded inner corners facing the light.
				float cr = pow(lit, 10.0) * exp(-ti / (7.0 * k));
				body = over(body, vec4(white, 0.45 * cr * boost));
			}
			if (gloss > 0.0) {
				float gx = (p.x - p.y * 0.55) / (box.x + box.y * 0.55);
				float gl = 0.20 * smoothstep(0.05, 0.0, abs(gx - 0.16)) + 0.12 * smoothstep(0.025, 0.0, abs(gx - 0.25));
				body = over(body, vec4(white, gloss * gl));
			}
			// Top opening glows while grains are coming in.
			if (intake > 0.0) {
				float top = exp(-ti / (8.0 * k)) * clamp(-n.y, 0.0, 1.0) * (1.0 - smoothstep(0.0, cell * 0.45, p.y));
				body = over(body, vec4(mix(white, tint.rgb, 0.25), intake * top * (0.38 + 0.16 * sin(TIME * 9.0))));
			}
		} else if (crystal < 0.5) {
			// ---- glass wall, Phase 2 model: one bevel band and a colored outline
			float u = t / wall;                       // 0 outer surface .. 1 inner surface
			vec3 glass = mix(white, tint.rgb, 0.50);
			glass = mix(glass, mix(tint.rgb, rim.rgb, 0.6), shade * 0.55);
			body = vec4(glass, 0.86 + 0.12 * shade);
			float bevel = exp(-pow((u - 0.42) / 0.20, 2.0));
			body = over(body, vec4(white, min(1.0, bevel * (0.45 + 0.60 * lit) * (1.0 + 0.5 * sel))));
			float inner = smoothstep(0.72, 1.0, u);
			body = over(body, vec4(mix(white, tint.rgb, 0.25), inner * (0.35 + 0.30 * shade)));
			if (hq) {
				float glint = pow(max(facing, 0.0), 24.0) * exp(-pow((u - 0.4) / 0.25, 2.0));
				body = over(body, vec4(white, glint));
			}
			float edge = 1.0 - smoothstep(1.6 * k, 2.6 * k, t);
			vec3 rc = mix(rim.rgb, tint.rgb, 0.25 + 0.35 * lit);
			body = over(body, vec4(mix(rc, white, 0.35 * sel), edge * (0.92 - 0.25 * lit)));
			if (intake > 0.0) {
				float top = clamp(-n.y, 0.0, 1.0) * (1.0 - smoothstep(0.0, cell * 0.2, p.y));
				body = over(body, vec4(white, intake * top * (0.5 + 0.25 * sin(TIME * 9.0))));
			}
		} else {
			// ---- glass wall, crystal model: two surfaces with glass between them
			float u = t / wall;
			// Body of the wall: clear, slightly tinted, darker and more colored on the shaded side
			// (light travelling through more glass).
			vec3 glass = mix(white, tint.rgb, 0.45);
			glass = mix(glass, mix(tint.rgb, rim.rgb, 0.6), shade * 0.70);
			body = vec4(glass, 0.62 + 0.25 * shade);
			// Darker core between the two surfaces gives the wall its thickness.
			float core = exp(-pow((u - 0.56) / 0.17, 2.0));
			body = over(body, vec4(mix(tint.rgb, rim.rgb, 0.7), core * (0.12 + 0.30 * shade)));
			// Outer bevel: bright on the lit side, a faint line elsewhere.
			float ob = exp(-pow((u - 0.24) / 0.10, 2.0));
			body = over(body, vec4(white, min(1.0, ob * (0.18 + 0.85 * pow(lit, 1.3)) * boost)));
			// Inner bevel: lit on the far (shaded) side, where light leaves the glass.
			float ib = exp(-pow((u - 0.80) / 0.09, 2.0));
			body = over(body, vec4(white, min(1.0, ib * (0.12 + 0.75 * shade) * boost)));
			if (hq) {
				float glint = pow(lit, 24.0) * exp(-pow((u - 0.28) / 0.2, 2.0));
				body = over(body, vec4(white, min(1.0, glint * boost)));
			}
			// Outer surface: a thin colored refraction edge (not a white outline) so the vessel
			// reads on the pale tray; lighter where the light hits it.
			float edge = 1.0 - smoothstep(1.2 * k, 2.2 * k, t);
			body = over(body, vec4(mix(rim.rgb, tint.rgb, 0.2 + 0.4 * lit), edge * (0.88 - 0.35 * lit)));
			if (intake > 0.0) {
				float top = clamp(-n.y, 0.0, 1.0) * (1.0 - smoothstep(0.0, cell * 0.2, p.y));
				body = over(body, vec4(white, intake * top * (0.5 + 0.25 * sin(TIME * 9.0))));
			}
		}

		// Shine sweep (picked up / completed): a diagonal band crossing the whole vessel.
		if (sweep >= 0.0) {
			float x = (p.x - p.y * 0.55) / (box.x + box.y * 0.55);
			float c = mix(-0.25, 1.25, sweep);
			float band = exp(-pow((x - c) / 0.07, 2.0));
			body = over(body, vec4(white, 0.55 * band * sin(3.14159 * sweep)));
		}

		// Completion: brief crystal flash and four-point sparkles, then fade out.
		if (done >= 0.0) {
			float flash = sin(3.14159 * clamp(done * 1.8, 0.0, 1.0));
			body = over(body, vec4(white, 0.45 * flash));
			float tw = sin(3.14159 * clamp(done * 1.4, 0.0, 1.0));
			for (int i = 0; i < 4; i++) {
				vec2 hp = vec2(hash(vec2(seed * 13.0 + float(i), 1.0)), hash(vec2(seed * 7.0 + float(i), 2.0)));
				vec2 sp = vec2(0.15, 0.15) * box + hp * box * 0.7;
				float sz = (10.0 + 8.0 * hash(vec2(float(i), seed))) * k * tw;
				body = over(body, vec4(white, star(p - sp, max(sz, 0.001)) * tw));
			}
		}
		body.a *= cov;
		col = over(col, body);
	}
	COLOR = vec4(col.rgb, col.a * fade * above);
}
