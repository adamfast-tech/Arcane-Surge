// Décors de sorts, suite (NecroSig2). Même contrat que spell_ground.gdshader ; 60 à 63, 66 et 68 se posent sur un panneau dressé.
// mode : 40 entaille, 41 couture, 42 cachot, 43 cyclone, 44 scène de théâtre, 45 vévé, 46 terre flétrie, 47 sceau tamponné, 48 fosse creusée,
// 49 jardin des morts, 50 pavage d'os, 51 sang bouillant, 52 goutte et croix, 53 éclaboussure, 54 océan, 55 trait d'encre, 56 déferlante,
// 57 puits de gravité, 58 étoile noire, 59 nuit étoilée, 60 trou noir, 61 éclipse, 62 dôme de nuit,
// 63 seuil des Enfers, 64 route des morts, 65 sable de tambour, 66 œil maudit, 67 terre regardée, 68 regard, 69 dalle d'autel.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform int mode = 40;
uniform vec2 size = vec2(4.0);
uniform float t = 0.0;
uniform float dur = 5.0;
uniform float power = 1.0;
uniform vec4 c1 : source_color = vec4(0.5, 0.2, 0.9, 1.0);
uniform vec4 c2 : source_color = vec4(0.9, 0.8, 1.0, 1.0);

const float TEXELS = 15.0;
const float TURN = 6.2831853;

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

// Bruit qui boucle en x (coordonnées polaires).
float noisep(vec2 p, float per) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, per);
	float x1 = mod(i.x + 1.0, per);
	return mix(mix(hash(vec2(x0, i.y)), hash(vec2(x1, i.y)), f.x), mix(hash(vec2(x0, i.y + 1.0)), hash(vec2(x1, i.y + 1.0)), f.x), f.y);
}

float cut(float v, float n) {
	return floor(clamp(v, 0.0, 0.999) * n) / (n - 1.0);
}

float fade_out(float span) {
	return 1.0 - smoothstep(dur - span, dur, t);
}

// Distance de p au segment ab.
float seg(vec2 p, vec2 a, vec2 b) {
	return length(p - mix(a, b, clamp(dot(p - a, b - a) / dot(b - a, b - a), 0.0, 1.0)));
}

// Écart entre les deux germes les plus proches : 0 sur une fissure.
float cracks(vec2 p) {
	vec2 g = floor(p);
	vec2 best = vec2(9.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = g + vec2(float(x), float(y));
			float d = length(p - c - 0.5 - 0.7 * (vec2(hash(c), hash(c + 17.0)) - 0.5));
			if (d < best.x) best = vec2(d, best.x);
			else if (d < best.y) best.y = d;
		}
	}
	return best.y - best.x;
}

vec4 gash(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float open = min(1.0, t * 5.0);
	float old = clamp(t / dur, 0.0, 1.0);
	// Quatre entailles croisées, de longueurs inégales, encore brûlantes au cœur.
	float ray = abs(fract(a * 8.0 + 0.2) - 0.5) / 8.0 * TURN * r;
	float len = 0.62 + 0.38 * hash(vec2(floor(a * 8.0 + 0.2), 3.0));
	float w = 0.13 * (1.0 - r / (len * open + 0.001)) + 0.02 * (noise(p * 9.0) - 0.5);
	if (r < len * open && ray < w) return vec4(ray < w * 0.55 ? mix(c2.rgb * 1.5, vec3(0.03, 0.01, 0.05), smoothstep(0.1, 0.6, old + r * 0.4)) : vec3(0.05, 0.03, 0.06), fade_out(0.4));
	if (r < len * open && ray < w + 0.045) return vec4(vec3(0.5, 0.45, 0.42) * (0.6 + 0.6 * step(0.0, p.y)), fade_out(0.4));
	if (r < 0.95 && hash(floor(p * 8.0)) > 0.95) return vec4(c1.rgb * 0.9, fade_out(0.4)); // esquilles
	return vec4(0.0);
}

vec4 seam(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float front = box.y * clamp(t / 0.42, 0.0, 1.0);
	if (y > front) return vec4(0.0);
	float zig = (abs(fract(y * 0.62) - 0.5) - 0.25) * 0.9 + 0.12 * (noise(vec2(y * 3.0, 2.0)) - 0.5);
	float x = abs(p.x - zig * box.x * 0.5);
	float w = box.x * 0.17 * (0.5 + 0.5 * y / box.y) * fade_out(0.4) * smoothstep(0.0, 1.0, (front - y) * 1.6);
	float near = exp(-pow((front - y) / 1.3, 2.0));
	if (x < w) return vec4(mix(mix(vec3(0.03, 0.0, 0.06), c1.rgb, cut(1.0 - x / w, 4.0) * (0.45 + 0.35 * sin(t * 9.0 - y * 2.0))), c2.rgb * 1.5, near), 1.0);
	if (x < w + 0.09) return vec4(vec3(0.62, 0.56, 0.5) * (p.x > zig ? 0.6 : 1.0), fade_out(0.3));
	float side = abs(fract(y * 1.24 + 0.2) - 0.5);
	if (x < w + 0.55 && side < 0.09 * (1.0 - (x - w) / 0.55)) return vec4(0.03, 0.01, 0.05, fade_out(0.3));
	return vec4(0.0);
}

vec4 cell(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float fade = fade_out(0.35);
	if (r > min(1.0, t * 9.0)) return vec4(0.0);
	if (r > 0.86) {
		// Margelle de pierres taillées.
		float s = fract(a * 22.0);
		if (s < 0.1 || r < 0.88 || r > 0.985) return vec4(0.03, 0.02, 0.05, fade);
		return vec4(mix(vec3(0.24, 0.21, 0.3), vec3(0.44, 0.4, 0.5), cut(hash(vec2(floor(a * 22.0), 5.0)) * 0.7 + 0.3 * step(0.93, r), 4.0)), fade);
	}
	vec2 g = p * vec2(1.1, 1.5) + vec2(0.5 * mod(floor(p.y * 1.5), 2.0), 0.0);
	vec3 col = mix(vec3(0.06, 0.05, 0.1), vec3(0.15, 0.13, 0.21), cut(hash(floor(g)) * 0.7 + 0.3 * noise(p * 5.0), 4.0));
	if (fract(g.x) < 0.05 || fract(g.y) < 0.07) col = vec3(0.02, 0.01, 0.04);
	// Les jours comptés à la craie, gravés un à un.
	vec2 m = p / vec2(0.72, 0.62) + vec2(0.5, 0.5);
	vec2 id = floor(m);
	vec2 f = fract(m);
	float when = 0.12 + 0.14 * mod(id.x * 3.0 + id.y * 5.0 + 40.0, 13.0);
	float n = floor((t - when) / 0.05);
	if (n >= 0.0 && f.y > 0.2 && f.y < 0.8) {
		float k = floor((f.x - 0.14) / 0.18);
		if (k >= 0.0 && k < 4.0 && k <= n && fract((f.x - 0.14) / 0.18) < 0.4) col = c2.rgb * 0.95;
		if (n >= 4.0 && abs(f.y - 0.16 - f.x * 0.68) < 0.08 && f.x < 0.9) col = c1.rgb;
	}
	return vec4(col, 0.94 * fade);
}

