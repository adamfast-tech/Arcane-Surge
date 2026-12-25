// Décors de sorts posés au sol (NecroSig), en pixels de la taille de ceux de l'arène.
// mode : 0 abîme, 1 faille du néant, 2 pourriture et cadran, 3 pourriture seule, 4 mare de sang, 5 cimetière,
// 6 dallage de la nécropole, 7 fleuve des âmes, 8 mandala du Jour des morts, 9 ouroboros, 10 coup de faux, 11 sceau fendu,
// 12 cratère de lance, 13 ombre du dragon, 14 terre éventrée, 15 tourbillon d'âmes, 16 veines, 17 champ labouré, 18 texte du pacte,
// 19 cristaux de sang, 20 pentacle du rituel, 21 charnier,
// 22 fosse, 23 cible de feu vert, 24 griffures, 25 ondes de la cloche, 26 dalles soulevées, 27 cercle de runes, 28 grimoire ouvert, 29 chair,
// 30 sables mouvants, 31 entrelacs, 32 visages damnés, 33 culture, 34 pavés de la peste, 35 tache acide, 36 danger biologique, 37 étang des âmes, 38 coup d'épée.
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

// Bruit qui boucle en x (coordonnées polaires).
float noisep(vec2 p, float per) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, per);
	float x1 = mod(i.x + 1.0, per);
	return mix(mix(hash(vec2(x0, i.y)), hash(vec2(x1, i.y)), f.x), mix(hash(vec2(x0, i.y + 1.0)), hash(vec2(x1, i.y + 1.0)), f.x), f.y);
}

vec4 graveyard(vec2 p, float rad) {
	float r = length(p) / rad;
	float n = noise(p * 2.1) * 0.6 + noise(p * 5.0 + 7.0) * 0.4;
	if (r + n * 0.14 > min(1.06, t / 0.45)) return vec4(0.0);
	vec3 col = mix(vec3(0.07, 0.065, 0.12), vec3(0.23, 0.2, 0.29), cut(n * 1.1, 4.0));
	if (hash(floor(p * 7.0)) > 0.95) col = vec3(0.3, 0.27, 0.32);
	// Allée de gravier.
	if (abs(p.x + 0.14 * sin(p.y * 2.6)) < 0.24 && p.y < 0.2 * rad) col = mix(vec3(0.24, 0.22, 0.3), vec3(0.42, 0.39, 0.5), step(0.55, hash(floor(p * 9.0))));
	// Fosses ouvertes, une par stèle.
	for (int i = 0; i < 6; i++) {
		float a = 0.42 + 6.2831853 * float(i) / 6.0;
		vec2 q = p - vec2(cos(a), sin(a)) * rad * 0.68 + vec2(0.0, 0.4);
		float open = smoothstep(0.25 + 0.1 * float(i), 0.5 + 0.1 * float(i), t) * (1.0 - smoothstep(dur - 0.6, dur - 0.2, t));
		vec2 b = abs(q) - vec2(0.24, 0.3 * open);
		if (max(b.x, b.y) < 0.07) col = vec3(0.3, 0.24, 0.24);
		if (max(b.x, b.y) < 0.0) col = mix(vec3(0.01, 0.0, 0.02), c1.rgb * 1.3, cut(clamp(0.5 - q.y * 1.7, 0.0, 1.0) * (0.55 + 0.35 * sin(t * 4.0 + float(i))), 4.0));
	}
	// Brume au ras des tombes.
	float f = noise(p * 0.9 + vec2(t * 0.55, t * 0.2)) * 0.6 + noise(p * 2.2 - vec2(t * 0.4, 0.0)) * 0.4;
	col = mix(col, c2.rgb * 0.75, cut(clamp((f - 0.46) * 2.4, 0.0, 1.0), 4.0) * 0.55);
	return vec4(col, 0.94 * (1.0 - smoothstep(dur - 0.35, dur, t)));
}

vec4 pavement(vec2 p, float rad) {
	vec2 q = abs(p);
	float d = max(max(q.x, q.y), (q.x + q.y) * 0.7071) / rad;
	float live = 1.0 - smoothstep(dur - 0.4, dur, t);
	if (d > min(1.0, t * 2.2) || d > live) return vec4(0.0);
	vec2 g = p * 1.35 + vec2(0.5 * mod(floor(p.y * 1.35), 2.0), 0.0);
	vec2 f = fract(g);
	vec3 col = mix(vec3(0.1, 0.085, 0.16), vec3(0.2, 0.18, 0.29), cut(hash(floor(g)) * 0.8 + 0.2 * noise(p * 6.0), 4.0));
	if (f.x < 0.07 || f.y < 0.09) col = vec3(0.03, 0.02, 0.06);
	else if (f.y > 0.9) col *= 1.35;
	// Tapis violet, de la porte au seuil.
	if (abs(p.x) < 0.52 && p.y < rad * 0.5) col = abs(p.x) > 0.42 ? vec3(0.85, 0.62, 0.2) : mix(vec3(0.24, 0.06, 0.46), vec3(0.36, 0.12, 0.66), step(0.5, fract(p.y * 1.1 + abs(p.x))));
	// Incrustations d'or où court la lumière.
	float pulse = step(fract(d * 1.1 - t * 0.55), 0.16);
	bool gold = (d > 0.93 && d < 0.965) || (d > 0.6 && d < 0.625) || (abs(q.x - q.y) < 0.055 && d > 0.625 && d < 0.93);
	if (gold) col = mix(vec3(0.8, 0.55, 0.16), c2.rgb * 1.5, pulse);
	if (d > 0.965) col = vec3(0.04, 0.03, 0.08);
	if (d > min(1.0, t * 2.2) - 0.04 && t < 0.5) col = c2.rgb * 1.6;
	return vec4(col, 0.97);
}

vec4 styx(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float turn = a / 6.2831853 + 0.5;
	float live = 1.0 - smoothstep(dur - 0.5, dur, t);
	float shore = 0.05 * (noisep(vec2(turn * 14.0, 3.0), 14.0) - 0.5);
	if (r > 1.0 + shore || r > live * 1.1) return vec4(0.0);
	float inner = 0.5 + shore;
	// Le fleuve se remplit en tournant.
	if (fract(turn + 0.25) > t / 0.75 && r > inner) return vec4(0.02, 0.01, 0.06, 0.9);
	if (r < inner) {
		float n = noise(p * 2.4) * 0.6 + noise(p * 6.0) * 0.4;
		vec3 rock = mix(vec3(0.05, 0.03, 0.1), vec3(0.16, 0.12, 0.26), cut(n, 4.0));
		float vein = abs(noise(p * 1.9 + 5.0) - 0.5);
		if (vein < 0.03) rock = vec3(0.7, 0.38, 1.3) * (0.7 + 0.4 * sin(t * 3.0 + r * 12.0));
		if (r > inner - 0.035) rock = vec3(0.34, 0.28, 0.48);
		return vec4(rock, 0.92 * step(r, t * 2.0));
	}
	float v = (r - inner) / (1.0 - 0.5);
	float w = noisep(vec2(turn * 18.0 - t * 1.5, v * 3.5), 18.0) * 0.55 + noisep(vec2(turn * 44.0 - t * 4.2, v * 8.0), 44.0) * 0.45;
	vec3 col = mix(vec3(0.02, 0.1, 0.2), c1.rgb, cut(w * 1.15, 5.0));
	if (w > 0.72) col = c2.rgb;
	// Visages emportés par le courant.
	for (int i = 0; i < 9; i++) {
		float fa = 6.2831853 * (float(i) / 9.0 + t * 0.083) + 0.13 * sin(float(i) * 5.0);
		float fr = 0.755 + 0.11 * sin(float(i) * 2.7 + t * 0.9);
		vec2 q = (p - vec2(cos(fa), sin(fa)) * fr * rad) / 0.36;
		q.x += 0.12 * sin(q.y * 4.0 + t * 5.0);
		float o = length(q * vec2(1.25, q.y > 0.0 ? 1.0 : 0.72));
		if (o < 1.0) {
			col = mix(c2.rgb, vec3(1.0), 0.35) * (o > 0.8 ? 0.75 : 1.0);
			if (length(vec2(abs(q.x) - 0.33, q.y - 0.12) * vec2(1.0, 0.8)) < 0.2) col = vec3(0.0, 0.05, 0.1);
			if (length(vec2(q.x, (q.y + 0.52) * 0.55)) < 0.2 + 0.05 * sin(t * 6.0 + float(i))) col = vec3(0.0, 0.05, 0.1);
		}
	}
	if (v < 0.07 || r > 0.965 + shore) col = mix(c2.rgb, vec3(1.0), 0.5);
	return vec4(col, 0.95);
}

