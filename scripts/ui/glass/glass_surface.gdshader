shader_type canvas_item;
// Soft Glass surface (GlassSurface): rounded panel with a frosted body, top sheen, light-catching
// rim, inner highlight and tinted drop shadow, all from one rounded-rect distance. No screen
// texture and no blur: the "frosted" look comes from a pale translucent body over the pastel
// background, which costs one quad per surface.
// Optional fill (progress capsule): colored sand grains inside the glass, under the sheen.

uniform vec2 size = vec2(100.0, 50.0);
uniform float radius = 20.0;
uniform vec4 body_top : source_color = vec4(1.0, 1.0, 1.0, 0.62);
uniform vec4 body_bottom : source_color = vec4(0.95, 0.94, 1.0, 0.50);
uniform vec4 edge_hi : source_color = vec4(1.0, 1.0, 1.0, 0.95);
uniform vec4 edge_lo : source_color = vec4(0.70, 0.66, 0.85, 0.55);
uniform vec4 shadow_col : source_color = vec4(0.30, 0.25, 0.48, 0.16);
uniform vec2 shadow_off = vec2(0.0, 6.0);
uniform float shadow_blur = 14.0;
uniform float sheen = 0.45;
uniform float rim_w = 1.6;
uniform float press = 0.0;      // 0..1 pressed: body dims slightly, shadow tightens
uniform float glow = 0.0;       // 0..1 selected / hover: rim brightens
uniform float fill = -1.0;      // < 0: no fill
uniform vec4 fill_col : source_color = vec4(1.0, 0.62, 0.48, 1.0);
uniform float fill_inset = 4.0;
uniform float grain = 3.0;
uniform float radius_top = -1.0; // >= 0: different radius for the top corners (tray)
uniform float ring = 0.0;        // > 0: frame lip width; a beveled glass lip around a picture
uniform float tube = 0.0;        // 0..1 glass tube highlight over the fill (progress capsule)
uniform float depth = 0.0;       // 0..1 extra thickness: lit top bevel + darker lower inner edge

varying vec2 lp;

void vertex() {
	lp = VERTEX;
}

float sd_rr(vec2 p, vec2 b, float r) {
	if (radius_top >= 0.0 && p.y < 0.0) {
		r = min(radius_top, r);
	}
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 over(vec4 dst, vec4 src) {
	float a = src.a + dst.a * (1.0 - src.a);
	vec3 c = (src.rgb * src.a + dst.rgb * dst.a * (1.0 - src.a)) / max(a, 0.0001);
	return vec4(c, a);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 half_size = size * 0.5;
	vec2 p = lp - half_size;
	float r = min(radius, min(half_size.x, half_size.y));
	float s = sd_rr(p, half_size, r);
	float aa = max(fwidth(s), 0.35) * 0.8;
	vec3 white = vec3(1.0);

	vec2 so = shadow_off * (1.0 - 0.6 * press);
	float ss = sd_rr(p - so, half_size, r);
	float sh = shadow_col.a * (1.0 - 0.4 * press) * (1.0 - smoothstep(-shadow_blur * 0.5, shadow_blur, ss));
	vec4 col = vec4(shadow_col.rgb, sh * smoothstep(-aa, aa, s));

	float cov = 1.0 - smoothstep(-aa, aa, s);
	if (ring > 0.0 && -s > ring + 4.0) {
		// Frame interior: covered by the picture and board, only the flat body shows through
		// the translucent tray. Skips the lip, sheen and rim math on ~90% of the frame's pixels.
		col = mix(body_top, body_bottom, clamp(lp.y / size.y, 0.0, 1.0));
	} else if (cov > 0.0) {
		float v = clamp(lp.y / size.y, 0.0, 1.0);
		float t = -s;
		vec4 body = mix(body_top, body_bottom, v);
		body.rgb *= 1.0 - 0.06 * press;

		if (fill >= 0.0) {
			float fs = sd_rr(p, half_size - fill_inset, max(r - fill_inset, 1.0));
			float fx = fill_inset + (size.x - fill_inset * 2.0) * clamp(fill, 0.0, 1.0);
			// Empty track: a slightly deeper well.
			body = over(body, vec4(edge_lo.rgb, 0.18 * (1.0 - smoothstep(-aa, aa, fs))));
			if (fs < 0.0 && lp.x < fx) {
				vec2 gc = floor(lp / grain);
				vec3 sand = fill_col.rgb * (0.94 + 0.10 * hash(gc));
				if (hash(gc + 3.3) > 0.92) {
					sand = mix(sand, white, 0.35);
				}
				float edge_in = 1.0 - smoothstep(0.0, 2.0, fx - lp.x);
				sand = mix(sand, white, 0.25 * edge_in);
				float a = (1.0 - smoothstep(-aa, aa, fs)) * (1.0 - smoothstep(fx - aa, fx + aa, lp.x));
				body = over(body, vec4(sand, a));
			}
		}

		// Glass tube over the fill: a bright stripe along the upper third and a dark lower edge,
		// so the progress reads as sand inside a glass capsule.
		if (tube > 0.0) {
			float yy = lp.y / size.y;
			float stripe = exp(-pow((yy - 0.27) / 0.07, 2.0)) * smoothstep(0.0, 8.0, t);
			body = over(body, vec4(white, 0.65 * tube * stripe));
			body = over(body, vec4(edge_lo.rgb, 0.30 * tube * smoothstep(0.7, 1.0, yy) * smoothstep(0.0, 3.0, t)));
		}
		// Frame lip: the band between the outer edge and the picture is a rounded glass rim
		// (light on top, a darker line where it meets the picture).
		if (ring > 0.0 && t < ring + 2.0) {
			float u = t / ring;
			float lip_hi = exp(-pow((u - 0.35) / 0.18, 2.0)) * (1.0 - 0.6 * v);
			body = over(body, vec4(white, 0.55 * lip_hi));
			float lip_lo = exp(-pow((u - 0.92) / 0.10, 2.0));
			body = over(body, vec4(edge_lo.rgb, 0.45 * lip_lo));
		}
		// Thickness: a lit bevel just inside the top edge, a darker lower inner edge.
		if (depth > 0.0) {
			float bev = exp(-pow((t - rim_w - 3.0) / 2.2, 2.0));
			body = over(body, vec4(white, depth * 0.55 * bev * (1.0 - smoothstep(0.0, 0.55, v))));
			body = over(body, vec4(edge_lo.rgb, depth * 0.35 * bev * smoothstep(0.55, 1.0, v)));
		}
		// Sheen on the upper part, inner top highlight, soft inner shade at the bottom.
		body = over(body, vec4(white, sheen * (1.0 - smoothstep(0.0, 0.5, v)) * 0.55));
		float hl = exp(-pow((t - rim_w - 1.8) / 1.1, 2.0)) * (1.0 - smoothstep(0.05, 0.5, v));
		body = over(body, vec4(white, 0.75 * hl));
		float shade = exp(-t / 5.0) * smoothstep(0.5, 1.0, v);
		body = over(body, vec4(edge_lo.rgb, 0.22 * shade));
		// Rim: bright along the top, tinted along the bottom.
		float e = 1.0 - smoothstep(rim_w - aa, rim_w + aa, t);
		vec4 edge = mix(edge_hi, edge_lo, smoothstep(0.2, 0.95, v));
		edge.rgb = mix(edge.rgb, white, 0.5 * glow);
		body = over(body, vec4(edge.rgb, e * edge.a));
		body.a *= cov;
		col = over(col, body);
	}
	COLOR = col;
}