vec4 cyclone(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float live = min(1.0, t * 4.0) * fade_out(0.4);
	if (r > live) return vec4(0.0);
	float s = noisep(vec2((a / TURN + 0.42 * log(max(r, 0.04)) + t * 0.9) * 10.0, r * 5.0 - t * 1.5), 10.0);
	float arm = 0.5 + 0.5 * sin(a * 3.0 + 5.5 * log(max(r, 0.04)) + t * 15.0);
	float v = arm * 0.55 + s * 0.6 - 0.35 * r;
	if (v < 0.4) return vec4(0.05, 0.04, 0.06, 0.55 * (1.0 - r));
	vec3 col = mix(c1.rgb * 0.45, c2.rgb, cut(v * 1.15 - 0.25, 5.0));
	return vec4(col, 0.35 + 0.5 * cut(v, 4.0));
}

vec4 stage(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float fade = fade_out(0.4);
	float open = min(1.0, t * 7.0);
	float hem = 0.93 + 0.05 * abs(sin(a * 11.0));
	if (r > hem * open) return vec4(0.0);
	if (r > 0.82 * open) {
		// Rideau plissé, galon d'or.
		if (r < 0.845 * open || r > (hem - 0.03) * open) return vec4(vec3(0.95, 0.72, 0.28), fade);
		return vec4(mix(c1.rgb * 0.3, c1.rgb, cut(0.5 + 0.5 * sin(a * 44.0), 4.0)), fade);
	}
	float plank = floor(p.y * 2.6);
	float x = p.x + hash(vec2(plank, 1.0)) * 2.0;
	vec3 col = mix(vec3(0.17, 0.1, 0.11), vec3(0.36, 0.23, 0.2), cut(0.3 + 0.35 * hash(vec2(plank, floor(x * 0.7))) + 0.35 * noise(vec2(x * 1.5, p.y * 14.0)), 4.0));
	if (fract(p.y * 2.6) < 0.1 || fract(x * 0.7) < 0.03) col = vec3(0.05, 0.03, 0.05);
	// Poursuite : le rond de lumière cherche les pantins.
	vec2 q = p - vec2(0.45 * sin(t * 5.0), 0.15 * cos(t * 3.7)) * rad;
	float lit = 1.0 - smoothstep(0.42, 0.5, length(q) / rad);
	col = mix(col * 0.6, col * 1.5 + c2.rgb * 0.3, lit);
	return vec4(col, 0.97 * fade);
}

vec4 veve(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	float fade = fade_out(0.5);
	if (r > 1.0) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.05, 0.0, 0.05), c1.rgb * 0.5, cut((1.0 - r) * (0.6 + 0.4 * noise(p * 2.0 + t)), 5.0)), 0.8 * fade * step(r, t * 6.0));
	vec2 m = vec2(abs(q.x), q.y);
	float w = 9.0;
	// Cœur, croix, piques, cercles et étoiles : tracés à la farine, du centre vers le bord.
	vec2 h = vec2(m.x, m.y + 0.08);
	w = min(w, abs(length(h - vec2(0.17, 0.14)) - 0.2) + (h.y < 0.1 ? 0.08 : 0.0));
	w = min(w, seg(h, vec2(0.345, 0.05), vec2(0.0, -0.4)));
	w = min(w, seg(m, vec2(0.0, -0.82), vec2(0.0, 0.8)));
	w = min(w, seg(m, vec2(0.0, 0.0), vec2(0.82, 0.0)));
	w = min(w, seg(m, vec2(0.36, 0.34), vec2(0.62, 0.6)));
	w = min(w, seg(m, vec2(0.36, -0.36), vec2(0.62, -0.6)));
	w = min(w, abs(length(m - vec2(0.82, 0.0)) - 0.08));
	w = min(w, abs(length(q - vec2(0.0, 0.84)) - 0.08));
	w = min(w, abs(length(q + vec2(0.0, 0.84)) - 0.08));
	for (int i = 0; i < 2; i++) {
		vec2 s = m - vec2(0.62, i == 0 ? 0.6 : -0.6);
		w = min(w, min(seg(s, vec2(-0.1, 0.0), vec2(0.1, 0.0)), min(seg(s, vec2(0.0, -0.1), vec2(0.0, 0.1)), seg(s, vec2(-0.07, -0.07), vec2(0.07, 0.07)))));
	}
	w = min(w, abs(r - 0.965));
	float grain = 0.6 + 0.7 * noise(p * 11.0);
	if (w < 0.026 * grain && r < t * 3.2) res = vec4(mix(c2.rgb, vec3(1.0), 0.4) * (0.85 + 0.35 * sin(t * 10.0 - r * 9.0)), fade);
	return res;
}

vec4 withered(vec2 p, float rad) {
	float r = length(p) / rad;
	float edge = min(1.0, t * 6.0) * (0.75 + 0.3 * noise(p * 3.0 + power * 9.0));
	float fade = fade_out(0.4);
	if (r > edge) return vec4(0.0);
	vec3 col = mix(vec3(0.13, 0.11, 0.13), vec3(0.36, 0.32, 0.34), cut(noise(p * 4.0 + power) + 0.2 * (1.0 - r), 4.0));
	if (cracks(p * 2.8 + power * 7.0) < 0.09) col = mix(vec3(0.03, 0.01, 0.05), c1.rgb, 0.4 + 0.4 * sin(t * 6.0 + r * 8.0));
	// Pétales tombés.
	vec2 g = p * 3.4 + power * 3.0;
	if (hash(floor(g)) > 0.72 && length((fract(g) - 0.5) * vec2(1.0, 1.7)) < 0.34 && t > 0.7) col = mix(c2.rgb, c1.rgb * 0.5, smoothstep(0.8, 1.7, t));
	return vec4(col, 0.93 * fade);
}