// Couronne de pétales : x de -1 à 1 dans le pétale, v de 0 (base) à 1 (pointe).
float petals(float a, float n, float v) {
	float x = abs(fract(a / 6.2831853 * n) - 0.5) * 2.0;
	return 1.0 - x * x - v * v * 0.9;
}

vec4 mandala(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) + 3.14159265;
	float live = 1.0 - smoothstep(dur - 0.6, dur - 0.05, t);
	float front = min(1.0, t * 1.5) * live;
	if (r > front) return vec4(0.0);
	float beat = 0.86 + 0.22 * pow(max(0.0, cos(t * 6.2831853)), 6.0);
	vec3 marigold = vec3(1.0, 0.56, 0.1);
	vec3 pink = vec3(1.0, 0.27, 0.58);
	vec3 teal = vec3(0.18, 0.82, 0.76);
	vec3 bone = vec3(0.97, 0.92, 0.8);
	vec3 dark = vec3(0.11, 0.03, 0.2);
	vec3 col = dark;
	float k;
	if (r < 0.2) {
		k = petals(a + t * 0.8, 12.0, r / 0.2);
		col = k > 0.32 ? vec3(1.0, 0.82, 0.25) : (k > 0.12 ? marigold : dark);
		if (r < 0.06) col = pink;
	} else if (r < 0.46) {
		k = petals(a - t * 0.35, 10.0, (r - 0.2) / 0.26);
		col = k > 0.42 ? pink : (k > 0.24 ? bone : (k > 0.1 ? dark : c1.rgb * 0.7));
		if (k > 0.8) col = vec3(1.0, 0.82, 0.25);
	} else if (r < 0.74) {
		k = petals(a + t * 0.25, 20.0, (r - 0.46) / 0.28);
		col = k > 0.5 ? marigold : (k > 0.3 ? vec3(0.86, 0.28, 0.06) : (k > 0.12 ? dark : c1.rgb * 0.55));
		if (k > 0.86) col = vec3(1.0, 0.86, 0.4);
	} else if (r < 0.92) {
		float x = fract((a - t * 0.18) / 6.2831853 * 24.0) - 0.5;
		float v = (r - 0.74) / 0.18;
		k = length(vec2(x * 1.1, (v - 0.45) * 0.62));
		col = k < 0.1 ? bone : (k < 0.24 ? teal : (k < 0.33 ? dark : c1.rgb * 0.85));
	} else {
		float x = fract((a + t * 0.1) / 6.2831853 * 40.0) - 0.5;
		col = length(vec2(x, (r - 0.96) / 0.08)) < 0.36 ? bone : dark;
	}
	if (r > front - 0.035 && t < 0.75) col = bone * 1.5;
	return vec4(col * beat, 0.93);
}

vec4 serpent(vec2 p, float rad) {
	float r0 = length(p);
	float a = atan(p.y, p.x);
	float tight = smoothstep(dur - 1.05, dur - 0.3, t);
	float ring = rad * 0.8 * mix(1.0, 0.3, tight);
	float thick = rad * 0.125 * mix(1.0, 0.75, tight);
	float head = 1.5708 - 6.2831853 * smoothstep(0.0, 0.4, t) - max(0.0, t - 0.4) * 1.5 - pow(max(0.0, t - 0.4), 2.0) * 0.9;
	float len = 6.2831853 * 0.985 * smoothstep(0.0, 0.4, t);
	float gone = 1.0 - smoothstep(dur - 0.25, dur, t);
	float back = mod(a - head, 6.2831853); // 0 à la tête, croît le long du corps
	float ahead = (mod(head - a + 3.14159265, 6.2831853) - 3.14159265) * ring;
	float off = r0 - ring - 0.016 * rad * sin(back * 11.0 + t * 8.0) * smoothstep(0.15, 0.6, back);
	vec4 res = vec4(0.0);
	// Terre glacée prise dans l'anneau.
	if (r0 < ring - thick * 0.6 && t > 0.3) {
		float n = noise(p * 2.6 + vec2(0.0, t * 0.5)) * 0.6 + noise(p * 6.5) * 0.4;
		res = vec4(mix(vec3(0.06, 0.03, 0.14), c1.rgb * 0.8, cut(n, 4.0)), 0.62 * smoothstep(0.3, 0.55, t) * gone);
		// Le signe de l'infini.
		vec2 q = p / (ring * 0.62);
		float q2 = dot(q, q);
		float lem = abs(q2 * q2 - (q.x * q.x - q.y * q.y));
		float grad = length(vec2(4.0 * q.x * q2 - 2.0 * q.x, 4.0 * q.y * q2 + 2.0 * q.y));
		float line = lem / max(0.35, grad);
		if (line < 0.075 && t > 0.42) res = vec4(mix(c2.rgb, vec3(1.0), step(0.6, fract(atan(q.y, q.x) / 3.14159 + t * 1.6))) * 1.25, gone);
		else if (line < 0.12 && t > 0.42) res = vec4(0.05, 0.01, 0.12, 0.9 * gone);
	}
	if (back < len) {
		float taper = mix(1.0, 0.28, pow(back / 6.2831853, 3.0));
		float x = off / (thick * taper);
		if (abs(x) < 1.18) {
			float seg = fract(back * ring / 0.34 + 0.18 * abs(x));
			vec3 col = mix(vec3(0.12, 0.05, 0.26), c1.rgb * 0.9, 0.5 + 0.5 * x);
			if (seg < 0.52) col = vec3(0.93, 0.9, 0.82) * (0.72 + 0.28 * x);
			if (seg < 0.52 && seg > 0.42) col = vec3(0.45, 0.38, 0.5);
			if (abs(x) < 0.26) col = seg < 0.75 ? vec3(1.0, 0.97, 0.9) : vec3(0.55, 0.48, 0.6);
			if (abs(x) > 0.96) col = vec3(0.03, 0.01, 0.07);
			res = vec4(col, gone);
		}
	}
	// Crâne du serpent, gueule sur sa queue.
	vec2 h = vec2(ahead / (rad * 0.33), (r0 - ring) / (rad * 0.24));
	float wide = h.x < -0.4 ? mix(0.5, 1.0, smoothstep(-1.0, -0.4, h.x)) : mix(1.0, 0.4, smoothstep(-0.4, 0.95, h.x));
	float shape = abs(h.y) / (wide * sqrt(max(0.001, 1.0 - pow(abs(h.x), 6.0))));
	if (abs(h.x) < 1.0 && shape < 1.0 && t > 0.04) {
		vec3 col = vec3(0.98, 0.94, 0.84) * (0.82 + 0.18 * h.y);
		vec2 eye = vec2(h.x - 0.05 + 0.4 * (abs(h.y) - 0.45), abs(h.y) - 0.45);
		if (shape > 0.84 || abs(h.x) > 0.95) col = vec3(0.03, 0.01, 0.07);
		else if (length(eye * vec2(0.8, 1.15)) < 0.3) col = length(eye * vec2(0.9, 1.3)) > 0.19 ? vec3(0.02, 0.0, 0.05) : (abs(eye.x) < 0.045 ? vec3(0.0) : vec3(0.6, 1.4, 1.7));
		else if (length(vec2(h.x - 0.72, (abs(h.y) - 0.15) * 1.4)) < 0.1) col = vec3(0.08, 0.03, 0.1);
		else if (h.x < -0.3 && abs(abs(h.y) - 0.35 - 0.3 * (h.x + 0.3)) < 0.06) col = vec3(0.58, 0.5, 0.6);
		else if (abs(h.y) < 0.06 && h.x < 0.45) col = vec3(0.68, 0.62, 0.62);
		res = vec4(col, gone);
	}
	// Crocs plantés dans la queue.
	if (h.x > 0.86 && h.x < 1.3 && t > 0.3 && abs(abs(h.y) - 0.24) < 0.1 * (1.3 - h.x) / 0.44) res = vec4(1.0, 0.98, 0.92, gone);
	return res;
}

