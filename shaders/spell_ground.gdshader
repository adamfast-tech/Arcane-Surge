// Décors de sorts posés au sol (NecroSig), en pixels de la taille de ceux de l'arène.
// mode : 0 abîme, 1 faille du néant, 2 pourriture et cadran, 3 pourriture seule, 4 mare de sang.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform int mode = 0;
uniform vec2 size = vec2(4.0);
uniform float t = 0.0;
uniform float dur = 5.0;
uniform float power = 1.0;
uniform vec4 c1 : source_color = vec4(0.5, 0.2, 0.9, 1.0);
uniform vec4 c2 : source_color = vec4(0.9, 0.8, 1.0, 1.0);

const float TEXELS = 15.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cut(float v, float n) {
	return floor(clamp(v, 0.0, 0.999) * n) / (n - 1.0);
}

vec4 abyss(vec2 p, float rad) {
	float grow = 1.0 - exp(-7.0 * t) * cos(t * 13.0);
	float open = grow * (1.0 - smoothstep(dur - 0.45, dur - 0.05, t));
	float a = atan(p.y, p.x);
	float r = length(p) / max(0.01, rad * 0.86 * open);
	r += 0.10 * (noise(vec2(a * 3.0 + 7.0, t * 0.7)) - 0.5) + 0.05 * sin(a * 9.0 + t * 1.3);
	if (r > 1.1) {
		// Terre qui se fend tout autour.
		float ray = abs(fract(a * 1.91 + 0.13 * sin(r * 9.0)) - 0.5);
		return vec4(0.03, 0.01, 0.07, step(ray, 0.045 * (1.42 - r) / 0.3) * step(r, 1.42));
	}
	if (r > 0.97) return vec4(mix(c2.rgb, vec3(1.0), 0.6), 1.0);
	if (r > 0.88) return vec4(c1.rgb * 1.5, 1.0);
	float swirl = 0.5 + 0.5 * sin(a * 3.0 + log(max(r, 0.02)) * 5.5 + t * 6.5);
	float deep = smoothstep(0.12, 1.0, r);
	vec3 col = mix(vec3(0.012, 0.0, 0.035), c1.rgb, cut(deep * (0.35 + 0.65 * swirl), 5.0) * 0.95);
	// Étoiles avalées.
	vec2 cell = vec2(floor((a + 0.6 * log(max(r, 0.02)) + t * 0.8) * 9.0), floor(log(max(r, 0.02)) * 7.0 + t * 5.0));
	if (hash(cell) > 0.93) col = mix(c2.rgb, vec3(1.0), 0.5) * (0.4 + 0.6 * deep);
	// L'œil : l'abîme regarde.
	float lid = smoothstep(0.55, 0.8, t) * (1.0 - smoothstep(dur - 0.8, dur - 0.6, t)) * (1.0 - exp(-pow((t - 2.5) / 0.09, 2.0)));
	vec2 e = p / rad;
	float almond = 0.36 * lid * (1.0 - e.x * e.x / 0.31);
	float d = abs(e.y) - almond;
	if (lid > 0.02 && e.x * e.x < 0.31) {
		if (d < 0.0) {
			vec2 look = vec2(0.17 * sin(t * 1.7) * step(0.9, t), 0.03 * cos(t * 2.3));
			vec2 i = e - look;
			float ir = length(i * vec2(1.0, 0.86));
			col = mix(vec3(0.95, 0.9, 1.0), c2.rgb * 0.75, cut(abs(e.y) * 3.2 + abs(e.x) * 0.6, 4.0));
			if (ir < 0.225) col = mix(vec3(1.0, 0.78, 0.25), vec3(0.75, 0.12, 0.55), cut(ir / 0.225, 4.0));
			if (ir < 0.225 && ir > 0.195) col = vec3(0.12, 0.0, 0.2);
			if (abs(i.x) < 0.055 * (1.0 - abs(i.y) / 0.22)) col = vec3(0.0);
			if (length(i - vec2(-0.09, 0.09)) < 0.035) col = vec3(1.0);
		} else if (d < 0.05) {
			col = d < 0.022 ? vec3(0.0) : c1.rgb * 1.2;
		}
	}
	return vec4(col, 1.0);
}

vec4 rift(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float reach = box.y * clamp(t / 0.28, 0.0, 1.0);
	if (y > reach) return vec4(0.0);
	float since = t - 0.28 * y / box.y;
	float full = box.x * 0.5 / 1.16;
	float wide = mix(0.09, full, smoothstep(0.03, 0.15, since)) * (1.0 - smoothstep(dur - 0.42, dur - 0.24, t));
	float edge = wide * (1.0 + 0.16 * (noise(vec2(y * 2.3 + step(0.0, p.x) * 31.0, t * 3.0)) - 0.5) * 2.0);
	float x = abs(p.x);
	if (t > dur - 0.26) return vec4(mix(c2.rgb, vec3(1.0), 0.6), step(x, 0.05) * (1.0 - smoothstep(dur - 0.2, dur, t)));
	if (x > edge) return vec4(0.0);
	if (x > edge - 0.1) return vec4(vec3(1.0), 1.0);
	if (x > edge - 0.3) return vec4(c1.rgb * 2.6, 1.0);
	// Le vide : nébuleuse sombre et étoiles qui filent.
	float neb = noise(vec2(p.x * 0.9, y * 0.55 - t * 2.4)) * 0.6 + noise(vec2(p.x * 2.1 + 9.0, y * 1.3 - t * 4.0)) * 0.4;
	vec3 col = mix(vec3(0.0, 0.0, 0.015), c1.rgb * 1.25, cut(max(0.0, neb - 0.42) * 2.2, 5.0));
	vec2 cell = vec2(floor(p.x * 7.0), floor(y * 1.7 - t * (9.0 + 9.0 * hash(vec2(floor(p.x * 7.0), 3.0)))));
	if (hash(cell) > 0.9 && fract(p.x * 7.0) < 0.5) col = mix(c2.rgb, vec3(1.0), 0.7);
	return vec4(col, 1.0);
}