vec4 seal(vec2 p, float rad) {
	float s = t - power;
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	if (s < 0.0) return vec4(0.01, 0.0, 0.03, r < 0.4 + 0.6 * t / power ? 0.45 : 0.0); // l'ombre du tampon qui tombe
	float fade = fade_out(0.6);
	float wet = exp(-s * 1.6);
	float drip = 0.97 + 0.05 * noisep(vec2(a * 40.0, 2.0), 40.0);
	if (r > drip) return vec4(c1.rgb * 0.7, step(0.955, hash(floor(p * 5.0))) * step(r, 1.0) * fade);
	vec3 ink = mix(c1.rgb, mix(c2.rgb, vec3(1.0), 0.6), clamp(wet + 0.25 + 0.2 * sin(t * 6.0 - r * 10.0), 0.0, 1.0));
	vec4 res = vec4(vec3(0.05, 0.01, 0.12) + c1.rgb * 0.22 * cut(noise(p * 3.0), 4.0), 0.82 * fade);
	bool on = abs(r - 0.945) < 0.018 || abs(r - 0.7) < 0.012 || abs(r - 0.66) < 0.006;
	if (r > 0.73 && r < 0.915) {
		float cel = fract(a + t * 0.03) * 20.0;
		vec2 g = vec2(floor(fract(cel) * 6.0), floor((r - 0.73) / 0.037));
		on = g.x > 0.5 && g.x < 4.5 && (g.x == 2.0 && hash(vec2(floor(cel), 9.0)) > 0.35 || hash(vec2(floor(cel) * 3.0 + g.x, g.y + 4.0)) > 0.6);
	}
	// Au centre, l'épée brisée de ceux qu'on affaiblit.
	vec2 q = p / rad;
	if (r < 0.62) {
		on = abs(q.x) < 0.035 && q.y > -0.56 && q.y < -0.36 || length(q - vec2(0.0, -0.56)) < 0.06 || abs(q.y + 0.34) < 0.035 && abs(q.x) < 0.2;
		float lip = -0.02 + 0.07 * (fract(q.x * 9.0) - 0.5);
		if (abs(q.x) < 0.085 && q.y > -0.31 && q.y < lip) on = abs(q.x) > 0.02;
		vec2 b = q - vec2(0.12, 0.25);
		b = vec2(b.x * 0.9 + b.y * 0.44, b.y * 0.9 - b.x * 0.44);
		if (abs(b.x) < min(0.085, (0.3 - b.y) * 0.5) && b.y > -0.16 + 0.07 * (fract(b.x * 9.0) - 0.5)) on = abs(b.x) > 0.02;
	}
	if (on) res = vec4(ink * 1.15, fade);
	if (noise(p * 6.0 + 3.0) > 0.86) res.a *= 0.3; // l'encre a manqué par endroits
	return res;
}

vec4 dug(vec2 p, vec2 box) {
	// Fosse à gauche du centre, déblais à droite ; elle se creuse coup après coup.
	float deep = clamp(floor(t + 0.45) / 4.0, 0.0, 1.0);
	float shut = fade_out(0.45);
	vec2 q = abs(p - vec2(-0.1, 0.0)) - vec2(0.62, 0.36 + 0.24 * deep) * shut * min(1.0, t * 5.0) + 0.09 * (noise(p * 6.0) - 0.5);
	float d = max(q.x, q.y);
	if (d < 0.0) {
		if (d > -0.09) return vec4(0.02, 0.01, 0.04, 1.0);
		if (p.y > 0.12 + 0.12 * deep) return vec4(mix(vec3(0.1, 0.07, 0.09), vec3(0.24, 0.17, 0.17), cut(noise(vec2(p.x * 3.0, p.y * 14.0)), 4.0)), 1.0); // couches de terre
		return vec4(mix(vec3(0.03, 0.01, 0.06), c1.rgb, cut(deep * (0.55 - d * 0.6) * (0.75 + 0.35 * sin(t * 5.0)) * noise(p * 3.0 - vec2(0.0, t * 3.0)) * 1.7, 5.0)), 1.0);
	}
	vec2 h = (p - vec2(1.25, 0.0)) / vec2(0.72, 0.5);
	float heap = length(h) + 0.35 * (noise(p * 5.0 + 3.0) - 0.5);
	if (heap < (0.35 + 0.65 * deep) * shut) return vec4(mix(vec3(0.15, 0.1, 0.1), vec3(0.46, 0.34, 0.29), cut(noise(p * 7.0) * (1.2 - 0.6 * heap) + 0.25 * h.y, 5.0)), 1.0);
	if (d < 0.16 && hash(floor(p * 9.0)) > 0.35) return vec4(0.27, 0.2, 0.19, shut);
	return vec4(0.0);
}

vec4 garden(vec2 p, float rad) {
	float r = length(p) / rad;
	float fade = fade_out(0.45);
	float edge = min(1.0, t * 2.6) * (0.9 + 0.12 * noise(p * 2.2));
	if (r > edge) return vec4(0.0);
	float row = fract(r * rad * 1.7);
	vec3 col = mix(vec3(0.07, 0.04, 0.07), vec3(0.23, 0.14, 0.16), cut(noise(p * 6.0) * 0.6 + 0.45 * abs(row - 0.5) * 2.0, 5.0));
	if (row < 0.1) col = vec3(0.03, 0.01, 0.04);
	vec2 g = floor(p * 3.6);
	float h = hash(g);
	vec2 f = fract(p * 3.6) - 0.5;
	f.x += 0.12 * sin(t * 2.5 + h * 9.0) * (f.y + 0.5);
	float up = clamp((t - 0.3 - h) * 2.5, 0.0, 1.0);
	if (h > 0.7 && f.y < -0.4 + 0.8 * up && abs(f.x) < 0.08) col = mix(c1.rgb * 0.5, c1.rgb, f.y + 0.6); // pousses
	if (h > 0.7 && h < 0.8 && up > 0.9 && length(f - vec2(0.0, 0.32)) < 0.2) col = c2.rgb;
	float vein = abs(noise(p * 1.5 + 4.0) - 0.5);
	if (vein < 0.02) col = c1.rgb * (0.8 + 0.4 * sin(t * 3.5 + r * 12.0));
	if (r > edge - 0.035) col = vec3(0.4, 0.29, 0.32);
	return vec4(col, 0.95 * fade);
}

vec4 ossuary(vec2 p, float rad) {
	float d = length(p);
	float r = d / rad;
	float fade = fade_out(0.45);
	if (r > min(1.0, t * 1.9)) return vec4(0.0);
	if (r > 0.965 || abs(r - 0.2) < 0.02) return vec4(vec3(0.85, 0.66, 0.3), fade);
	// Rangées de crânes et de fémurs, comme sous Paris.
	float ring = floor(d / 0.44);
	float n = floor(TURN * (ring + 0.5));
	float a = (atan(p.y, p.x) / TURN + 0.5) * n;
	vec2 q = vec2((fract(a) - 0.5) * TURN * d / n, (fract(d / 0.44) - 0.5) * 0.44);
	float wave = 0.72 + 0.28 * sin(t * 4.0 - d * 3.0);
	vec3 col = vec3(0.05, 0.03, 0.08);
	if (mod(ring, 2.0) < 0.5) {
		float k = length(q);
		if (k < 0.17) col = mix(vec3(0.5, 0.45, 0.4), vec3(0.88, 0.83, 0.7), cut(0.6 + q.y * 2.5 - q.x, 4.0));
		if (length(vec2(abs(q.x) - 0.065, q.y + 0.015)) < 0.05) col = mix(vec3(0.03, 0.0, 0.05), c1.rgb * 1.5, step(0.86, wave));
		if (abs(q.x) < 0.02 && abs(q.y + 0.09) < 0.02) col = vec3(0.03, 0.0, 0.05);
	} else {
		float s = mod(floor(a), 2.0) < 0.5 ? 1.0 : -1.0;
		vec2 e = vec2(q.x + s * q.y, q.y - s * q.x) * 0.7071;
		if (abs(e.y) < 0.045 && abs(e.x) < 0.19 || length(vec2(abs(e.x) - 0.17, abs(e.y) - 0.04)) < 0.05) col = vec3(0.74, 0.68, 0.56) * (e.y > 0.0 ? 1.0 : 0.7);
	}
	if (r < 0.18) col = mix(c1.rgb * 0.4, c2.rgb, cut(0.5 + 0.5 * sin(t * 6.0 - r * 40.0), 4.0));
	return vec4(col * (0.55 + 0.55 * wave), 0.96 * fade);
}