vec4 reap(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float span = 4.3;
	float s = smoothstep(0.02, 0.26, t) * span;
	float da = mod(0.6 - a, 6.2831853);
	float fade = 1.0 - smoothstep(0.45, dur, t);
	if (r > 1.02) return vec4(0.0);
	vec4 res = vec4(0.03, 0.01, 0.07, 0.55 * fade * step(r, 0.98));
	if (da < s) {
		float late = (s - da) / span + max(0.0, t - 0.26) * 1.7;
		// Traînée en croissant, blanche au tranchant puis violette.
		float thin = 0.62 + 0.36 * smoothstep(0.0, 0.8, late);
		if (r > thin && late < 0.8) res = vec4(late < 0.12 ? vec3(1.0) : mix(c2.rgb, c1.rgb, cut(late * 1.25, 4.0)), 1.0 - 0.4 * late);
		// La blessure du sol : une entaille qui braise longtemps.
		float groove = abs(r - 0.9 - 0.012 * sin(a * 23.0));
		if (groove < 0.05) res = vec4(0.0, 0.0, 0.02, fade);
		if (groove < 0.026) res = vec4(mix(c1.rgb * 1.6, vec3(1.0), clamp(1.0 - late, 0.0, 1.0)), fade);
	}
	return res;
}

vec4 verdict(vec2 p, float rad) {
	float hit = smoothstep(0.17, 0.24, t);
	float gone = 1.0 - smoothstep(dur - 0.5, dur, t);
	float jag = 0.16 * (noise(vec2(p.x * 2.6, 1.0)) - 0.5) + 0.07 * (fract(p.x * 1.7) - 0.5);
	float gap = 0.085 * rad * hit * gone * sqrt(max(0.0, 1.0 - pow(p.x / rad, 2.0)));
	float y = p.y - jag;
	if (abs(y) < gap) {
		float k = abs(y) / gap;
		if (k > 0.8) return vec4(1.0, 0.85, 0.8, 1.0);
		if (k > 0.55) return vec4(0.95, 0.12, 0.2, 1.0);
		return vec4(mix(vec3(0.0), vec3(0.35, 0.0, 0.1), cut(noise(vec2(p.x * 2.0, t * 5.0)), 4.0)), 1.0);
	}
	p.y -= sign(y) * gap;
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	if (r > min(1.0, t * 9.0)) return vec4(0.0);
	float n = noise(p * 1.5) * 0.6 + noise(p * 4.0 + 3.0) * 0.4;
	vec3 col = mix(vec3(0.07, 0.01, 0.07), vec3(0.3, 0.04, 0.16), cut(n, 4.0));
	float al = 0.8;
	bool ink = (r > 0.95) || (r > 0.79 && r < 0.81) || (r > 0.44 && r < 0.46);
	// Le texte de la sentence, gravé en rond.
	if (r > 0.835 && r < 0.93) {
		vec2 c = vec2(floor(a / 6.2831853 * 132.0 + 0.5), floor((r - 0.835) / 0.0317));
		if (mod(c.x, 4.0) > 0.5 && hash(c + 3.0) > 0.42) ink = true;
	}
	// Balance de la justice, fléau brisé : huit rayons enchaînés.
	float ray = abs(fract(a / 6.2831853 * 8.0) - 0.5) * 6.2831853 / 8.0 * r * rad;
	if (r > 0.46 && r < 0.79 && abs(ray - 0.09) < 0.045 && fract(r * 14.0) > 0.25) ink = true;
	if (r > 0.46 && r < 0.79 && ray < 0.12 && fract(r * 14.0) < 0.16) ink = true;
	if (ink) {
		col = mix(vec3(1.0, 0.24, 0.32), c2.rgb, 0.35 + 0.35 * sin(t * 7.0 - r * 9.0));
		al = 1.0;
	}
	return vec4(col, al * gone);
}

float fade_out(float span) {
	return 1.0 - smoothstep(dur - span, dur, t);
}

// Distance de p au segment ab ; y = position le long du segment.
vec2 seg(vec2 p, vec2 a, vec2 b) {
	float k = clamp(dot(p - a, b - a) / dot(b - a, b - a), 0.0, 1.0);
	return vec2(length(p - mix(a, b, k)), k);
}

vec4 crater(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) + power * 2.4;
	float open = min(1.0, t * 11.0);
	float ray = abs(fract(a / 6.2831853 * 7.0 + 0.55 * (noise(p * 2.2 + power * 5.0) - 0.5)) - 0.5) * 0.9 * r * rad;
	float edge = 0.10 * (1.0 - r / open);
	if (r < open && ray < edge) return vec4(ray < edge * 0.5 ? mix(c1.rgb, c2.rgb, 0.5 + 0.5 * sin(t * 8.0 - r * 12.0)) * 1.4 : vec3(0.02, 0.0, 0.05), fade_out(0.4));
	float rim = 0.26 + 0.05 * sin(a * 9.0);
	if (r < rim * 0.7) return vec4(0.02, 0.01, 0.04, fade_out(0.4));
	if (r < rim) return vec4(vec3(0.42, 0.36, 0.36) * (0.7 + 0.5 * step(0.0, p.y)), fade_out(0.4));
	return vec4(0.0);
}

vec4 shadow(vec2 p) {
	float flap = 0.45 + 0.55 * abs(cos(t * 7.8));
	float body = abs(p.y) - 0.26 * (1.0 - pow(abs(p.x) / 2.7, 2.0));
	float wing = abs(p.y) - 1.7 * flap * smoothstep(-1.7, 0.5, p.x) * step(p.x, 0.55 - 0.25 * abs(p.y)) * (0.85 + 0.15 * sin(p.x * 9.0));
	return vec4(0.01, 0.0, 0.04, (abs(p.x) < 2.7 && body < 0.0) || wing < 0.0 && p.x > -1.7 ? 0.5 : 0.0);
}

vec4 tear(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float hw = box.x * 0.5;
	float front = box.y * smoothstep(0.0, 0.34, t);
	if (y > front) return vec4(0.0);
	float jag = 0.3 * noise(vec2(p.y * 2.3, 4.0 + step(0.0, p.x) * 9.0)) + 0.12 * noise(vec2(p.y * 7.0, 1.0));
	float open = (0.62 + 0.38 * smoothstep(0.0, 1.2, front - y)) * fade_out(0.35);
	float x = abs(p.x) / hw + jag;
	if (x > open + 0.3) return vec4(0.0);
	float clod = noise(vec2(p.x * 5.0, p.y * 5.0));
	if (x > open) return vec4(mix(vec3(0.17, 0.14, 0.17), vec3(0.46, 0.4, 0.4), cut(clod, 4.0)), step(0.32, clod));
	if (x > open - 0.09) return vec4(0.93, 0.89, 0.78, 1.0); // lèvre d'os
	if (x > open - 0.2 && fract(p.y * 2.4) < 0.36) return vec4(0.7, 0.64, 0.56, 1.0); // crocs
	float deep = cut(1.0 - x / max(0.01, open), 5.0);
	return vec4(mix(vec3(0.16, 0.05, 0.26), c1.rgb, deep * (0.35 + 0.5 * noise(vec2(p.x * 3.0, p.y * 1.5 - t * 5.0)))), 1.0);
}

