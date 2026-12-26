// Décors des sorts de Foudre et de Nature du Mage (MageSig2). Même contrat que spell_ground2.
// 100 figure de Lichtenberg, 101 couloir foudroyé, 102 circuit imprimé, 103 anneau d'orage, 105 ronces, 106 racines, 107 allée du désert,
// 112 arc électrique entre deux points (face caméra), 113 anneaux qui enserrent un ennemi (face caméra) ;
// 108 souche aux anneaux de croissance, 109 pourriture, 110 marais, 111 sève le long de la Barrière.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/spell_tools.gdshaderinc"

float polar(vec2 p) { return atan(p.y, p.x) / TURN + 0.5; }

// Distance à un réseau de « n » bras qui se dédoublent deux fois en s'éloignant du centre.
float branches(vec2 p, float rad, float n, float seed) {
	float r = length(p);
	float u = r / rad;
	float a = polar(p) * n + (noise(p * 1.1 + seed) - 0.5) * 0.6 * smoothstep(0.05, 0.4, u) + (noise(p * 3.6 + seed * 3.0) - 0.5) * 0.22;
	float f = abs(fract(a) - 0.5);
	f = abs(f - 0.25 * smoothstep(0.18, 0.62, u));
	f = abs(f - 0.12 * smoothstep(0.5, 0.95, u));
	return f / n * TURN * r;
}
vec4 lichtenberg(vec2 p, float rad) { // power = graine
	float u = length(p) / rad;
	float out_ = 1.0 - exp(-t * 22.0);
	if (u > out_ * (0.8 + 0.2 * noise(p * 3.0 + power))) return vec4(0.0);
	float w = 0.055 * (1.0 - u) + 0.022;
	float d = branches(p, rad, 5.0, power * 3.7);
	float left = fade_out(0.5);
	float cool = clamp(t / (dur * 0.6), 0.0, 1.0);
	float flick = step(0.35, hash(vec2(floor(t * 18.0), power)));
	vec3 cold = vec3(0.36, 0.42, 0.66);
	if (u < 0.09) return vec4(mix(vec3(1.0), cold, cool), left);
	if (d < w) return vec4(mix(mix(c2.rgb, vec3(1.0), flick), cold, cool), left);
	if (d < w + 0.05) return vec4(mix(c1.rgb * vec3(0.95, 0.7, 0.35), vec3(0.07, 0.06, 0.13), min(1.0, cool * 1.8)), left * 0.8);
	return vec4(0.0);
}
vec4 boltlane(vec2 p, vec2 box) { // power = durée de la course
	float y = p.y / box.y + 0.5;
	float front = t / power;
	if (y > front) return vec4(0.0);
	float since = t - y * power;
	float half_ = box.x * 0.5;
	float left = fade_out(0.6);
	float cool = clamp(since / 0.9, 0.0, 1.0);
	float trunk = abs(p.x - 0.3 * (noise(vec2(p.y * 1.3, 3.0)) - 0.5) - 0.12 * (noise(vec2(p.y * 5.0, 9.0)) - 0.5));
	float x = abs(p.x);
	float side = sign(p.x);
	float q = p.y - x * 0.9 + (noise(p * 2.6) - 0.5) * 0.8 + side * 0.23;
	float twig = abs(fract(q / 0.95) - 0.5) * 0.95;
	float reach = half_ * (0.55 + 0.45 * hash(vec2(floor(q / 0.95), side)));
	float w = x < reach ? 0.1 * (1.0 - x / reach) + 0.02 : 0.0;
	vec3 glass = mix(vec3(0.2, 0.42, 0.45), vec3(0.62, 0.9, 0.86), noise(p * 4.0));
	if (trunk < 0.16) return vec4(mix(vec3(1.0, 1.0, 0.9), glass, cool), left);
	if (w > 0.0 && twig < w) return vec4(mix(mix(c2.rgb, vec3(1.0), 0.4), glass * 0.8, cool), left);
	if (trunk < 0.32 || (w > 0.0 && twig < w + 0.1)) return vec4(mix(c1.rgb, vec3(0.1, 0.07, 0.1), cool), left * 0.85);
	return vec4(0.0);
}
vec4 circuit(vec2 p, float rad) {
	float r = length(p) / rad;
	float grow = 1.0 - exp(-t * 6.0);
	if (r > grow) return vec4(0.0);
	float left = fade_out(0.5);
	if (r > 0.95) return vec4(c1.rgb, left);
	if (r > 0.9) return vec4(0.03, 0.09, 0.08, left);
	const float CELL = 0.52;
	vec2 id = floor(p / CELL);
	vec2 f = p / CELL - id - 0.5;
	float h = hash(id + 3.0);
	float wire = 9.0;
	if (h < 0.36) wire = abs(f.x);
	else if (h < 0.72) wire = abs(f.y);
	else if (h < 0.86) wire = f.x > f.y ? min(abs(f.x + f.y * 0.0), 9.0) : abs(f.y);
	else wire = min(abs(f.x), abs(f.y));
	float pad = length(f);
	float beat = fract(t / 0.8);
	float wave = exp(-abs(r - beat * 1.2) * 9.0) * (1.0 - beat * 0.5);
	vec3 board = mix(vec3(0.03, 0.17, 0.14), vec3(0.05, 0.24, 0.18), step(0.5, hash(id)));
	if (abs(f.x) > 0.44 || abs(f.y) > 0.44) board *= 0.82;
	vec3 metal = mix(c1.rgb * 0.75, vec3(1.0, 1.0, 0.9), clamp(wave * 1.6, 0.0, 1.0));
	if (h > 0.8 && pad < 0.2) return vec4(pad < 0.1 ? board * 0.4 : metal, left);
	if (h < 0.1 && abs(f.x) < 0.34 && abs(f.y) < 0.24) return vec4(abs(f.x) > 0.27 ? metal : vec3(0.06, 0.05, 0.08), left); // puces
	if (wire < 0.09) return vec4(metal, left);
	return vec4(board + c2.rgb * 0.25 * wave, 0.95 * left);
}
vec4 stormring(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float grow = min(1.0, t * 2.5);
	float left = fade_out(0.6) * grow;
	if (r > 1.0) return vec4(0.0);
	float n = noisep(vec2((a + t * 0.16) * 14.0, r * 6.0), 14.0) * 0.6 + noisep(vec2((a + t * 0.3) * 30.0, r * 12.0 + 4.0), 30.0) * 0.4;
	float band = smoothstep(0.42, 0.78, r) * (1.0 - smoothstep(0.9, 1.0, r));
	float v = band * 0.9 - 0.95 + n * 1.25;
	float glint = step(0.8, hash(vec2(floor(t * 11.0), floor(a * 7.0)))) * band;
	if (v > 0.22) {
		vec3 col = v > 0.72 ? vec3(0.55, 0.54, 0.7) : (v > 0.5 ? vec3(0.33, 0.32, 0.47) : vec3(0.17, 0.16, 0.28));
		return vec4(col + c1.rgb * 0.55 * glint, 0.92 * left);
	}
	// L'œil : sol détrempé, ronds de pluie.
	vec2 id = floor(p / 0.7);
	vec2 f = p / 0.7 - id - 0.5 - 0.5 * (vec2(hash(id), hash(id + 7.0)) - 0.5);
	float age = fract(t * 1.3 + hash(id + 2.0));
	if (abs(length(f) - age * 0.45) < 0.05 && age < 0.85) return vec4(0.65, 0.75, 0.95, 0.8 * left * (1.0 - age));
	return vec4(0.06, 0.08, 0.18, 0.55 * left);
}
vec4 briars(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	float grow = 1.0 - exp(-t * 3.5);
	float left = fade_out(0.5);
	if (r > 1.0) return vec4(0.0);
	vec4 c = r < 0.9 * grow ? vec4(0.09, 0.12, 0.05, 0.62 * left) : vec4(0.0);
	for (int i = 0; i < 6; i++) {
		float a = float(i) / 6.0 * TURN + 0.4;
		vec2 o = q - vec2(cos(a), sin(a)) * 0.42;
		float ring = 0.46 + 0.03 * sin(polar(o) * TURN * 5.0 + float(i));
		float d = abs(length(o) - ring) * rad;
		float along = fract(polar(o) + float(i) * 0.37);
		if (along > grow * 1.05 || length(q) > 0.97) continue;
		float th = abs(fract(along * 15.0) - 0.5);
		if (d < 0.06) c = vec4(length(o) < ring ? c1.rgb : c1.rgb * 0.55, left);
		else if (d < 0.06 + 0.13 * (1.0 - th * 6.0)) c = vec4(0.93, 0.89, 0.77, left);
	}
	return c;
}
vec4 rootnet(vec2 p, float rad) {
	float u = length(p) / rad;
	float grow = 1.0 - exp(-t * 4.0);
	float left = fade_out(0.6);
	float pulse = 0.5 + 0.5 * sin(t * TURN - u * 6.0);
	if (u > grow * (0.86 + 0.14 * noise(p * 3.0))) return vec4(0.0);
	float d = branches(p, rad, 7.0, 2.0);
	float w = 0.24 * (1.0 - u) + 0.07 + 0.02 * pulse;
	if (d < w * 0.45) return vec4(vec3(0.66, 0.5, 0.36) + 0.1 * pulse, left);
	if (d < w) return vec4(0.37, 0.25, 0.19, left);
	if (d < w + 0.07) return vec4(0.09, 0.05, 0.05, left);
	float clod = noise(p * 5.0);
	return vec4(clod > 0.62 ? vec3(0.3, 0.2, 0.14) : (clod > 0.4 ? vec3(0.2, 0.13, 0.1) : vec3(0.14, 0.09, 0.08)), 0.85 * left);
}
vec4 desert(vec2 p, vec2 box) {
	float y = p.y / box.y + 0.5;
	if (y > min(1.0, t / 0.42)) return vec4(0.0);
	float edge = box.x * 0.5 * (0.84 + 0.16 * noise(vec2(p.y * 1.4, sign(p.x) * 5.0)));
	float x = abs(p.x);
	if (x > edge) return vec4(0.0);
	float left = fade_out(0.6);
	if (x > edge - 0.08) return vec4(0.42, 0.26, 0.15, left);
	float ck = cracks(p * 1.5);
	vec3 col = mix(vec3(0.86, 0.66, 0.38), vec3(0.95, 0.79, 0.5), step(0.5, noise(p * 2.0)));
	if (ck < 0.05) col = vec3(0.45, 0.28, 0.17);
	else if (ck < 0.1) col = vec3(0.72, 0.5, 0.28);
	if (abs(fract(p.y * 1.1 + 0.3 * sin(p.x * 3.0)) - 0.5) < 0.05) col *= 1.1;
	return vec4(col, 0.96 * left);
}
vec4 stump(vec2 p, float rad) { // un anneau s'allume à chaque seconde
	float r = length(p) / rad;
	float a = polar(p);
	float wob = r + 0.035 * (noisep(vec2(a * 9.0, 1.0), 9.0) - 0.5) + 0.015 * sin(a * TURN * 5.0);
	float grow = 1.0 - exp(-t * 5.0);
	float left = fade_out(0.6);
	if (wob > grow) return vec4(0.0);
	if (wob > 0.985) return vec4(0.0);
	if (wob > 0.9) return vec4(noise(p * 4.0) > 0.55 ? vec3(0.43, 0.61, 0.17) : vec3(0.23, 0.16, 0.14), left); // écorce et mousse
	float n = wob / 0.9 * 9.0;
	float ring = fract(n);
	vec3 col = mix(vec3(0.79, 0.62, 0.42), vec3(0.6, 0.42, 0.27), step(0.72, ring));
	if (floor(n) < 1.0) col = vec3(0.5, 0.31, 0.2);
	float split = abs(fract(a * 7.0 + 0.2) - 0.5) * r;
	if (split < 0.012 && r > 0.35) col = vec3(0.33, 0.2, 0.14);
	float beat = fract(t);
	float wave = exp(-abs(r - beat * 1.1) * 14.0);
	if (t > 0.9) col = mix(col, c2.rgb, clamp(wave * 1.3, 0.0, 0.85));
	return vec4(col, 0.97 * left);
}
vec4 rot(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float grow = 1.0 - exp(-t * 2.4);
	float left = fade_out(0.8);
	float edge = 0.86 + 0.14 * noisep(vec2(a * 13.0, 4.0), 13.0);
	if (r > edge * grow) return vec4(0.0);
	float beat = fract(t);
	float ck = cracks(p * 0.95 + 0.25 * noise(p * 2.0));
	float wave = exp(-abs(r - beat * 1.15) * 8.0);
	vec3 col = noise(p * 2.3) > 0.55 ? vec3(0.17, 0.14, 0.1) : vec3(0.12, 0.09, 0.13);
	if (noise(p * 5.0 + 9.0) > 0.7) col = vec3(0.27, 0.3, 0.1);
	if (ck < 0.07) col = mix(c1.rgb * 0.6, c2.rgb, clamp(wave * 1.4, 0.0, 1.0));
	vec2 id = floor(p / 0.8); // pustules
	vec2 f = p / 0.8 - id - 0.5 - 0.4 * (vec2(hash(id), hash(id + 5.0)) - 0.5);
	float h = hash(id + 11.0);
	float bub = 0.12 + 0.13 * abs(sin(t * 2.0 + h * 20.0));
	if (h > 0.62 && length(f) < bub) col = length(f + vec2(0.05, -0.05)) < bub * 0.5 ? c2.rgb : vec3(0.48, 0.18, 0.42);
	if (r > edge * grow - 0.05) col = vec3(0.4, 0.12, 0.3);
	return vec4(col, 0.95 * left);
}
vec4 swamp(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float grow = 1.0 - exp(-t * 4.0);
	float left = fade_out(0.7);
	float edge = (0.88 + 0.12 * noisep(vec2(a * 10.0, 2.0), 10.0)) * grow;
	if (r > edge) return vec4(0.0);
	if (r > edge - 0.07) return vec4(noise(p * 6.0) > 0.5 ? vec3(0.3, 0.22, 0.14) : vec3(0.2, 0.15, 0.11), left);
	float ripple = sin(length(p - vec2(0.4, 0.2)) * 9.0 - t * 5.0) + sin(length(p + vec2(1.2, 0.5)) * 7.0 - t * 4.0);
	vec3 col = ripple > 1.1 ? vec3(0.42, 0.66, 0.6) : (ripple > -0.3 ? vec3(0.12, 0.34, 0.36) : vec3(0.08, 0.25, 0.3));
	float alg = noise(p * 1.7 + vec2(t * 0.12, 0.0));
	if (alg > 0.66) col = noise(p * 6.0) > 0.45 ? vec3(0.43, 0.61, 0.17) : vec3(0.18, 0.29, 0.11);
	return vec4(col, 0.94 * left);
}
vec4 sap(vec2 p, vec2 box) {
	float u = abs(p.x) / (box.x * 0.5);
	float front = min(1.0, t * 1.1);
	float left = fade_out(0.6);
	if (u > front) return vec4(0.0);
	for (int i = 0; i < 4; i++) {
		float k = float(i);
		float y = box.y * 0.36 * sin(p.x * (1.5 + 0.5 * k) + k * 2.1) * (0.4 + 0.2 * k);
		float d = abs(p.y - y);
		float w = 0.09 * (1.1 - 0.5 * u);
		float run = fract(abs(p.x) * 0.55 - t * 1.6 + k * 0.3);
		if (d < w) return vec4(run < 0.25 ? vec3(1.0, 0.98, 0.8) : c1.rgb, left);
		if (d < w + 0.07) return vec4(c1.rgb * 0.45, left * 0.9);
	}
	if (u > front - 0.04 && abs(p.y) < box.y * 0.3) return vec4(1.0, 1.0, 0.85, left);
	return vec4(0.0);
}