vec4 boil(vec2 p, float rad) {
	float a = atan(p.y, p.x) / TURN + 0.5;
	float open = min(1.0, t * 6.0) * fade_out(0.55);
	float r = length(p) / rad + 0.16 * (noisep(vec2(a * 9.0, t * 0.8), 9.0) - 0.5);
	if (r > open) return vec4(0.0);
	if (r > open - 0.05) return vec4(0.13, 0.0, 0.02, 0.95);
	float heat = smoothstep(0.1, 0.8, t);
	vec3 col = mix(c1.rgb * 0.3, c1.rgb, cut(noise(p * 2.4 + vec2(t * 1.4, -t)) * 0.7 + 0.3 * (1.0 - r) * heat, 4.0));
	for (int i = 0; i < 3; i++) {
		// Des bulles gonflent, brillent et crèvent.
		vec2 g = p * (1.3 + 0.8 * float(i)) + float(i) * 5.0;
		vec2 id = floor(g);
		float k = fract(t * (0.9 + 0.5 * heat) + hash(id + float(i)));
		vec2 q = fract(g) - 0.5 - 0.25 * (vec2(hash(id + 3.0), hash(id + 8.0)) - 0.5);
		float b = 0.36 * sqrt(k);
		float d = length(q);
		if (k > 0.88) {
			if (abs(d - b * 1.15) < 0.06) col = c2.rgb;
		} else if (d < b) {
			col = d > b - 0.07 ? c1.rgb * 1.5 : mix(c1.rgb * 0.75, c1.rgb * 1.2, step(q.y, 0.0));
			if (length(q - vec2(-0.35, 0.4) * b) < b * 0.3) col = c2.rgb;
		}
	}
	return vec4(col, 0.96);
}

vec4 donor(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	float fade = fade_out(0.4);
	if (r > min(1.0, t * 6.0)) return vec4(0.0);
	vec4 res = vec4(mix(vec3(0.09, 0.0, 0.03), c1.rgb * 0.55, cut(0.5 + 0.5 * sin(r * 26.0 + t * 12.0) - 0.35 * r, 4.0)), 0.75 * fade);
	if (abs(r - 0.95) < 0.025) res = vec4(c2.rgb, fade);
	// Une goutte, et la croix des soigneurs taillée dedans.
	float w = q.y < -0.1 ? sqrt(max(0.0, 0.1764 - (q.y + 0.1) * (q.y + 0.1))) : 0.42 * pow(max(0.0, 1.0 - (q.y + 0.1) / 0.78), 0.9);
	if (abs(q.x) < w) {
		bool plus = abs(q.x) < 0.07 && abs(q.y + 0.1) < 0.24 || abs(q.y + 0.1) < 0.07 && abs(q.x) < 0.24;
		res = vec4(plus ? mix(c2.rgb, vec3(1.0), 0.6) : c1.rgb * (0.85 + 0.4 * exp(-6.0 * fract(t * 1.6))), fade);
		if (abs(q.x) > w - 0.04) res.rgb = vec3(0.16, 0.0, 0.04);
	}
	return res;
}

vec4 splash(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float open = min(1.0, t * 9.0);
	float reach = 0.42 + 0.55 * pow(noisep(vec2(a * 14.0, power * 7.0), 14.0), 2.0) + 0.05 * sin(a * 60.0);
	float fade = fade_out(0.6);
	if (r > reach * open * (0.6 + 0.4 * fade)) return vec4(c1.rgb * 0.6, step(0.95, hash(floor(p * 6.0) + power)) * step(r, open * 0.95) * fade);
	float ring = 0.5 + 0.5 * sin(r * 30.0 - t * 16.0);
	vec3 col = mix(c1.rgb * 0.4, c1.rgb, cut(ring * exp(-t * 0.8) + 0.3, 4.0));
	if (r > reach * open - 0.06) col = vec3(0.17, 0.0, 0.04);
	if (ring > 0.95 && t < 0.7) col = c2.rgb;
	return vec4(col, 0.95 * fade);
}

vec4 sea(vec2 p, vec2 box) {
	vec2 q = p / (box * 0.5);
	float n = noise(p * 0.9 + vec2(t * 0.6, 0.0));
	float shore = length(q) + 0.12 * (n - 0.5);
	float front = -1.1 + 2.3 * smoothstep(0.0, 0.42, t) + 0.1 * sin(p.x * 1.6 + t * 4.0);
	float ebb = -1.15 + 2.3 * smoothstep(dur - 0.75, dur, t) + 0.1 * sin(p.x * 1.3 - t * 3.0);
	if (shore > 1.0 || q.y > front || q.y < ebb) return vec4(0.0);
	if (q.y > front - 0.05 || q.y < ebb + 0.03 || shore > 0.965) return vec4(mix(c2.rgb, vec3(1.0), 0.5), 0.97);
	float h = sin(p.y * 2.1 - t * 6.0 + 2.6 * noise(vec2(p.x * 0.7, t * 0.8)) + 0.5 * sin(p.x * 1.1)) * 0.5 + 0.5;
	h = h * 0.65 + 0.35 * noise(vec2(p.x * 1.7 + t, p.y * 3.4 - t * 2.0));
	vec3 col = mix(vec3(0.1, 0.0, 0.03), c1.rgb, cut(h * 1.05, 5.0));
	if (h > 0.8) col = c2.rgb;
	if (h > 0.74 && noise(p * 6.0) > 0.6) col = mix(c2.rgb, vec3(1.0), 0.4);
	// L'ombre de ce qui nage dessous, avant le bond.
	vec2 w = p - vec2(mix(-3.4, -2.2, t / 0.4), power);
	if (t < 0.45 && length(w * vec2(0.42, 1.2)) < 1.0) col *= 0.35;
	return vec4(col, 0.95);
}