vec4 whirl(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float live = min(1.0, t * 6.0) * fade_out(0.35);
	if (r > live) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.05, 0.02, 0.13), c1.rgb * 0.5, cut(1.0 - r, 5.0)), 0.6);
	// Filets d'âmes : une tête claire, une queue qui s'efface, tous aspirés au centre.
	float arm = a / 6.2831853 * 9.0 + 1.9 * log(max(r, 0.03));
	float lane = floor(arm);
	float along = fract(r * 1.3 + t * 1.25 + hash(vec2(mod(lane, 9.0), 2.0)));
	float w = abs(fract(arm) - 0.5);
	if (w < 0.2 * along && r > 0.1) res = vec4(mix(c1.rgb, c2.rgb, cut(along, 4.0)) * (0.7 + 0.8 * along * along), 0.95);
	if (along > 0.95 && w < 0.3) res = vec4(1.0, 1.0, 1.0, 1.0);
	if (abs(r - 0.95) < 0.02 || abs(r - 0.86) < 0.012) res = vec4(c2.rgb, 1.0);
	if (r > 0.875 && r < 0.93 && hash(vec2(floor((a + t * 0.5) * 24.0), floor(r * 60.0))) > 0.5) res = vec4(c2.rgb * 0.9, 1.0);
	return res;
}

vec4 veins(vec2 p, float rad) {
	float r = length(p) / rad;
	float front = min(1.0, t * 2.6);
	float edge = r + 0.12 * (noise(p * 1.7) - 0.5);
	if (edge > front) return vec4(0.0);
	// Deux réseaux de crêtes : grosses artères, puis capillaires.
	float v1 = abs(noise(p * 0.95 + 7.0) + 0.35 * noise(p * 2.6) - 0.68);
	float v2 = abs(noise(p * 2.3 + 3.0) + 0.3 * noise(p * 5.0) - 0.65);
	float beat = pow(max(0.0, sin((r * 1.4 + t * (1.4 + t)) * 6.2831853)), 3.0);
	vec4 res = vec4(mix(vec3(0.11, 0.0, 0.04), vec3(0.3, 0.02, 0.08), cut(noise(p * 3.0), 4.0)), 0.6);
	if (v2 < 0.045) res = vec4(mix(vec3(0.5, 0.03, 0.1), c1.rgb * 1.3, beat), 0.95);
	float w = 0.085 * (1.2 - r) * (1.0 + 0.5 * beat);
	if (v1 < w + 0.03) res = vec4(0.06, 0.0, 0.03, 1.0);
	if (v1 < w) res = vec4(mix(c1.rgb * 0.8, c2.rgb, beat * step(v1, w * 0.6)), 1.0);
	res.a *= fade_out(0.4);
	return res;
}

vec4 field(vec2 p, float rad) {
	float r = length(p) / rad + 0.05 * (noise(p * 2.0) - 0.5);
	if (r > min(1.0, t * 5.0) * fade_out(0.4)) return vec4(0.0);
	float wave = p.y * 3.1 + 0.18 * sin(p.x * 1.3);
	float row = abs(fract(wave) - 0.5) * 2.0;
	vec3 col = mix(vec3(0.1, 0.05, 0.12), vec3(0.36, 0.23, 0.25), cut(row * 0.8 + 0.3 * noise(p * 6.0), 4.0));
	// Grains d'or tombés dans les sillons.
	if (row < 0.4 && hash(floor(p * 7.5)) > 0.86) col = mix(vec3(0.95, 0.66, 0.2), c2.rgb, step(0.96, hash(floor(p * 7.5) + 3.0))) * (0.9 + 0.4 * sin(t * 6.0 + p.x * 9.0));
	if (r > 0.95) col = vec3(0.95, 0.72, 0.3);
	return vec4(col, 0.9);
}

vec4 script(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) + 3.14159265;
	float fade = fade_out(0.5);
	if (r > 1.0) return vec4(0.0);
	vec4 res = vec4(0.09, 0.0, 0.04, 0.55 * min(1.0, t * 5.0) * fade);
	float ring = floor(r * 7.0);
	float v = fract(r * 7.0);
	float spin = (mod(ring, 2.0) * 2.0 - 1.0) * t * 0.25;
	float turn = mod(a + spin, 6.2831853) / 6.2831853;
	if (ring > 1.0 && turn < t * 1.6 - 0.12 * ring) {
		// Clauses écrites au sang : mots de longueurs inégales, sur trois rangs de points.
		float cells = 14.0 * ring;
		vec2 c = vec2(floor(turn * cells), floor(v * 5.0));
		if (c.y > 0.5 && c.y < 3.5 && mod(c.x, 5.0 + ring) > 0.5 && hash(c + ring * 7.0) > 0.4) res = vec4(mix(c1.rgb * 1.2, c2.rgb, step(0.93, fract(turn * 2.0 - t * 0.8))), fade);
	}
	if (abs(r - 0.985) < 0.015 || abs(r - 0.29) < 0.015) res = vec4(c1.rgb * 1.5, fade);
	return res;
}

vec4 crystal(vec2 p, float rad) {
	float r = length(p) / rad;
	// Pavage hexagonal.
	vec2 s = vec2(1.0, 1.7320508) * 0.62;
	vec2 g1 = mod(p, s) - s * 0.5;
	vec2 g2 = mod(p + s * 0.5, s) - s * 0.5;
	vec2 g = dot(g1, g1) < dot(g2, g2) ? g1 : g2;
	vec2 id = floor((p - g) * 10.0 + 0.5);
	float cr = length(p - g) / rad;
	float born = t - cr * 0.55;
	float left = dur - 0.5 - t + cr * 0.4;
	if (cr > 0.98 || born < 0.0 || left < 0.0) return vec4(0.0);
	vec2 q = abs(g);
	float hex = max(q.x, dot(q, vec2(0.5, 0.8660254))) / 0.31;
	float grow = min(1.0, min(born * 9.0, left * 6.0)) * 0.95;
	if (hex > grow) return vec4(0.0);
	float k = hash(id);
	// Facettes : trois tons selon l'angle, arête vive, reflet qui court.
	float face = floor(mod(atan(g.y, g.x) / 1.0471976 + 6.0, 6.0));
	vec3 col = mix(vec3(0.26, 0.01, 0.07), c1.rgb, 0.18 * face * (0.55 + 0.45 * k));
	if (hex > grow - 0.17) col = c1.rgb * 1.25;
	float glint = fract(dot(p, vec2(0.16, 0.1)) - t * 0.9);
	if (glint > 0.86 && hex > grow - 0.17 || glint > 0.93 && face < 2.0 || born < 0.07) col = c2.rgb;
	return vec4(col, 0.92);
}

vec4 ritual(vec2 p, float rad) {
	float r = length(p) / rad;
	if (r > 1.0) return vec4(0.0);
	float fade = fade_out(0.5);
	vec2 q = p / rad;
	float stab = smoothstep(0.8, 1.05, t);
	vec4 res = vec4(mix(vec3(0.07, 0.0, 0.03), vec3(0.3, 0.02, 0.07), cut(noise(p * 2.5 + t * 0.4), 4.0)), 0.75 * min(1.0, t * 6.0) * fade);
	float best = 9.0;
	for (int i = 0; i < 5; i++) {
		float a0 = 1.5707963 + float(i) * 2.5132741;
		vec2 a = vec2(cos(a0), sin(a0)) * 0.84;
		vec2 b = vec2(cos(a0 + 2.5132741), sin(a0 + 2.5132741)) * 0.84;
		vec2 d = seg(q, a, b);
		// Le sang court d'une pointe à l'autre.
		if (d.y < (t - 0.1 - 0.11 * float(i)) / 0.11) best = min(best, d.x);
	}
	float circle = abs(r - 0.86);
	if (atan(q.x, q.y) + 3.14159265 < t * 14.0) best = min(best, circle);
	float w = (0.024 + 0.03 * stab) * (1.0 + 0.3 * sin(t * 9.0 + r * 14.0));
	if (best < w + 0.02) res = vec4(0.05, 0.0, 0.02, fade);
	if (best < w) res = vec4(best < w * 0.45 ? mix(c1.rgb * 1.4, c2.rgb, stab * (0.5 + 0.5 * sin(t * 12.0 - r * 16.0))) : c1.rgb, fade);
	if (r < 0.32 * stab && best >= w) res = vec4(mix(c1.rgb * 0.6, c1.rgb * 1.3, cut(noise(vec2(r * 9.0 - t * 6.0, atan(p.y, p.x) * 2.0)), 4.0)), fade);
	if (r > 0.9 && r < 0.97 && hash(vec2(floor(atan(p.y, p.x) * 17.0), floor(r * 45.0))) > 0.5) res = vec4(c1.rgb * 1.2, fade);
	return res;
}

