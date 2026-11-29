shader_type canvas_item;
// Sand look (game_config.json "sand_look"). Same input as sand_palette.gdshader: TEXTURE is the
// R8 cell texture (value = color id, 255 = empty), sampled per cell. Extra inputs (SandView):
//   orig_tex   cell ids at stage start (uploaded once)
//   snap_a/b   cell ids ~K and ~2K frames ago (rotated by SandView every K frames)
//   hole_tex   frame stamp (1..250) of cells a suction just emptied, 0 = none
// Untouched sand (same id as at the start, not changing) draws exactly like sand_palette, so the
// landscape is crisp before play and wherever nothing moved.
//  grain:  loose sand (id differs from the start, or changing now) is drawn as micro x micro
//          grains that borrow colors from a jittered point (breaks the square cell mosaic).
//          Static hash: no shimmer at rest.
//  motion: cells that changed within the last ~K..2K frames shimmer (scrolling hash), so sinking
//          and sliding sand reads as moving. Nothing changes -> nothing shimmers.
//  dent:   a cell a suction just emptied (usually refilled by the sand above at once) darkens and
//          fades back over dent_frames, so a sucked spot does not look untouched.

uniform vec4 palette[16];
uniform sampler2D orig_tex : filter_nearest;
uniform sampler2D snap_a : filter_nearest;
uniform sampler2D snap_b : filter_nearest;
uniform sampler2D hole_tex : filter_nearest;
uniform int n = 128;
uniform bool grain_on = true;
uniform float micro = 3.0;
uniform float jitter = 1.4;
uniform float grain_shade = 0.12;
uniform float motion_strength = 0.5;
uniform float motion_speed = 30.0;
uniform float dent_strength = 0.25;
uniform float dent_frames = 21.0;
uniform float now_stamp = 1.0;

// Cell id from the built-in TEXTURE (a macro: Godot forbids passing TEXTURE and uniform samplers
// through the same function parameter).
#define CELL(c) (((c).x < 0 || (c).y < 0 || (c).x >= n || (c).y >= n) ? 255 : int(round(texelFetch(TEXTURE, (c), 0).r * 255.0)))

int id_of(sampler2D t, ivec2 c) {
	return int(round(texelFetch(t, c, 0).r * 255.0));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 g = UV * float(n);
	ivec2 c = clamp(ivec2(floor(g)), ivec2(0), ivec2(n - 1));
	int id = CELL(c);
	vec4 col = vec4(0.0);
	if (id < 16) {
		col = palette[id];
		float moving = id != id_of(snap_a, c) ? 1.0 : (id != id_of(snap_b, c) ? 0.5 : 0.0);
		if (grain_on && (id != id_of(orig_tex, c) || moving > 0.0)) {
			vec2 m = floor(g * micro);
			vec2 j = (vec2(hash(m), hash(m + 17.3)) - 0.5) * jitter;
			ivec2 sc = ivec2(floor((m + 0.5) / micro + j));
			int sid = CELL(sc);
			col = sid < 16 ? palette[sid] : vec4(0.0);
			col.rgb *= 1.0 - grain_shade * 0.5 + grain_shade * hash(m + 3.1);
		}
		if (motion_strength > 0.0 && moving > 0.0 && col.a > 0.0) {
			vec2 m = floor(vec2(g.x * micro, g.y * micro - TIME * motion_speed));
			float h = hash(m);
			float s = motion_strength * moving;
			if (h < 0.2) {
				col.rgb *= 1.0 - 0.2 * s;
			} else {
				col.rgb = mix(col.rgb, vec3(1.0), 0.18 * s * h);
			}
		}
		if (dent_strength > 0.0 && col.a > 0.0) {
			float st = round(texelFetch(hole_tex, c, 0).r * 255.0);
			if (st > 0.0) {
				float age = mod(now_stamp - st + 250.0, 250.0);
				if (age < dent_frames) {
					col.rgb *= 1.0 - dent_strength * (1.0 - age / dent_frames);
				}
			}
		}
	}
	COLOR = col;
}