vec4 ink(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float front = box.y * smoothstep(0.0, 0.4, t);
	float hw = box.x * 0.5;
	float bristle = noise(vec2(p.x * 13.0, y * 0.55 + 3.0));
	float wide = hw * (0.6 + 0.12 * noise(vec2(y * 1.8, 4.0)) + 0.2 * smoothstep(front - 1.6, front, y) * step(t, 0.5));
	if (y > front - 0.5 * bristle) return vec4(0.0);
	float x = abs(p.x);
	float dry = smoothstep(dur - 0.7, dur, t);
	if (noise(p * 4.0) * 0.7 + bristle * 0.3 < dry) return vec4(0.0);
	if (x > wide * (0.86 + 0.3 * bristle)) return vec4(0.03, 0.0, 0.07, step(0.93, hash(floor(p * 7.0))) * step(x, hw)); // éclaboussures
	vec3 col = mix(vec3(0.015, 0.0, 0.04), vec3(0.12, 0.05, 0.24), step(0.72, bristle));
	if (x > wide * 0.8) col = mix(c1.rgb, vec3(0.05, 0.0, 0.1), step(bristle, 0.45));
	// L'écriture s'allume derrière la plume, puis des yeux s'ouvrent dans l'encre.
	float cel = floor(y * 1.05);
	vec2 e = vec2(p.x / (wide * 0.72), (fract(y * 1.05) - 0.5) / 0.44);
	float lid = smoothstep(0.42 + 0.03 * cel, 0.56 + 0.03 * cel, t) * (1.0 - smoothstep(dur - 0.9, dur - 0.75, t));
	if (t > 0.9 && t < 1.0) lid *= 0.15;
	float almond = lid * (1.0 - e.x * e.x);
	if (lid < 0.05) {
		vec2 g = floor(vec2(p.x * 11.0, y * 11.0));
		if (x < wide * 0.55 && mod(g.y, 5.0) > 0.5 && hash(vec2(g.x, g.y)) > 0.55) col = mix(c1.rgb, c2.rgb, exp(-pow((front - y) / 2.0, 2.0)));
	} else if (abs(e.y) < almond) {
		vec2 look = vec2(0.3 * sin(t * 5.0 + cel), 0.0);
		float ir = length((e - look) * vec2(1.0, 0.9));
		col = ir < 0.16 ? vec3(0.0) : (ir < 0.48 ? mix(vec3(1.0, 0.85, 0.35), c1.rgb, cut(ir * 2.0, 4.0)) : c2.rgb);
	} else if (abs(e.y) < almond + 0.2) col = c1.rgb * 1.2;
	return vec4(col, 0.97);
}

vec4 surge(vec2 p, vec2 box) {
	vec2 q = p / (box * 0.5);
	float go = -1.0 + 2.0 * clamp(t / power, 0.0, 1.0);
	float crest = go - 0.16 * q.x * q.x + 0.05 * sin(p.x * 5.0 + t * 20.0);
	if (abs(q.x) > 0.98 - 0.1 * noise(vec2(p.y * 3.0, 1.0)) || q.y > crest) return vec4(0.0);
	float gap = crest - q.y;
	float left = 1.0 - smoothstep(0.0, 1.5, gap) - smoothstep(power, dur, t);
	float s = noise(vec2(p.x * 4.0, p.y * 0.9 - t * 2.0));
	if (gap < 0.06) return vec4(mix(c2.rgb, vec3(1.0), 0.6), 1.0);
	float v = left * 0.8 + s * 0.5 - 0.25;
	if (v < 0.12) return vec4(0.0);
	vec3 col = mix(vec3(0.02, 0.0, 0.06), c1.rgb, cut(s * left * 1.5, 5.0));
	if (s > 0.7 && gap < 0.7) col = c2.rgb;
	return vec4(col, clamp(v * 1.6, 0.0, 0.95));
}

vec4 well(vec2 p, float rad) {
	float r = length(p) / rad;
	float pull = smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(dur - 0.5, dur - 0.35, t));
	float live = min(1.0, t * 6.0) * fade_out(0.3);
	if (r > live) return vec4(0.0);
	// L'espace se creuse : le quadrillage plonge vers le centre.
	vec2 q = p * (1.0 + pull * 0.3 / max(0.06, r * r)) + p / max(length(p), 0.01) * t * 1.6 * pull;
	vec2 g = abs(fract(q * 1.35) - 0.5);
	float line = max(g.x, g.y);
	float near = 1.0 - smoothstep(0.12, 0.85, r);
	vec4 res = vec4(mix(vec3(0.03, 0.01, 0.09), vec3(0.0), near), 0.86);
	if (line > 0.43) res = vec4(mix(c1.rgb, c2.rgb, near), 1.0);
	if (r < 0.2 * pull) res = vec4(0.0, 0.0, 0.0, 1.0);
	else if (r < 0.25 * pull) res = vec4(1.0, 0.95, 1.0, 1.0);
	if (r > live - 0.03) res = vec4(c1.rgb, 0.9);
	return res;
}

vec4 burst(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float s = t - power;
	if (s < 0.0) {
		// La lumière s'effondre vers le centre.
		float ring = abs(r - (1.0 - t / power));
		float ray = abs(fract(a * 24.0) - 0.5);
		if (ring < 0.03) return vec4(c2.rgb, 1.0);
		if (ray < 0.12 && r > 1.0 - t / power && r < 1.25 - t / power) return vec4(mix(c1.rgb, c2.rgb, 0.5), 0.8);
		return vec4(0.0, 0.0, 0.02, 0.5 * step(r, 1.0) * t / power);
	}
	float id = floor(a * 18.0);
	float ray = abs(fract(a * 18.0) - 0.5) * 2.0;
	float len = (0.68 + 0.32 * hash(vec2(id, 7.0))) * (1.0 - exp(-s * 22.0) * cos(s * 26.0));
	float edge = len * (1.0 - ray * 0.62);
	float fade = fade_out(0.45);
	if (r < edge - 0.05) return vec4(mix(vec3(0.0), c1.rgb, cut(r * (0.35 + 0.25 * sin(t * 9.0 + id)), 5.0)), 0.97 * fade);
	if (r < edge) return vec4(mix(c1.rgb * 1.2, c2.rgb, exp(-s * 3.0)), fade);
	float w = s * 2.4;
	if (abs(r - w) < 0.03 && r < 1.0) return vec4(c2.rgb, 1.0 - w);
	return vec4(0.0);
}

vec4 night(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float live = min(1.0, t * 5.0) * (1.0 - smoothstep(dur - 0.5, dur, t));
	if (r > live) return vec4(0.0);
	if (r > live - 0.03) return vec4(mix(c2.rgb, vec3(1.0), 0.5), 1.0);
	float n = noise(p * 0.8 + t * 0.15) * 0.6 + noise(p * 2.0 - t * 0.2) * 0.4;
	vec3 col = mix(vec3(0.005, 0.0, 0.03), c1.rgb * 0.7, cut(max(0.0, n - 0.35) * 1.4, 5.0));
	vec2 g = floor(p * 4.0);
	float h = hash(g);
	vec2 f = abs(fract(p * 4.0) - 0.5);
	float tw = 0.5 + 0.5 * sin(t * 7.0 + h * 60.0);
	if (h > 0.86 && min(f.x, f.y) < 0.1 && max(f.x, f.y) < 0.18 + 0.3 * tw * step(0.95, h)) col = mix(c2.rgb, vec3(1.0), tw);
	// Croissant couché, et les douze heures de la nuit.
	vec2 q = p / rad;
	if (length(q) < 0.36 && length(q - vec2(0.13, 0.09)) > 0.3) col = mix(vec3(0.95, 0.92, 1.0), c2.rgb, 0.5 + 0.5 * sin(t * 3.0));
	float tick = abs(fract(a * 12.0 + 0.5) - 0.5) / 12.0 * TURN * r;
	if (r > 0.8 && r < 0.9 && tick < 0.02) col = c2.rgb;
	return vec4(col, 0.96);
}