const int SKULL[7] = {62, 127, 73, 73, 119, 62, 42};

vec4 charnel(vec2 p, float rad) {
	float r = length(p) / rad;
	float front = smoothstep(0.35, 1.6, t) * fade_out(0.45);
	vec2 px = floor(p * TEXELS);
	float row = floor(px.y / 7.0);
	px.x += 4.0 * mod(row, 2.0);
	vec2 id = vec2(floor(px.x / 8.0), row);
	vec2 mid = (vec2(id.x * 8.0 + 4.0 - 4.0 * mod(row, 2.0), row * 7.0 + 3.5)) / TEXELS;
	float k = hash(id + 1.0);
	float reach = length(mid) / rad + 0.14 * (k - 0.5);
	if (reach > front) return vec4(0.02, 0.01, 0.04, r < front ? 0.75 : 0.0);
	ivec2 c = ivec2(px - vec2(id.x * 8.0, row * 7.0));
	// Assez sombre pour que les combattants s'en détachent.
	vec3 bone = mix(vec3(0.24, 0.2, 0.28), vec3(0.74, 0.68, 0.62), (0.3 + 0.6 * k) * (1.0 - 0.45 * r));
	if (k > 0.24) {
		bool on = c.x < 7 && ((SKULL[6 - c.y] >> (6 - c.x)) & 1) == 1;
		if (on) return vec4(c.x > 4 ? bone * 0.78 : bone, 1.0);
		if ((c.y == 4 || c.y == 3) && c.x < 7 && k > 0.6 && fract(t * 0.7 + k * 9.0) < 0.6) return vec4(c1.rgb * 1.5, 1.0);
		return vec4(0.04, 0.02, 0.07, 1.0);
	}
	// Un fémur en travers, de temps en temps.
	if (c.y == 3 || c.y == 2 || (c.x < 2 || c.x > 5) && c.y > 0 && c.y < 5) return vec4(c.y == 2 ? bone * 0.75 : bone, 1.0);
	return vec4(0.04, 0.02, 0.07, 1.0);
}

// Pavage irrégulier : distances aux deux graines les plus proches, puis graine.
vec4 voronoi(vec2 p) {
	vec2 g = floor(p);
	vec4 best = vec4(9.0, 9.0, 0.0, 0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = g + vec2(float(x), float(y));
			vec2 s = c + 0.5 + 0.7 * (vec2(hash(c), hash(c + 17.0)) - 0.5);
			float d = length(p - s);
			if (d < best.x) best = vec4(d, best.x, s);
			else if (d < best.y) best.y = d;
		}
	}
	return best;
}

vec4 grave(vec2 p, vec2 box) {
	vec2 q = abs(p) / (box * 0.5);
	float open = min(1.0, t * 7.0) * fade_out(0.3);
	float edge = 0.14 * (noise(p * 5.0) - 0.5);
	vec2 pit = q / vec2(0.58, 0.66);
	float d = max(pit.x, pit.y);
	if (d < open) return vec4(d > open - 0.12 ? vec3(0.03, 0.01, 0.05) : mix(c1.rgb * 1.2, vec3(0.05, 0.01, 0.12), cut(d + 0.25 * noise(vec2(p.x * 4.0, p.y * 4.0 - t * 5.0)), 5.0)), 1.0);
	float heap = length(q) + edge * 2.0;
	if (heap < open && hash(floor(p * 9.0)) > 0.16) return vec4(mix(vec3(0.16, 0.11, 0.11), vec3(0.42, 0.32, 0.28), cut(noise(p * 6.0 + 2.0) * (1.25 - 0.3 * heap), 4.0)), 1.0);
	return vec4(0.0);
}

vec4 mark(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.45);
	float lick = r - 0.1 * noise(vec2(a * 3.0, t * 7.0));
	if (r < 0.16) return vec4(0.02, 0.04, 0.03, fade);
	for (int i = 0; i < 3; i++) {
		float ring = 0.34 + 0.27 * float(i);
		float w = abs(lick - ring * min(1.0, t * 10.0));
		if (w < 0.045) return vec4(mix(c1.rgb * 1.3, c2.rgb, step(w, 0.02)), fade);
	}
	// Quatre pointes qui tournent vers le centre.
	float q = abs(fract((a + t * 1.6) / 1.5707963) - 0.5) * 1.5707963 * r;
	if (r > 0.42 && r < 0.98 && q < 0.13 * (r - 0.4)) return vec4(c1.rgb * 1.2, fade);
	return vec4(0.02, 0.07, 0.05, r < 0.95 ? 0.5 * fade : 0.0);
}

vec4 claws(vec2 p, float rad) {
	float s = sin(power);
	float c = cos(power);
	vec2 q = vec2(c * p.x + s * p.y, c * p.y - s * p.x) / rad;
	float fade = fade_out(0.5);
	for (int i = 0; i < 4; i++) {
		float k = float(i) - 1.5;
		float len = 0.92 - 0.1 * abs(k);
		float x = q.x - 0.06 * k;
		float y = q.y - 0.36 * k * (1.0 + 0.25 * x) + 0.22 * x * x;
		float done = -len + 2.0 * len * clamp(t * 8.0 - 0.18 * float(i), 0.0, 1.0);
		float w = 0.105 * sqrt(max(0.0, 1.0 - pow(x / len, 2.0)));
		if (abs(x) < len && x < done) {
			if (abs(y) < w * 0.55) return vec4(mix(vec3(0.03, 0.0, 0.03), c1.rgb, cut(noise(vec2(x * 9.0 - t * 3.0, float(i))) * 0.9, 4.0)), fade);
			if (abs(y) < w) return vec4(x > done - 0.12 && t < 0.4 ? vec3(1.0) : c2.rgb, fade);
			if (abs(y) < w + 0.07 && hash(floor(p * 10.0)) > 0.35) return vec4(0.3, 0.22, 0.2, fade);
		}
	}
	return vec4(0.0);
}

vec4 toll(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.4);
	if (r > 1.0) return vec4(0.0);
	float fog = noise(p * 1.3 + vec2(t * 0.6, 0.0)) * 0.6 + noise(p * 3.1 - vec2(0.0, t)) * 0.4;
	vec4 res = vec4(mix(vec3(0.1, 0.06, 0.2), c1.rgb * 0.8, cut(fog, 4.0)), 0.55 * fade * step(r, min(1.0, t * 5.0) - 0.12 * fog));
	for (int i = 0; i < 3; i++) {
		// Chaque glas pousse trois ondes serrées.
		float age = t - 0.16 - 0.3 * float(i);
		for (int j = 0; j < 3; j++) {
			float ring = (age - 0.07 * float(j)) * 1.9;
			float w = abs(r - ring - 0.012 * sin(a * 26.0 + t * 20.0));
			if (ring > 0.04 && ring < 1.0 && w < 0.03 * (1.15 - ring)) res = vec4(mix(c1.rgb, c2.rgb, 1.0 - 0.4 * float(j)), fade * (1.0 - 0.4 * ring));
		}
	}
	return res;
}

vec4 plates(vec2 p, float rad) {
	float r = length(p) / rad;
	float fade = fade_out(0.5);
	vec4 v = voronoi(p * 1.7 + 3.0);
	vec2 mid = (v.zw - 3.0) / 1.7;
	float far = length(mid) / rad;
	float k = hash(floor(v.zw * 31.0));
	if (far + 0.12 * k > min(1.0, t * 9.0)) return vec4(0.0);
	float gap = (v.y - v.x) / 1.7;
	float wide = 0.13 * (1.1 - far) * fade;
	if (gap < wide) return vec4(gap < wide * 0.45 ? mix(c1.rgb, c2.rgb, 0.5 + 0.5 * sin(t * 9.0 - far * 14.0)) * (1.25 - 0.6 * far) : vec3(0.03, 0.02, 0.05), fade);
	// Dalle basculée : une arête claire, l'autre dans l'ombre.
	float tilt = dot(p - mid, normalize(mid + 0.001)) * 1.6;
	float tone = 0.42 + 0.22 * k + tilt * (1.1 - far) + 0.2 * (noise(p * 7.0) - 0.5);
	return vec4(mix(vec3(0.12, 0.13, 0.19), vec3(0.58, 0.56, 0.58), cut(clamp(tone, 0.0, 0.99), 5.0)), 0.95 * fade);
}

