shader_type canvas_item;
// Sand look candidates (mockup only, not used by the game). Same data as the game's
// sand_palette.gdshader (TEXTURE = R8 cell ids, 255 = empty) plus three helper maps:
//   orig_tex  R8  cell ids at stage start (uploaded once)
//   age_tex   R8  1 = this cell's content changed just now, fades to 0 (~0.25 s)
//   hole_tex  R8  1 = a grain was sucked out of this cell just now, fades to 0 (~0.35 s)
// fx_a: loose sand (moved or not its original id) drawn as 3x3 micro grains that borrow
//       colours from a jittered point -> breaks the square cell mosaic.
// fx_c: falling stream: recently moved grains with an empty cell <= 6 below are drawn
//       sparse and shimmering (scrolling hash), slightly lighter.
// fx_c2: variant of C for this rule (holes refill within ~5 frames, so C rarely triggers):
//       the shimmer is applied to every cell that is moving now (age > 0.3), i.e. sinking columns.
// fx_h: suction dent: a freshly emptied-and-refilled cell is darkened and fades back, and
//       moving (sinking) cells get a light shade, so a sucked spot does not look untouched.

uniform sampler2D orig_tex : filter_nearest;
uniform sampler2D age_tex : filter_nearest;
uniform sampler2D hole_tex : filter_nearest;
uniform vec4 palette[16];
uniform int n = 128;
uniform bool fx_a = false;
uniform bool fx_c = false;
uniform bool fx_h = false;
uniform bool fx_c2 = false;
uniform float micro = 3.0;

// Cell id from the built-in TEXTURE (a macro: Godot forbids passing TEXTURE and uniform
// samplers through the same function parameter).
#define CELL(c) (((c).x < 0 || (c).y < 0 || (c).x >= n || (c).y >= n) ? 255 : int(round(texelFetch(TEXTURE, (c), 0).r * 255.0)))

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

int orig_id(ivec2 c) {
	return int(round(texelFetch(orig_tex, c, 0).r * 255.0));
}

void fragment() {
	vec2 g = UV * float(n);
	ivec2 c = ivec2(floor(g));
	int id = CELL(c);
	int oid = orig_id(c);
	float age = texelFetch(age_tex, c, 0).r;
	vec4 col = id < 16 ? palette[id] : vec4(0.0);
	bool loose = id < 16 && (id != oid || age > 0.0);
	if (fx_a && loose) {
		vec2 m = floor(g * micro);
		vec2 jit = (vec2(hash(m), hash(m + 17.3)) - 0.5) * 1.4;
		ivec2 sc = ivec2(floor((m + 0.5) / micro + jit));
		int sid = CELL(sc);
		col = sid < 16 ? palette[sid] : vec4(0.0);
		col.rgb *= 0.94 + 0.12 * hash(m + 3.1);
	}
	if (fx_c && id < 16 && age > 0.0) {
		bool falling = false;
		for (int k = 1; k <= 6; k++) {
			ivec2 bc = c + ivec2(0, k);
			if (CELL(bc) == 255) { falling = true; break; }
		}
		if (falling) {
			vec2 m = floor(vec2(g.x * micro, g.y * micro - TIME * 30.0));
			float h = hash(m);
			if (h < 0.35) col = vec4(0.0);
			else col.rgb = mix(col.rgb, vec3(1.0), 0.15 * h);
		}
	}
	if (fx_c2 && col.a > 0.0 && age > 0.3) {
		vec2 m = floor(vec2(g.x * micro, g.y * micro - TIME * 30.0));
		float h = hash(m);
		if (h < 0.2) col.rgb *= 0.8;
		else col.rgb = mix(col.rgb, vec3(1.0), 0.18 * h);
	}
	if (fx_h && col.a > 0.0) {
		float hole = texelFetch(hole_tex, c, 0).r;
		col.rgb *= 1.0 - 0.45 * hole - 0.10 * age;
	}
	COLOR = col;
}