// Zigzag : bruit en lignes brisées, de -0.5 à 0.5.
float zig(float x, float s) {
	float i = floor(x);
	return mix(hash(vec2(i, s)), hash(vec2(i + 1.0, s)), x - i) - 0.5;
}
vec4 over(vec4 a, vec4 b) { // b par-dessus a
	float k = b.a + a.a * (1.0 - b.a);
	return k <= 0.0 ? vec4(0.0) : vec4((b.rgb * b.a + a.rgb * a.a * (1.0 - b.a)) / k, k);
}
float strand(float x, float len, float s, float amp) { // un brin, tenu aux deux bouts
	float end = min(1.0, (len * 0.5 - abs(x)) * 1.7);
	return max(0.0, end) * amp * (zig(x * 1.6 + 40.0, s) * 1.5 + zig(x * 4.4 + 80.0, s + 3.0) * 0.6);
}
float toward(float x, float y, float len, float s, float amp) { // distance à ce brin
	float y0 = strand(x, len, s, amp);
	float slope = (strand(x + 0.04, len, s, amp) - y0) / 0.04;
	return abs(y - y0) / sqrt(1.0 + slope * slope);
}
vec4 arcbolt(vec2 p, vec2 box) { // c1.a = graine, power = place du renflement (0 à 1), négatif : aucun
	float len = box.x;
	float u = p.x / len + 0.5;
	if (u > t / 0.07) return vec4(0.0);
	float seed = floor(c1.a * 50.0) + 1.0;
	float frame = floor(t * 17.0 + c1.a * 9.0);
	float s = seed + mod(frame, 61.0) * 7.0;
	float left = clamp((dur - t) / 0.18, 0.0, 1.0);
	float born = exp(-t * 7.0);
	float bump = power >= 0.0 ? exp(-abs(u - power) * len * 1.8) : 0.0;
	float big = clamp((len - 1.2) / 3.5, 0.0, 1.0); // un lien court reste fin
	float amp = mix(0.24, 0.62, big);
	float d = toward(p.x, p.y, len, s, amp);
	float w = (mix(0.034, 0.055, big) + 0.02 * big * hash(vec2(frame, 5.0)) + 0.05 * born + 0.07 * bump) * left;
	vec4 c = vec4(0.0);
	if (d < w + mix(0.14, 0.42, big)) c = vec4(c1.rgb * 0.7, 0.18 + 0.2 * bump);
	if (big > 0.2 && d < w + 0.2) c = vec4(c1.rgb, 0.45);
	for (int i = 0; i < (big > 0.2 ? 2 : 0); i++) { // brins secondaires
		float k = float(i);
		if (hash(vec2(frame, 11.0 + k)) < 0.3) continue;
		float d2 = toward(p.x, p.y, len, s + 13.0 + k * 9.0, amp * 1.8);
		if (d2 < 0.03) c = over(c, vec4(c2.rgb, 0.95));
		else if (d2 < 0.1) c = over(c, vec4(c1.rgb, 0.6));
	}
	for (int i = 0; i < (big > 0.2 ? 6 : 1); i++) { // fourches
		float k = float(i);
		float h = hash(vec2(frame + k * 3.0, seed));
		float x0 = (h - 0.5) * len * 0.9;
		float reach = mix(0.5, 1.0, big) * (0.35 + 0.8 * hash(vec2(h * 9.0, k)));
		float way = hash(vec2(k, frame)) > 0.35 ? 1.0 : -1.0;
		float up = hash(vec2(k + 4.0, h)) > 0.5 ? 1.0 : -1.0;
		float q = (p.x - x0) * way;
		if (q < 0.0 || q > reach) continue;
		float yb = strand(x0, len, s, amp) + up * q * 0.9 + zig(q * 6.0, h * 20.0) * 0.3 * min(1.0, q * 5.0);
		float d3 = abs(p.y - yb) * 0.72;
		float w3 = 0.045 * (1.0 - q / reach) + 0.012;
		if (d3 < w3) c = over(c, vec4(c2.rgb, 1.0));
		else if (d3 < w3 + 0.07) c = over(c, vec4(c1.rgb, 0.55));
	}
	if (d < w + mix(0.06, 0.08, big)) c = over(c, vec4(mix(c1.rgb, c2.rgb, 0.7 * big), 1.0));
	if (d < w) c = vec4(1.0);
	c.a *= left;
	return c;
}
vec4 cage(vec2 p, vec2 box) { // c1.a = graine, power = passage du courant
	vec2 body = vec2(box.x * 0.5 - 0.6, box.y * 0.5 - 0.55);
	float left = clamp((dur - t) / 0.22, 0.0, 1.0);
	float grab = exp(-t * 15.0);
	float frame = floor(t * 15.0 + c1.a * 7.0);
	float seed = floor(c1.a * 50.0);
	vec4 c = vec4(0.0);
	float aura = length(p / (body + vec2(0.4)));
	float live = clamp(max(grab * 1.6, max(power, 1.0 - left)), 0.0, 1.0); // il ne flambe qu'à la prise, au passage du courant et à la fin
	if (aura < 1.0) c = vec4(c1.rgb, 0.35 * live);
	if (t < 0.05 && aura < 0.8) c = vec4(1.0);
	for (int i = 0; i < (live > 0.3 ? 2 : 1); i++) { // éclairs qui rampent sur le corps
		float k = float(i);
		float h = hash(vec2(frame + k * 5.0, seed));
		float mid = (hash(vec2(h * 7.0, k)) - 0.5) * body.y * 1.2;
		if (h < 0.45 || abs(p.y - mid) > body.y * 0.5) continue;
		float x = (h - 0.5) * body.x * 1.5 + zig(p.y * 5.0, h * 30.0) * 0.5;
		float d = abs(p.x - x) * 0.75;
		if (d < 0.034) c = over(c, vec4(c2.rgb, 1.0));
		else if (d < 0.075) c = over(c, vec4(c1.rgb, 0.45));
	}
	for (int i = 0; i < 2; i++) { // anneaux qui serrent, puis éclatent
		float k = float(i);
		if (i == 1 && live < 0.25) continue;
		if (hash(vec2(frame, k * 3.0 + seed)) < 0.3 && live < 0.25) continue;
		float tilt = 0.3 * sin(t * 4.0 + k * 2.1 + seed);
		vec2 q = p - vec2(0.0, body.y * (k - 0.6) * 0.95 + 0.05 * sin(t * 9.0 + k * 2.0));
		q = vec2(q.x * cos(tilt) + q.y * sin(tilt), q.y * cos(tilt) - q.x * sin(tilt));
		float rx = min(box.x * 0.5, (body.x + 0.16 + 0.05 * sin(t * 13.0 + k * 2.0)) * (1.0 + 1.6 * grab + 0.7 * (1.0 - left)));
		vec2 r = vec2(rx, rx * 0.36);
		float a = atan(q.y / r.y, q.x / r.x);
		q.y -= zig(a * 3.5 + 20.0, mod(frame, 61.0) * 3.0 + k * 5.0 + seed) * 0.2;
		float f = length(q / r);
		float d = abs(f - 1.0) * f / max(0.001, length(q / (r * r)));
		bool front = q.y < 0.0;
		float w = (front ? 0.034 : 0.0) + 0.04 * live;
		if (d < w) c = over(c, vec4(front ? mix(c2.rgb, vec3(1.0), live) : c1.rgb, 1.0));
		else if (d < w + 0.05) c = over(c, vec4(mix(c1.rgb, c2.rgb, 0.3), front ? 0.75 : 0.5 * live));
	}
	c.a *= left;
	return c;
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	float rad = size.x * 0.5;
	vec4 c;
	if (mode == 100) c = lichtenberg(p, rad);
	else if (mode == 101) c = boltlane(p, size);
	else if (mode == 102) c = circuit(p, rad);
	else if (mode == 103) c = stormring(p, rad);
	else if (mode == 105) c = briars(p, rad);
	else if (mode == 106) c = rootnet(p, rad);
	else if (mode == 107) c = desert(p, size);
	else if (mode == 108) c = stump(p, rad);
	else if (mode == 109) c = rot(p, rad);
	else if (mode == 110) c = swamp(p, rad);
	else if (mode == 112) c = arcbolt(p, size);
	else if (mode == 113) c = cage(p, size);
	else c = sap(p, size);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