vec4 runes(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) + 3.14159265;
	float fade = fade_out(0.5);
	if (r > 1.0 || r > t * 9.0) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.04, 0.01, 0.1), c1.rgb * 0.45, cut(noise(p * 2.2 - vec2(0.0, t * 0.7)), 4.0)), 0.72 * fade);
	float turn = a / 6.2831853;
	// Rose des épées : douze lames pointées vers le dehors.
	float ray = abs(fract(turn * 12.0) - 0.5) / 12.0 * 6.2831853 * r;
	if (r > 0.14 && r < 0.66 && ray < 0.075 * (1.0 - r / 0.66)) res = vec4(ray < 0.02 ? c2.rgb : c1.rgb * 0.9, fade);
	if (r > 0.22 && r < 0.25 && ray < 0.06) res = vec4(c2.rgb, fade);
	bool line = abs(r - 0.7) < 0.014 || abs(r - 0.95) < 0.018;
	if (line) res = vec4(c1.rgb * 1.3, fade);
	if (r > 0.74 && r < 0.92) {
		// Vingt-quatre runes, allumées l'une après l'autre.
		float cell = turn * 24.0;
		float id = floor(cell);
		vec2 g = vec2(floor(fract(cell) * 6.0), floor((r - 0.74) / 0.036));
		bool ink = g.x > 0.5 && g.x < 4.5 && (g.x == 2.0 && hash(vec2(id, 9.0)) > 0.3 || hash(vec2(id * 3.0 + g.x, g.y)) > 0.62);
		if (ink) res = vec4(t > 0.14 + 0.018 * id ? mix(c2.rgb, c1.rgb, 0.5 + 0.5 * sin(t * 8.0 + id)) * 1.2 : c1.rgb * 0.35, fade);
	}
	return res;
}

vec4 book(vec2 p, vec2 box) {
	vec2 q = p / (box * 0.5);
	float open = smoothstep(0.0, 0.26, t) * (1.0 - smoothstep(dur - 0.3, dur, t));
	float side = sign(q.x);
	float x = abs(q.x);
	float bow = 0.05 * sin(clamp(x / max(0.01, open), 0.0, 1.0) * 3.14159); // les pages bombent
	float y = q.y - bow;
	if (x > open || abs(q.y) > 1.0) return vec4(0.0);
	if (x > open * 0.95 || abs(y) > 0.9) {
		bool corner = x > open * 0.86 && abs(q.y) > 0.8;
		return vec4(corner ? vec3(0.95, 0.76, 0.3) : (abs(q.y) > 0.97 || x > open * 0.985 ? vec3(0.02, 0.03, 0.05) : vec3(0.1, 0.24, 0.2)), 1.0);
	}
	float burn = smoothstep(0.55, 0.85, t);
	float u = x / open;
	vec3 paper = mix(vec3(0.92, 0.88, 0.72), vec3(0.56, 0.5, 0.42), cut(1.0 - smoothstep(0.0, 0.22, u) + 0.35 * smoothstep(0.8, 1.0, u), 5.0));
	vec3 col = paper;
	vec3 ink = mix(vec3(0.24, 0.16, 0.18), mix(c1.rgb, c2.rgb, 0.5 + 0.5 * sin(t * 14.0 + q.y * 9.0)), burn);
	vec2 m = vec2(u - 0.52, y * box.y / box.x * 2.0 * 0.5) * 2.0;
	if (side < 0.0) {
		// Planche : un crâne dans un cercle à sept pointes.
		float r = length(m);
		float a = atan(m.y, m.x);
		if (abs(r - 0.7) < 0.035 || abs(r - 0.56 - 0.1 * cos(a * 7.0 + t * 1.5)) < 0.03) col = ink;
		vec2 s = m / 0.4;
		if (length(s * vec2(1.0, 1.1) - vec2(0.0, 0.15)) < 0.85 || abs(s.x) < 0.45 && s.y > -1.0 && s.y < 0.0) {
			col = ink;
			if (length(vec2(abs(s.x) - 0.36, s.y - 0.1)) < 0.23 || abs(s.x) < 0.09 && abs(s.y + 0.3) < 0.13 || s.y < -0.62 && fract(s.x * 4.0) < 0.35) col = paper;
		}
	} else {
		float row = floor((0.82 - y) * 6.0);
		float v = fract((0.82 - y) * 6.0);
		if (u > 0.14 && u < 0.88 && row >= 0.0 && row < 9.0 && v > 0.3 && v < 0.72 && hash(vec2(floor(u * 26.0), row)) > 0.24 && !(row > 7.0 && u > 0.6)) col = ink;
		if (u < 0.32 && u > 0.14 && row < 2.0) col = abs(u - 0.23) < 0.045 && abs(y - 0.65) < 0.08 ? paper : (burn > 0.5 ? c1.rgb : vec3(0.7, 0.16, 0.2));
	}
	// Les feuilles tournent à toute vitesse, puis s'arrêtent à la bonne page.
	if (t > 0.24 && t < 0.78) {
		float k = fract((t - 0.24) * 5.6);
		float tip = cos(k * 3.14159265);
		float at = q.x / max(0.01, open * 0.94);
		if (tip > 0.0 ? (at > 0.0 && at < tip) : (at < 0.0 && at > tip)) {
			float lift = abs(at / max(0.02, abs(tip)));
			col = mix(vec3(0.99, 0.96, 0.84), vec3(0.6, 0.55, 0.48), cut(lift * 0.6 * sin(k * 3.14159265) + (tip < 0.0 ? 0.25 : 0.0), 4.0));
			if (lift > 0.93) col = vec3(0.12, 0.1, 0.1);
		}
	}
	return vec4(col * (1.0 + 0.25 * burn * step(0.9, fract(q.y * 0.5 - t * 1.2))), 1.0);
}

vec4 flesh(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.5);
	float beat = 0.5 + 0.5 * sin(t * 9.0 - r * 7.0);
	float front = min(1.0, t * 4.5) * (0.86 + 0.05 * noise(vec2(a * 4.0, t * 1.2))) * (0.6 + 0.4 * fade);
	if (r > front) {
		// Une couronne de crocs, pointes vers le dehors.
		float tooth = abs(fract(a / 6.2831853 * 34.0) - 0.5) * 2.0;
		return r < front + 0.13 * (1.0 - tooth) ? vec4(tooth < 0.35 ? vec3(0.96, 0.92, 0.8) : vec3(0.66, 0.6, 0.54), fade) : vec4(0.0);
	}
	if (r > front - 0.05) return vec4(0.28, 0.02, 0.08, fade);
	vec4 v = voronoi(p * 1.15 + 6.0);
	vec2 d = p - (v.zw - 6.0) / 1.15;
	float k = hash(floor(v.zw * 29.0));
	float gap = v.y - v.x;
	vec3 col = mix(c1.rgb * 0.55, c1.rgb, cut(gap * 0.9 + 0.25 * noise(p * 5.0) + 0.12 * beat, 4.0));
	if (gap < 0.09) col = vec3(0.24, 0.02, 0.08);
	if (k > 0.42) {
		// Un œil par bourrelet, ou presque ; ils fixent le centre et clignent.
		float lid = smoothstep(0.25 + 0.35 * k, 0.45 + 0.35 * k, t) * (1.0 - exp(-pow((fract(t * 0.55 + k * 3.0) - 0.5) / 0.05, 2.0))) * fade;
		vec2 e = d / vec2(0.27, 0.17 * max(0.02, lid));
		float o = length(e);
		if (o < 1.35 && lid > 0.05) col = vec3(0.2, 0.0, 0.06);
		if (o < 1.0) {
			vec2 look = d + 0.07 * normalize(p + 0.001);
			float i = length(look);
			col = i < 0.035 || (abs(look.x) < 0.025 && i < 0.09) ? vec3(0.02, 0.0, 0.03) : (i < 0.11 ? c2.rgb : vec3(0.98, 0.94, 0.86));
		}
	}
	return vec4(col, fade);
}