vec4 hole(vec2 p, float rad) {
	vec2 q = p / rad;
	q = vec2(q.x * 0.97 - q.y * 0.24, q.y * 0.97 + q.x * 0.24);
	float r = length(q);
	vec4 res = vec4(0.0);
	// Lumière courbée au-dessus et au-dessous de l'ombre.
	if (r > 0.3 && r < 0.52) {
		float b = (1.0 - (r - 0.3) / 0.22) * (0.65 + 0.5 * noisep(vec2((atan(q.y, q.x) / TURN + 0.5 + t * 0.9) * 12.0, r * 9.0), 12.0));
		if (b > 0.22) res = vec4(mix(c1.rgb, c2.rgb, cut(b, 5.0)), 1.0);
	}
	if (r < 0.31) res = vec4(0.0, 0.0, 0.01, 1.0);
	if (abs(r - 0.32) < 0.022) res = vec4(1.0, 0.97, 1.0, 1.0);
	// Le disque passe devant l'ombre par le bas, derrière par le haut.
	vec2 e = vec2(q.x, q.y * 4.2);
	float d = length(e);
	if (d > 0.4 && d < 0.99 && (q.y < 0.02 || r > 0.33)) {
		float b = 1.0 - abs(d - 0.6) / 0.4;
		b *= 0.55 + 0.6 * noisep(vec2((atan(e.y, e.x) / TURN + 0.5 - t * (1.6 - d)) * 16.0, d * 7.0), 16.0);
		if (b > 0.2) res = vec4(mix(c1.rgb * 1.1, mix(c2.rgb, vec3(1.0), 0.5), cut(b * 1.1, 5.0)), 1.0);
	}
	return res;
}

vec4 eclipse(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	float a = atan(q.y, q.x) / TURN + 0.5;
	if (r < 0.44) {
		float n = noise(q * 7.0 + 2.0);
		return vec4(mix(vec3(0.0, 0.0, 0.015), c1.rgb * 0.35, cut(n * smoothstep(0.1, 0.44, r), 4.0)), 1.0);
	}
	if (r < 0.485) return vec4(1.0, 0.98, 1.0, 1.0);
	float ray = noisep(vec2((a + 0.03 * t) * 26.0, 1.0 + t * 1.2), 26.0) * 0.65 + noisep(vec2((a - 0.05 * t) * 9.0, 6.0 + t), 9.0) * 0.5;
	float v = ray * 1.25 - (r - 0.485) / 0.5;
	if (v < 0.08) return vec4(0.0);
	return vec4(mix(c1.rgb, mix(c2.rgb, vec3(1.0), 0.4), cut(v * 1.3, 5.0)), v > 0.3 ? 1.0 : 0.6);
}

vec4 dome(vec2 p, vec2 box) {
	// Demi-sphère vue de haut : ronde en haut, aplatie en bas.
	vec2 q = p / (box * 0.5);
	if (q.y < 0.0) q.y /= 0.7;
	float r = length(q);
	float open = 1.0 - exp(-t * 13.0) * cos(t * 15.0);
	if (r > min(1.0, open)) return vec4(0.0);
	if (r > open - 0.03 || r > 0.97) return vec4(mix(c2.rgb, vec3(1.0), 0.4), 1.0);
	float rim = smoothstep(0.62, 1.0, r);
	vec4 res = vec4(mix(vec3(0.0, 0.0, 0.02), c1.rgb, cut(rim * (0.6 + 0.4 * noise(p * 2.0 + t)), 5.0)), 0.8);
	vec2 g = floor(p * 5.0);
	if (hash(g) > 0.95 && length(fract(p * 5.0) - 0.5) < 0.22 + 0.15 * sin(t * 8.0 + hash(g) * 90.0)) res = vec4(c2.rgb, 1.0);
	// Des regards s'allument dans le noir, clignent, et se tournent vers la proie.
	for (int i = 0; i < 13; i++) {
		float fi = float(i);
		vec2 c = vec2((hash(vec2(fi, 1.0)) - 0.5) * 1.35, 1.1 * hash(vec2(fi, 2.0)) - 0.42);
		float big = 0.16 + 0.17 * hash(vec2(fi, 4.0));
		float k = t - 0.2 - 0.05 * fi;
		float lid = smoothstep(0.0, 0.08, k) * (1.0 - exp(-pow((fract(k * 0.9 + 0.35) - 0.5) / 0.05, 2.0)));
		vec2 e = (p - c * box * 0.5) / big;
		e.x = abs(e.x) - 1.15;
		e.y -= e.x * 0.35; // regard mauvais
		if (abs(e.x) < 0.85 && abs(e.y) < 0.62 * lid * (1.0 - e.x * e.x / 0.72)) res = vec4(abs(e.x) < 0.2 ? vec3(0.0) : mix(vec3(1.0, 0.9, 0.45), vec3(1.0, 0.35, 0.6), hash(vec2(fi, 6.0))), 1.0);
	}
	// L'aube le fend.
	float dawn = smoothstep(dur - 0.6, dur, t);
	if (dawn > 0.0 && cracks(p * 1.3) < 0.02 + 0.3 * dawn * dawn && r > 1.0 - dawn * 1.4) res = vec4(1.0, 0.95, 1.0, 1.0);
	return res;
}

// Vu par la porte : un brasier d'âmes, et les rangs qui avancent. power = instant de l'ouverture.
vec4 threshold(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float top = box.x * 0.5;
	float over = y - (box.y - top);
	if (over > 0.0 && length(vec2(p.x, over)) > top) return vec4(0.0);
	float n = noise(vec2(p.x * 1.6, y * 1.1 - t * 3.2)) * 0.6 + noise(vec2(p.x * 3.5 + 4.0, y * 2.4 - t * 5.5)) * 0.4;
	float glow = n + 0.55 - 0.5 * y / box.y;
	vec3 col = mix(vec3(0.01, 0.05, 0.05), c1.rgb, cut(glow, 5.0));
	if (glow > 0.95) col = c2.rgb;
	// Trois rangs de crânes casqués, de plus en plus proches.
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float near = fract((t - power) * 0.55 + fi / 3.0);
		float big = mix(0.22, 0.75, near);
		vec2 q = vec2(p.x / big + 0.5 * fi, (y - mix(1.7, 0.15, near)) / big - 0.12 * sin(t * 16.0 + fi * 2.0));
		vec2 c = vec2(fract(q.x) - 0.5, q.y - 0.5);
		float dark = step(length(c * vec2(1.0, 0.9)), 0.36) + step(abs(c.x), 0.42) * step(q.y, 0.18) + step(abs(abs(c.x) - 0.3 - 0.25 * max(0.0, c.y - 0.2)), 0.06) * step(0.1, c.y) * step(c.y, 0.55);
		if (dark > 0.0) col = mix(c1.rgb * 0.45, vec3(0.0, 0.015, 0.02), near);
		if (abs(abs(c.x) - 0.15) < 0.08 && abs(c.y - 0.02) < 0.07) col = c2.rgb * 1.3;
	}
	return vec4(col, 1.0);
}