vec4 rot(vec2 p, float rad, bool dial) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float live = 1.0 - smoothstep(dur - 0.5, dur, t);
	float n = noise(p * 1.7) * 0.6 + noise(p * 4.3 + 11.0) * 0.4;
	float front = min(1.0, t / 0.7) * 1.25;
	vec4 res = vec4(0.0);
	if (r + n * 0.32 < front && r + n * 0.12 < 1.0) {
		float vein = abs(noise(p * 2.2 + vec2(0.0, t * 0.12)) - 0.5);
		vec3 col = mix(vec3(0.05, 0.07, 0.03), c1.rgb * 0.75, cut(n * 1.1, 4.0));
		if (vein < 0.035) col = c2.rgb * (0.75 + 0.35 * sin(t * 4.0 + r * 9.0));
		res = vec4(col, (vein < 0.035 ? 0.95 : 0.82) * power);
		if (r + n * 0.32 > front - 0.05 || r + n * 0.12 > 0.965) res = vec4(c2.rgb, power);
	}
	if (dial) {
		vec3 bone = vec3(0.93, 0.9, 0.78);
		float show = step(r, t * 3.4);
		bool ink = (r > 0.955 && r < 0.985) || (r > 0.76 && r < 0.785);
		float seg = 6.2831853 / 12.0;
		float na = mod(a + seg * 0.5, seg) - seg * 0.5;
		float idx = floor(mod(a + seg * 0.5, 6.2831853) / seg);
		float big = step(mod(idx, 3.0), 0.5);
		if (r > 0.8 && r < 0.935 && abs(na) * r * rad < mix(0.05, 0.13, big)) ink = true;
		// Les aiguilles s'emballent.
		float am = 1.5708 - (t * 1.1 + t * t * 0.75);
		float ah = 1.5708 - (t * 0.35 + t * t * 0.09);
		vec2 dm = vec2(cos(am), sin(am));
		vec2 dh = vec2(cos(ah), sin(ah));
		float lm = dot(p, dm) / rad;
		float lh = dot(p, dh) / rad;
		float wm = abs(dot(p, vec2(-dm.y, dm.x)));
		float wh = abs(dot(p, vec2(-dh.y, dh.x)));
		bool hand = (lm > 0.0 && lm < 0.74 && wm < 0.15 * (1.0 - lm * 0.95)) || (lh > 0.0 && lh < 0.5 && wh < 0.24 * (1.0 - lh * 1.3));
		bool rim = (lm > -0.02 && lm < 0.77 && wm < 0.15 * (1.0 - lm * 0.95) + 0.08) || (lh > -0.02 && lh < 0.53 && wh < 0.24 * (1.0 - lh * 1.3) + 0.08);
		if (show > 0.5) {
			if (ink) res = vec4(bone, 1.0);
			if (rim) res = vec4(0.03, 0.03, 0.02, 1.0);
			if (hand) res = vec4(mix(bone, c2.rgb, 0.25 + 0.25 * sin(t * 9.0)), 1.0);
		}
	}
	res.a *= live;
	return res;
}

vec4 pool(vec2 p, float rad) {
	float a = atan(p.y, p.x);
	float open = (1.0 - exp(-5.0 * t)) * (1.0 - smoothstep(dur - 0.6, dur, t));
	float r = length(p) / max(0.01, rad * open);
	r += 0.24 * (noise(vec2(cos(a), sin(a)) * 2.3 + 4.0) - 0.5) + 0.03 * sin(a * 7.0 + t * 3.0);
	if (r > 0.95) return vec4(0.0);
	if (r > 0.86) return vec4(0.16, 0.0, 0.03, 0.95);
	float wave = 0.5 + 0.5 * sin(length(p) * 9.0 - t * 9.0 + noise(p * 2.0) * 4.0);
	vec3 col = mix(c1.rgb * 0.35, c1.rgb, cut(wave * 0.75 + 0.25 * noise(p * 3.0 + t), 4.0));
	if (wave > 0.93 && noise(p * 5.0) > 0.55) col = c2.rgb;
	return vec4(col, 0.95);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	vec4 c;
	if (mode == 0) c = abyss(p, size.x * 0.5 / 1.35);
	else if (mode == 1) c = rift(p, size);
	else if (mode == 2) c = rot(p, size.x * 0.5, true);
	else if (mode == 3) c = rot(p, size.x * 0.5, false);
	else c = pool(p, size.x * 0.5);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