vec4 quicksand(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.45);
	float edge = min(1.0, t * 6.0) * (0.9 + 0.09 * noise(vec2(cos(a), sin(a)) * 3.0 + 5.0));
	if (r > edge) return vec4(0.0);
	if (r > edge - 0.04) return vec4(c2.rgb, fade);
	// Dunes en spirale, avalées par le centre.
	float lg = log(max(r, 0.05));
	float dune = 0.5 + 0.5 * sin(lg * 13.0 + a * 3.0 + t * 11.0 + 1.6 * noise(p * 1.6));
	vec3 col = mix(vec3(0.1, 0.04, 0.2), c1.rgb, cut(dune * 0.85 + 0.12 * noise(p * 6.0), 5.0) * (0.45 + 0.55 * r));
	if (dune > 0.95) col = c2.rgb;
	if (hash(vec2(floor(a * 14.0), floor(lg * 9.0 + t * 8.0))) > 0.93) col = mix(c2.rgb, vec3(1.0), 0.5);
	if (r < 0.13) col = vec3(0.02, 0.0, 0.05);
	return vec4(col, 0.95 * fade);
}

// Un brin d'entrelacs : 2 au cœur, 1 au bord, 0 dehors.
float strand(float d, float w) {
	return step(abs(d), w) + step(abs(d), w * 0.55);
}

vec4 knot(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.45);
	if (r > min(1.0, t * 9.0)) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.04, 0.01, 0.1), c1.rgb * 0.4, cut(noise(p * 2.0 + t * 0.6), 4.0)), 0.6 * fade);
	for (int i = 0; i < 3; i++) {
		// Trois tresses emboîtées, chacune tourne à contresens de sa voisine.
		float n = i == 0 ? 9.0 : (i == 1 ? 6.0 : 3.0);
		float mid = i == 0 ? 0.84 : (i == 1 ? 0.55 : 0.26);
		float amp = i == 0 ? 0.075 : (i == 1 ? 0.1 : 0.12);
		float w = i == 0 ? 0.034 : 0.036;
		float b = a + t * (i == 1 ? -1.5 : 1.2);
		float s1 = strand(r - mid - amp * sin(n * b), w);
		float s2 = strand(r - mid + amp * sin(n * b), w);
		// L'un passe dessus, puis dessous.
		float top = cos(n * b) > 0.0 ? 1.0 : 0.0;
		float over = mix(s2, s1, top);
		float under = mix(s1, s2, top);
		float s = over > 0.5 ? over : under;
		float run = step(0.82, fract(b * n / 6.2831853 * 0.5 - t * 1.4));
		if (s > 1.5) res = vec4(mix(c1.rgb * 1.2, c2.rgb, max(run, over > 0.5 ? 0.35 : 0.0)), fade);
		else if (s > 0.5) res = vec4(0.05, 0.01, 0.12, fade);
	}
	if (abs(r - 0.97) < 0.018) res = vec4(c2.rgb, fade);
	return res;
}

vec4 faces(vec2 p, float rad) {
	float r = length(p) / rad;
	float fade = fade_out(0.6);
	float ragged = min(1.0, t * 4.5) - 0.1 * noise(p * 2.4 + 3.0);
	if (r > ragged) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.03, 0.02, 0.08), c1.rgb * 0.5, cut(noise(p * 1.8 + vec2(sin(t), t * 1.5)), 4.0)), 0.88 * fade);
	vec2 q = p * 1.02;
	q.x += 0.5 * mod(floor(q.y), 2.0);
	vec2 id = floor(q);
	vec2 l = fract(q) - 0.5;
	float h = hash(id + 3.0);
	l.x += 0.06 * sin(t * 7.0 + h * 20.0);
	// Un visage par case ; le cri part du centre et gagne le bord.
	float cry = 0.5 + 0.5 * sin(t * 8.0 - r * 9.0 + h * 1.5);
	float head = length(vec2(l.x * (l.y < 0.0 ? 1.35 - 0.5 * l.y : 1.25), l.y - 0.02));
	if (head < 0.45 && h > 0.12) {
		vec3 col = mix(c1.rgb * 0.8, c2.rgb, cut(0.85 - l.x * 0.9 + l.y * 0.5 - head, 4.0));
		if (head > 0.4) col = c1.rgb * 0.45;
		if (length(vec2(abs(l.x) - 0.14, (l.y - 0.09) * 0.75)) < 0.085) col = vec3(0.02, 0.01, 0.05);
		if (length(vec2(l.x * 1.4, (l.y + 0.19) / (0.35 + 1.1 * cry))) < 0.11) col = vec3(0.02, 0.01, 0.05);
		res = vec4(col, fade);
	}
	if (r > ragged - 0.035) res = vec4(c2.rgb, fade);
	return res;
}

vec4 culture(vec2 p, float rad) {
	float r = length(p) / rad;
	float fade = fade_out(0.45);
	float gen = floor(clamp((t + 0.02) / 0.17, 0.0, 3.0)); // les cellules se divisent à chaque génération
	float front = min(1.0, 0.45 + 0.19 * gen) * min(1.0, t * 12.0);
	float wob = r + 0.05 * sin(atan(p.y, p.x) * 7.0 + t * 5.0);
	if (wob > front) return vec4(0.0);
	if (wob > front - 0.06) return vec4(wob > front - 0.025 ? c1.rgb * 0.5 : c2.rgb, fade);
	vec4 v = voronoi(p * (0.8 + 0.6 * gen) + vec2(0.3 * sin(t * 3.0), 5.0 + 0.2 * cos(t * 4.0)));
	float gap = v.y - v.x;
	vec3 col = mix(c1.rgb * 0.35, c1.rgb * 0.95, cut(gap * 1.1 + 0.1, 4.0));
	if (gap < 0.1) col = c2.rgb;
	if (v.x < 0.2) col = v.x < 0.11 ? vec3(0.03, 0.07, 0.01) : c1.rgb * 0.45;
	if (v.x < 0.05) col = c2.rgb;
	return vec4(col, 0.92 * fade);
}

vec4 street(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.5);
	if (r + 0.13 * noise(vec2(cos(a), sin(a)) * 4.0) > min(1.0, t * 3.0)) return vec4(0.0);
	float beat = 0.5 + 0.5 * sin(t * 6.2831853 - r * 5.0);
	// Bouche d'égout : une grille d'où remonte la lueur.
	if (r < 0.2) {
		if (r > 0.165) return vec4(0.3, 0.32, 0.34, fade);
		bool bar = fract(p.x * 4.5) < 0.42 || abs(p.y) < 0.05;
		return vec4(bar ? vec3(0.16, 0.17, 0.2) : mix(c1.rgb, c2.rgb, beat), fade);
	}
	vec4 v = voronoi(p * 2.3 + 20.0);
	float gap = v.y - v.x;
	float k = hash(floor(v.zw * 13.0));
	float slime = noise(p * 1.1 + 9.0) + 0.16 * beat - 0.35 * r;
	vec3 col = mix(vec3(0.1, 0.11, 0.13), vec3(0.4, 0.42, 0.4), cut(0.2 + 0.4 * k + 0.35 * gap + 0.25 * (noise(p * 8.0) - 0.5), 5.0));
	if (gap < 0.12) col = mix(c1.rgb * 0.4, c1.rgb * 1.1, step(0.55, beat));
	if (slime > 0.44) {
		col = mix(c1.rgb * 0.4, c1.rgb, cut(slime * 1.4 - 0.2, 4.0));
		if (slime < 0.47) col = c2.rgb;
		vec2 b = floor(p * 5.0);
		if (hash(b + floor(t * 3.0 + hash(b) * 3.0)) > 0.94 && length(fract(p * 5.0) - 0.5) < 0.42) col = c2.rgb;
	}
	return vec4(col, 0.92 * fade);
}