// Dalle fendue, puis la lumière de la porte s'y couche et les sabots y laissent leur braise. power = instant de l'ouverture.
vec4 deadroad(vec2 p, vec2 box) {
	vec2 q = p / (box * 0.5);
	float r = length(q * vec2(0.95, 0.9)) + 0.09 * (noise(p * 1.4) - 0.5);
	float live = min(1.0, t * 5.0) * fade_out(0.6);
	if (r > live) return vec4(0.0);
	float down = (1.0 - q.y) * 0.5; // 0 au pied de la porte, 1 devant
	float open = smoothstep(power, power + 0.14, t) * (1.0 - smoothstep(dur - 1.0, dur - 0.7, t));
	float crack = cracks(p * 0.95);
	vec3 col = mix(vec3(0.05, 0.05, 0.08), vec3(0.13, 0.12, 0.17), cut(noise(p * 2.2), 4.0));
	float a = 0.86;
	if (crack < 0.07) col = mix(vec3(0.02, 0.0, 0.03), c1.rgb, 0.4 + 0.4 * sin(t * 5.0 + r * 9.0));
	float beam = (0.3 + 0.62 * down) * (1.0 + 0.05 * sin(t * 22.0)) - abs(q.x);
	if (open > 0.0 && beam > 0.0 && down < open * 1.05) {
		float slat = step(0.16, abs(fract(q.x / (0.3 + 0.62 * down) * 3.0) - 0.5)); // ombres des battants
		col += c1.rgb * cut((1.0 - down * 0.75) * (0.55 + 0.3 * slat) * open, 5.0) * 0.8;
		if (beam < 0.03) col = c2.rgb;
	}
	vec2 g = floor(p * 2.6);
	vec2 f = fract(p * 2.6) - 0.5;
	float seen = t - power - 0.15 - down * 0.35 - hash(g + 3.0) * 0.8;
	float hoof = abs(length(f) - 0.24);
	if (hash(g) > 0.55 && hoof < 0.09 && f.y > -0.12 && seen > 0.0 && open > 0.0) col = mix(c2.rgb * 1.2, c1.rgb * 0.7, clamp(seen * 1.6, 0.0, 1.0));
	if (r > live - 0.05) col = mix(c1.rgb, vec3(0.5, 0.45, 0.55), 0.4);
	return vec4(col, a * live);
}

// Peau tendue semée de sable : à chaque coup il saute et retombe en une autre figure de Chladni. power = pas entre deux coups, premier à 0,35 s.
vec4 sand(vec2 p, float rad) {
	float r = length(p) / rad;
	float live = min(1.0, t * 6.0) * fade_out(0.4);
	if (r > live) return vec4(0.0);
	float a = atan(p.y, p.x) / TURN + 0.5;
	float k = (t - 0.35) / power;
	float beat = floor(max(k, 0.0)) + step(0.0, k);
	float since = k < 0.0 ? 9.0 : fract(k) * power;
	if (t > dur - 0.9) { since = 9.0; }
	if (r > 0.87) {
		// Cercle de guerre : dents peintes, qui flashent au coup.
		float tooth = abs(fract(a * 28.0) - 0.5) * 2.0;
		vec3 ring = tooth < (r - 0.87) / 0.13 ? c1.rgb : vec3(0.12, 0.07, 0.08);
		if (r > 0.975 || r < 0.885) ring = c2.rgb * 0.8;
		return vec4(mix(ring, vec3(1.0, 0.95, 0.85), 0.8 * exp(-since * 16.0)), live);
	}
	vec3 col = mix(vec3(0.17, 0.1, 0.1), vec3(0.27, 0.17, 0.15), cut(noise(p * 1.7) * 0.7 + 0.3 * noise(p * 7.0), 4.0));
	vec2 q = p / rad * 1.05 + 0.10 * exp(-since * 9.0) * (vec2(hash(floor(p * 15.0) + beat), hash(floor(p * 15.0) + beat + 9.0)) - 0.5);
	float n = 1.0 + mod(beat * 2.0, 5.0);
	float m = 2.0 + mod(beat * 3.0 + 1.0, 5.0);
	if (abs(n - m) < 0.5) m += 1.0;
	float node = cos(n * PI * q.x) * cos(m * PI * q.y) - cos(m * PI * q.x) * cos(n * PI * q.y);
	float grain = hash(floor(p * 15.0) + 31.0);
	if (abs(node) < 0.2 + 0.25 * exp(-since * 9.0) && grain > 0.18) col = c2.rgb * (0.72 + 0.4 * grain);
	float wave = abs(r - since * 4.5);
	if (since < 0.3 && wave < 0.03) col = mix(col, vec3(1.0, 0.95, 0.85), 0.8);
	return vec4(col, 0.95 * live);
}

float sweep(float s) { // balayage du regard, de -1 à 1
	return smoothstep(0.42, 1.0, s) * 2.0 - 1.0;
}

vec4 evil_eye(vec2 p, vec2 box) {
	vec2 q = p / (box * 0.5);
	float shut = 1.0 - smoothstep(dur - 0.4, dur - 0.08, t);
	float open = smoothstep(0.08, 0.36, t) * shut * (1.0 - 0.9 * exp(-pow((t - 1.3) / 0.05, 2.0)));
	float rim = 0.62 * (1.0 - pow(abs(q.x) / 0.86, 1.9));
	if (abs(q.x) > 0.86) rim = -1.0;
	float lid = rim * open;
	float grow = smoothstep(0.0, 0.14, t) * shut;
	if (abs(q.y) < lid) {
		vec2 look = vec2(sweep(t) * 0.36 + 0.03 * sin(t * 31.0), -0.10);
		vec2 e = (p - look * box * 0.5) / (box.y * 0.29);
		float r = length(e);
		if (r < 1.0) {
			float a = atan(e.y, e.x) / TURN + 0.5;
			float slit = 0.10 + 0.32 * exp(-max(0.0, t - 0.36) * 9.0);
			if (abs(e.x) < slit * (1.0 - e.y * e.y * 1.25)) return vec4(0.0, 0.0, 0.0, 1.0);
			if (length(e - vec2(-0.38, 0.42)) < 0.17) return vec4(1.0);
			float fibre = noisep(vec2(a * 30.0, r * 2.5 - t), 30.0);
			vec3 col = mix(c2.rgb * 1.15, c1.rgb, cut(r * 0.9 + 0.35 * fibre, 5.0));
			if (r > 0.88) col = vec3(0.07, 0.0, 0.1);
			return vec4(col, 1.0);
		}
		// Blanc de l'œil, injecté de sang noir.
		float vein = abs(noise(vec2(q.x * 7.0, q.y * 5.0)) - 0.5);
		vec3 w = mix(vec3(0.95, 0.9, 0.86), vec3(0.62, 0.5, 0.66), cut(abs(q.y) / max(0.05, rim) + 0.3 * abs(q.x), 4.0));
		if (vein < 0.035 * smoothstep(0.1, 0.8, abs(q.x))) w = vec3(0.7, 0.1, 0.3);
		return vec4(w, 1.0);
	}
	// Paupières épaisses, cernées de cils en épines.
	float skin = (rim + 0.17) * grow;
	if (rim > -0.5 && abs(q.y) < skin) {
		float fold = fract((abs(q.y) - lid) * 6.0 + 0.2 * noise(p * 3.0));
		return vec4(abs(q.y) - lid < 0.035 ? c2.rgb : (fold < 0.2 ? vec3(0.05, 0.02, 0.08) : mix(vec3(0.17, 0.08, 0.24), vec3(0.31, 0.17, 0.4), step(0.0, q.y) * 0.7)), 1.0);
	}
	float lash = abs(fract(q.x * 6.0 + 0.6 * q.x * max(0.0, abs(q.y) - skin)) - 0.5);
	float far = (abs(q.y) - skin) / 0.3;
	if (rim > 0.05 && far > 0.0 && far < 1.0 && lash < 0.15 * (1.0 - far) && grow > 0.5) return vec4(mix(vec3(0.05, 0.02, 0.08), c1.rgb, far), 1.0);
	return vec4(0.0);
}

// Derrière le regard, la terre devient cendre et se couvre d'yeux.
vec4 watched(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	if (r > 1.0) return vec4(0.0);
	float front = sweep(t) * 1.05;
	float left = fade_out(0.6);
	float a = atan(p.y, p.x) / TURN + 0.5;
	if (abs(q.x - front) < 0.03 && t > 0.4 && t < 1.05) return vec4(c2.rgb * 1.3, 1.0);
	if (q.x > front) return r > 0.96 && t > 0.1 ? vec4(c1.rgb, 0.8 * min(1.0, t * 6.0)) : vec4(0.0);
	vec3 col = mix(vec3(0.10, 0.09, 0.12), vec3(0.24, 0.21, 0.26), cut(noise(p * 1.6) * 0.65 + noise(p * 5.0) * 0.35, 4.0));
	if (cracks(p * 1.2) < 0.045) col = vec3(0.03, 0.01, 0.05);
	vec2 g = p * 0.95;
	g.x += 0.5 * mod(floor(g.y), 2.0);
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;
	float age = t - 0.45 - 0.55 * (q.x * 0.5 + 0.5) - 0.25 * hash(id);
	float lid = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(1.15, 1.35, age)) * (1.0 - exp(-pow((age - 0.55 - 0.3 * hash(id + 5.0)) / 0.05, 2.0)));
	float al = 0.27 * (1.0 - pow(abs(f.x) / 0.42, 2.0));
	if (r < 0.86) {
		if (abs(f.x) < 0.42 && abs(f.y) < al * lid) {
			float e = length(f - vec2(0.09 * sin(t * 4.0 + hash(id) * 9.0), 0.0));
			col = e < 0.08 ? vec3(0.0) : (e < 0.19 ? c1.rgb * 1.3 : vec3(0.93, 0.88, 0.95));
		} else if (abs(f.x) < 0.45 && abs(f.y) < al * max(lid, 0.12) + 0.06 && age > 0.0) col = vec3(0.05, 0.01, 0.08);
	}
	if (r > 0.9) col = abs(fract(a * 24.0) - 0.5) < 0.2 || r > 0.96 ? c1.rgb : vec3(0.05, 0.02, 0.08);
	return vec4(col, 0.93 * left);
}

vec4 gaze(vec2 p, vec2 box) {
	float v = 0.5 - p.y / box.y; // 0 à l'œil, 1 au sol
	float w = box.x * (0.04 + 0.46 * v);
	float x = abs(p.x) / w;
	if (x > 1.0 || t < 0.4 || t > 1.08) return vec4(0.0);
	float dust = noise(vec2(p.x * 3.0, p.y * 1.4 + t * 6.0));
	float ray = 0.5 + 0.5 * sin(p.x / w * 11.0 + t * 9.0);
	return vec4(mix(c1.rgb, c2.rgb, cut(1.0 - x * 0.7 + 0.3 * dust, 4.0)), (x > 0.9 ? 0.75 : 0.22 + 0.26 * ray * dust + 0.2 * (1.0 - v)) * smoothstep(0.4, 0.46, t) * (1.0 - smoothstep(1.0, 1.08, t)));
}

// Obsidienne taillée ; la lumière des âmes coule en spirale vers l'autel. power = instant de l'explosion.
vec4 altar(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.y, p.x) / TURN + 0.5;
	float live = min(1.0, t * 5.0) * fade_out(0.45);
	float edge = 0.94 + 0.05 * step(0.5, fract(a * 9.0));
	if (r > edge * live) return vec4(0.0);
	float c = cracks(p * 0.9);
	vec2 cellid = floor(p * 0.9);
	vec3 col = mix(vec3(0.03, 0.02, 0.06), vec3(0.15, 0.12, 0.24), cut(hash(cellid + 2.0) * 0.6 + 0.4 * noise(p * 1.2), 4.0));
	if (c < 0.05) col = vec3(0.3, 0.24, 0.45);
	if (c > 0.05 && c < 0.11 && p.x < p.y) col = vec3(0.42, 0.38, 0.6); // arêtes polies
	float before = 1.0 - smoothstep(power, power + 0.05, t);
	float groove = fract(a * 3.0 + log(max(r, 0.02)) * 0.95 - t * 0.25);
	float lit = fract(log(max(r, 0.02)) * 1.6 + t * 2.6);
	if (groove < 0.2 && r > 0.14) col = groove < 0.04 || groove > 0.16 ? vec3(0.02, 0.0, 0.04) : mix(c1.rgb * 0.45, c2.rgb, smoothstep(0.55, 1.0, lit) * before);
	float after = t - power;
	if (after > 0.0) {
		float ray = noisep(vec2(a * 22.0, 3.0), 22.0);
		if (abs(r - after * 3.4) < 0.07) col = vec3(1.0, 0.97, 1.0);
		else if (r < after * 3.4 && ray > 0.55 + 0.4 * r) col = mix(c2.rgb, c1.rgb, clamp(after * 1.8, 0.0, 1.0));
	}
	if (r > (edge - 0.045) * live) col = mix(c1.rgb, c2.rgb, 0.4);
	return vec4(col, 0.97 * live);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	float rad = size.x * 0.5;
	vec4 c;
	if (mode == 40) c = gash(p, rad);
	else if (mode == 41) c = seam(p, size);
	else if (mode == 42) c = cell(p, rad);
	else if (mode == 43) c = cyclone(p, rad);
	else if (mode == 44) c = stage(p, rad);
	else if (mode == 45) c = veve(p, rad);
	else if (mode == 46) c = withered(p, rad);
	else if (mode == 47) c = seal(p, rad);
	else if (mode == 48) c = dug(p, size);
	else if (mode == 49) c = garden(p, rad);
	else if (mode == 50) c = ossuary(p, rad);
	else if (mode == 51) c = boil(p, rad);
	else if (mode == 52) c = donor(p, rad);
	else if (mode == 53) c = splash(p, rad);
	else if (mode == 54) c = sea(p, size);
	else if (mode == 55) c = ink(p, size);
	else if (mode == 56) c = surge(p, size);
	else if (mode == 57) c = well(p, rad);
	else if (mode == 58) c = burst(p, rad);
	else if (mode == 59) c = night(p, rad);
	else if (mode == 60) c = hole(p, rad);
	else if (mode == 61) c = eclipse(p, rad);
	else if (mode == 62) c = dome(p, size);
	else if (mode == 63) c = threshold(p, size);
	else if (mode == 64) c = deadroad(p, size);
	else if (mode == 65) c = sand(p, rad);
	else if (mode == 66) c = evil_eye(p, size);
	else if (mode == 67) c = watched(p, rad);
	else if (mode == 68) c = gaze(p, size);
	else c = altar(p, rad);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