vec4 acid(vec2 p, float rad) {
	float a = atan(p.y, p.x);
	float r = length(p) / rad;
	float fade = fade_out(0.5);
	float spike = pow(abs(sin(a * 3.5 + power * 7.0)), 6.0) * 0.34 + 0.24 * noise(vec2(cos(a), sin(a)) * 3.5 + power * 9.0);
	float edge = min(1.0, t * 12.0) * (0.42 + spike);
	if (r > edge) return vec4(0.0);
	if (r > edge - 0.07) return vec4(c2.rgb, fade);
	float n = noise(p * 4.0 - vec2(0.0, t * 0.8));
	vec3 col = mix(vec3(0.05, 0.08, 0.02), c1.rgb, cut(n, 4.0));
	if (length(fract(p * 3.0 + n) - 0.5) < 0.17 * (0.5 + 0.5 * sin(t * 9.0 + n * 20.0))) col = c2.rgb;
	return vec4(col, 0.95 * fade);
}

vec4 biohazard(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.5);
	if (r > min(1.0, t * 8.0)) return vec4(0.0);
	float pulse = 0.5 + 0.5 * sin(t * 13.0 - r * 4.0);
	if (r > 0.86) {
		// Bande de chantier, jaune et noire, qui défile.
		if (r > 0.98 || r < 0.88) return vec4(0.04, 0.03, 0.02, fade);
		return vec4(fract(a * 3.8197186 + r * 3.0 + t * 0.7) < 0.5 ? vec3(1.0, 0.82, 0.16) : vec3(0.06, 0.05, 0.04), fade);
	}
	vec4 res = vec4(mix(vec3(0.08, 0.01, 0.04), c1.rgb * 0.55, cut(noise(p * 2.6 + t * 0.5) * (1.1 - 0.5 * r), 4.0)), 0.9 * fade);
	float turn = 0.5 * t;
	vec2 q = vec2(cos(turn) * p.x + sin(turn) * p.y, cos(turn) * p.y - sin(turn) * p.x) / rad;
	bool ink = false;
	bool slit = false;
	for (int i = 0; i < 3; i++) {
		float b = 1.5707963 + 2.0943951 * float(i);
		vec2 d = vec2(cos(b), sin(b));
		float along = dot(q, d);
		float side = abs(dot(q, vec2(-d.y, d.x)));
		if (length(q - d * 0.36) < 0.37 && length(q - d * 0.47) > 0.285) ink = true;
		if (along > 0.0 && along < 0.24 && side < 0.022) slit = true;
		if (along > 0.6 && side < 0.09) slit = true;
	}
	float ring = abs(length(q) - 0.36);
	if (ring < 0.075) ink = false;
	if (ring < 0.04) ink = true;
	if (length(q) < 0.085) slit = true;
	if (ink && !slit) res = vec4(mix(c1.rgb * 1.1, c2.rgb, cut(pulse, 4.0)), fade);
	return res;
}

vec4 pond(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.4);
	float edge = min(1.0, t * 8.0) * (0.88 + 0.1 * noise(vec2(cos(a), sin(a)) * 2.6 + 8.0));
	if (r > edge) return vec4(0.0);
	if (r > edge - 0.045) return vec4(c1.rgb * 1.1, fade);
	// Ronds dans l'eau, partis de quatre lignes.
	float h = 0.0;
	for (int i = 0; i < 4; i++) {
		float b = float(i) * 2.4;
		vec2 s = vec2(cos(b), sin(b)) * rad * (0.18 + 0.14 * float(i));
		float d = length(p - s);
		h += sin(d * 13.0 - t * 17.0) * exp(-d * 1.4);
	}
	vec3 col = mix(vec3(0.02, 0.02, 0.08), c1.rgb * 0.75, cut(0.42 + 0.34 * h + 0.18 * (noise(p * 3.0 + t) - 0.5), 5.0));
	if (h > 0.62) col = c2.rgb;
	return vec4(col, 0.92 * fade);
}

// Coup d'épée du Chevalier de la mort : croissant balayé devant lui. power : -1 revers, 1 coup droit, 2 coup de bourreau.
vec4 slash(vec2 p, float rad) {
	p.x *= sign(power);
	float r = length(p) / rad;
	float a = atan(p.x, p.y);
	float span = power > 1.5 ? 0.62 : 1.45;
	float head = mix(-span, span, clamp(t / 0.09, 0.0, 1.0));
	if (a > head || a < -span || r > 0.96) return vec4(0.0);
	float lens = sqrt(max(0.0, 1.0 - a * a / (span * span)));
	float inner = 0.95 - (power > 1.5 ? 0.78 : 0.5) * lens;
	if (r < inner) return vec4(0.0);
	float v = (r - inner) / max(0.001, 0.95 - inner);
	float old = clamp((t - 0.05) / (dur - 0.05), 0.0, 1.0);
	float grain = noise(vec2(a * 2.2 + 5.0, r * 17.0));
	float left = v * 0.75 + grain * 0.45 - old * 1.25 - 0.18 * (head - a) / span;
	if (left < 0.05) return vec4(0.0);
	float tone = cut(left * 1.15, 5.0);
	vec3 col = mix(c1.rgb * 0.8, c2.rgb, tone);
	if (v > 0.86 && old < 0.55) col = vec3(1.0);
	return vec4(col * 1.5, 0.35 + 0.6 * tone);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	vec4 c;
	if (mode == 0) c = abyss(p, size.x * 0.5 / 1.35);
	else if (mode == 1) c = rift(p, size);
	else if (mode == 2) c = rot(p, size.x * 0.5, true);
	else if (mode == 3) c = rot(p, size.x * 0.5, false);
	else if (mode == 4) c = pool(p, size.x * 0.5);
	else if (mode == 5) c = graveyard(p, size.x * 0.5);
	else if (mode == 6) c = pavement(p, size.x * 0.5);
	else if (mode == 7) c = styx(p, size.x * 0.5);
	else if (mode == 8) c = mandala(p, size.x * 0.5);
	else if (mode == 9) c = serpent(p, size.x * 0.5);
	else if (mode == 10) c = reap(p, size.x * 0.5);
	else if (mode == 11) c = verdict(p, size.x * 0.5);
	else if (mode == 12) c = crater(p, size.x * 0.5);
	else if (mode == 13) c = shadow(p);
	else if (mode == 14) c = tear(p, size);
	else if (mode == 15) c = whirl(p, size.x * 0.5);
	else if (mode == 16) c = veins(p, size.x * 0.5);
	else if (mode == 17) c = field(p, size.x * 0.5);
	else if (mode == 18) c = script(p, size.x * 0.5);
	else if (mode == 19) c = crystal(p, size.x * 0.5);
	else if (mode == 20) c = ritual(p, size.x * 0.5);
	else if (mode == 21) c = charnel(p, size.x * 0.5);
	else if (mode == 22) c = grave(p, size);
	else if (mode == 23) c = mark(p, size.x * 0.5);
	else if (mode == 24) c = claws(p, size.x * 0.5);
	else if (mode == 25) c = toll(p, size.x * 0.5);
	else if (mode == 26) c = plates(p, size.x * 0.5);
	else if (mode == 27) c = runes(p, size.x * 0.5);
	else if (mode == 28) c = book(p, size);
	else if (mode == 29) c = flesh(p, size.x * 0.5);
	else if (mode == 30) c = quicksand(p, size.x * 0.5);
	else if (mode == 31) c = knot(p, size.x * 0.5);
	else if (mode == 32) c = faces(p, size.x * 0.5);
	else if (mode == 33) c = culture(p, size.x * 0.5);
	else if (mode == 34) c = street(p, size.x * 0.5);
	else if (mode == 35) c = acid(p, size.x * 0.5);
	else if (mode == 36) c = biohazard(p, size.x * 0.5);
	else if (mode == 37) c = pond(p, size.x * 0.5);
	else c = slash(p, size.x * 0.5);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
