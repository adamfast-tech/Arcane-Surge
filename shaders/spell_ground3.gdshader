// Décors des sorts du Mage (MageSig). Même contrat que spell_ground2.
// Sols : 80 brûlure, 81 bûcher, 83 allée de feu, 84 cratère d'étoile, 87 calendrier, 88 coulée de lave, 89 rosace de givre, 90 flaque qui gèle,
// 92 couloir de glace, 93 congères, 95 rosace de vitrail, 96 lac gelé, 97 plaques de banquise.
// Panneaux dressés : 82 flamme, 86 disque solaire, 91 boule de verre, 94 aurore boréale.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/spell_tools.gdshaderinc"

float polar(vec2 p) { return atan(p.y, p.x) / TURN + 0.5; }

vec3 hot(float v) { // du charbon au blanc
	v = cut(v, 6.0);
	return v < 0.25 ? mix(vec3(0.07, 0.02, 0.03), vec3(0.5, 0.08, 0.04), v * 4.0) : (v < 0.6 ? mix(vec3(0.5, 0.08, 0.04), vec3(1.0, 0.42, 0.1), (v - 0.25) / 0.35) : mix(vec3(1.0, 0.42, 0.1), vec3(1.0, 0.95, 0.72), (v - 0.6) / 0.4));
}

vec3 icy(float v) { // du bleu nuit au blanc
	v = cut(v, 6.0);
	return v < 0.5 ? mix(vec3(0.05, 0.15, 0.36), vec3(0.26, 0.6, 0.86), v * 2.0) : mix(vec3(0.26, 0.6, 0.86), vec3(0.95, 0.99, 1.0), v * 2.0 - 1.0);
}

vec4 scorch(vec2 p, float rad) {
	float r = length(p) / rad;
	float ray = 0.55 + 0.45 * noisep(vec2(polar(p) * 18.0, power), 18.0);
	if (r > ray * min(1.0, t * 12.0)) return vec4(0.0);
	float heat = (1.0 - r / ray) * 1.5 * exp(-t * 1.6) + 0.5 * step(cracks(p * 2.4), 0.1) * fade_out(dur * 0.6);
	return vec4(hot(heat), fade_out(0.5) * (r > ray - 0.1 ? 0.6 : 0.92));
}

vec4 pyre(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float live = min(1.0, t * 5.0) * fade_out(0.5);
	if (r > live) return vec4(0.0);
	float beat = exp(-fract(t) * 4.0) * step(1.0, t);
	// Cercle de pierres.
	float st = abs(fract(a * 22.0) - 0.5);
	if (r > 0.86) return r < 0.99 && st < 0.42 ? vec4(mix(vec3(0.2, 0.17, 0.2), vec3(0.42, 0.36, 0.36), step(0.0, p.y) * 0.4 + step(r, 0.92) * 0.6) + vec3(0.5, 0.18, 0.02) * step(r, 0.9) * (0.4 + beat), live) : vec4(0.0);
	float c = cracks(p * 2.1);
	float glow = 0.75 - 0.55 * r + 0.3 * noise(p * 2.0 + vec2(0.0, t)) + 0.4 * beat;
	float wave = abs(r - fract(t) * 1.3);
	vec3 col = c < 0.14 ? hot(glow + 0.25) : mix(vec3(0.09, 0.05, 0.06), hot(glow * 0.45), 0.6);
	if (t > 1.0 && wave < 0.04) col = vec3(1.0, 0.85, 0.5);
	return vec4(col, 0.95 * live);
}

vec4 flame(vec2 p, vec2 box) {
	float y = p.y / box.y + 0.5;
	float up = min(1.0, t * 4.0) * fade_out(0.45);
	float h = y / max(0.05, up);
	if (h > 1.0) return vec4(0.0);
	float sway = (noise(vec2(p.y * 0.9 - t * 4.0, power)) - 0.5) * 0.5 * y;
	float x = abs(p.x / box.x + sway) * 2.0;
	float tongue = noise(vec2(p.x * 2.6 + power * 7.0, p.y * 1.3 - t * 7.0)) * 0.65 + noise(vec2(p.x * 5.5, p.y * 2.8 - t * 11.0)) * 0.35;
	float body = (0.92 - x) * (0.55 + 0.9 * min(1.0, h * 5.0)) - h * 0.95 + tongue * 0.75 - 0.12;
	if (body < 0.0) return vec4(0.0);
	float v = clamp(body * 1.35, 0.0, 0.99);
	return vec4(v < 0.2 ? c1.rgb * 0.55 : (v < 0.45 ? c1.rgb : (v < 0.75 ? mix(c1.rgb, c2.rgb, 0.6) : c2.rgb)), v < 0.2 ? 0.75 : 0.96);
}

vec4 firelane(vec2 p, vec2 box) {
	float y = p.y + box.y * 0.5;
	float front = box.y * clamp(t / 0.62, 0.0, 1.0);
	if (y > front) return vec4(0.0);
	float x = abs(p.x) / (box.x * 0.5);
	float edge = 0.86 + 0.14 * noise(vec2(y * 2.2, sign(p.x) * 4.0));
	if (x > edge) return vec4(0.0);
	float left = fade_out(0.55);
	float run = noise(vec2(p.x * 2.4, y * 1.2 - t * 9.0)) * 0.6 + noise(vec2(p.x * 5.0, y * 2.4 - t * 14.0)) * 0.4;
	float near = exp(-pow((front - y) / 1.4, 2.0));
	float slab = min(abs(fract(y * 0.8) - 0.5), 9.0);
	vec3 col = hot((0.35 + 0.7 * run - 0.35 * x + near) * (0.45 + 0.55 * left));
	if (slab < 0.05 || x > edge - 0.09) col = vec3(0.1, 0.04, 0.05);
	return vec4(col, 0.95 * left);
}

vec4 blackjet(vec2 p, vec2 box) { // étroit en haut (la bouche), évasé en bas ; tout file vers le sol
	float y = p.y / box.y + 0.5;
	float come = min(1.0, t * 7.0);
	if (y < 1.0 - come) return vec4(0.0);
	float thin = 1.0 - smoothstep(dur - 0.25, dur, t);
	float half_ = box.x * 0.5 * (0.17 + 0.62 * pow(1.0 - y, 1.7) + 0.05 * sin(t * 50.0)) * thin;
	float x = p.x / max(0.01, half_);
	float n = noise(vec2(x * 3.2, y * 4.0 + t * 13.0)) * 0.6 + noise(vec2(x * 7.0, y * 7.0 + t * 21.0)) * 0.4;
	float edge = 1.0 - abs(x) - (n - 0.35) * (0.45 + 0.5 * (1.0 - y));
	if (edge < 0.0) return vec4(0.0);
	if (edge < 0.1) return vec4(c1.rgb, 0.97);
	if (edge < 0.2) return vec4(mix(c1.rgb, vec3(0.75, 0.06, 0.06), 0.8), 0.98);
	float streak = noise(vec2(x * 5.0 + 4.0, y * 1.6 + t * 10.0));
	return vec4(streak > 0.76 ? c1.rgb : (streak > 0.66 ? vec3(0.7, 0.07, 0.08) : (streak > 0.52 ? vec3(0.27, 0.02, 0.12) : c2.rgb)), 0.98);
}
vec4 starcrater(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float out_ = 1.0 - exp(-t * 9.0);
	// Rayons d'étoile, longs et courts.
	float s1 = abs(fract(a * 8.0 + 0.5) - 0.5) / 8.0 * TURN * r * rad;
	float s2 = abs(fract(a * 8.0) - 0.5) / 8.0 * TURN * r * rad;
	float w1 = 0.30 * (1.0 - r / out_);
	float w2 = 0.36 * (1.0 - r / (0.62 * out_));
	float left = fade_out(0.7);
	float cool = clamp(t / dur * 1.5, 0.0, 1.0);
	if (r < 0.3) {
		float v = (1.0 - r / 0.3) * 0.7 + 0.5 * noise(p * 3.0 + t * 0.6);
		return vec4(hot(v * (1.1 - 0.7 * cool)), left);
	}
	if (r < 0.37) return vec4(p.y > 0.0 ? vec3(0.17, 0.1, 0.12) : vec3(0.48, 0.32, 0.28), left);
	if ((s1 < w1 && r < out_) || (s2 < w2 && r < 0.62 * out_)) {
		float mid = min(s1 / max(w1, 0.001), s2 / max(w2, 0.001));
		return vec4(mix(mix(c2.rgb, vec3(1.0), 0.5 * (1.0 - cool)), c1.rgb, cut(mid * 0.7 + cool * 0.5, 4.0)), left);
	}
	vec2 g = floor(p * 5.0);
	if (r < 0.95 * out_ && hash(g) > 0.93) return vec4(c2.rgb, left * (0.5 + 0.5 * sin(t * 12.0 + hash(g + 2.0) * 40.0)));
	if (r < 0.8 * out_ && cracks(p * 1.1) < 0.05) return vec4(hot(0.6 - 0.5 * cool), left);
	return vec4(0.0);
}

// Pierre du soleil : visage, griffes, vingt glyphes, points, rayons. « lock » : 0 anneaux en rotation, 1 verrouillés.
vec4 sunstone(vec2 q, float lock_, float open, float lit) {
	float r = length(q);
	if (r > 1.0) return vec4(0.0);
	float spin = 1.0 - lock_;
	float a = polar(q);
	vec3 gold = c1.rgb;
	vec3 pale = c2.rgb;
	vec3 dark = vec3(0.05, 0.02, 0.05);
	vec3 col = dark;
	if (r < 0.27) {
		vec2 f = q / 0.27;
		col = gold * (f.y > 0.2 ? 1.0 : 0.82);
		if (abs(f.y - 0.62) < 0.1 && abs(f.x) < 0.62) col = pale; // bandeau
		vec2 e = vec2(abs(f.x) - 0.38, f.y - 0.22);
		if (length(e * vec2(1.0, 1.3)) < 0.23) col = length(e) < 0.12 ? mix(vec3(0.3, 0.0, 0.0), vec3(1.0, 0.25, 0.1), lit) : (lit > 0.5 ? vec3(1.0, 0.95, 0.8) : dark);
		if (abs(f.x) < 0.1 && f.y < 0.15 && f.y > -0.2) col = dark;
		if (abs(f.x) < 0.42 && f.y < -0.32 && f.y > -0.36 - 0.42 * open) col = abs(fract(f.x * 5.0) - 0.5) < 0.16 && f.y > -0.45 ? pale : vec3(0.25, 0.0, 0.03);
		if (abs(f.x) < 0.17 && f.y < -0.4 && f.y > -0.4 - 0.6 * open) col = vec3(0.85, 0.12, 0.1); // langue de silex
		if (length(f) > 0.93) col = dark;
		return vec4(col, 1.0);
	}
	if (r < 0.44) {
		float b = fract(a + 0.125 + spin * 0.9);
		float k = abs(fract(b * 4.0) - 0.5);
		col = k < 0.27 ? (k > 0.22 || r > 0.415 || r < 0.295 ? pale : (hash(floor(vec2(b * 40.0, r * 30.0))) > 0.5 ? gold : gold * 0.5)) : gold * 0.35;
	} else if (r < 0.62) {
		float b = fract(a - spin * 1.4) * 12.0;
		vec2 cell_ = vec2(fract(b), (r - 0.44) / 0.18);
		vec2 g = floor(cell_ * vec2(5.0, 3.0));
		float on = hash(vec2(floor(b) * 7.0 + min(g.x, 4.0 - g.x), g.y)); // glyphes symétriques
		col = cell_.x < 0.08 || cell_.y < 0.1 || cell_.y > 0.92 ? gold * 0.55 : (on > 0.5 ? mix(gold, pale, lit) : vec3(0.32, 0.12, 0.05));
	} else if (r < 0.72) {
		float b = fract(a + spin * 0.6) * 40.0;
		col = length(vec2(fract(b) - 0.5, (r - 0.67) / 0.1)) < 0.34 ? pale : gold * 0.4;
	} else {
		float b = abs(fract(a * 8.0 - spin * 0.8) - 0.5) * 2.0;
		float tip = (r - 0.72) / 0.28;
		float c = abs(fract(a * 8.0 - spin * 0.8 + 0.5) - 0.5) * 2.0;
		if (b < 0.62 * (1.0 - tip)) col = b > 0.62 * (1.0 - tip) - 0.13 ? pale : gold;
		else if (c < 0.5 * (1.0 - tip * 1.5)) col = vec3(0.7, 0.12, 0.08);
		else if (r < 0.86) col = gold * 0.3;
		else return vec4(0.0);
	}
	return vec4(col * (1.0 + 0.5 * lit), 1.0);
}

vec4 sundisc(vec2 p, float rad) { // power = instant de la frappe
	vec2 q = p / rad;
	float r = length(q);
	float lock_ = smoothstep(0.0, power * 0.72, t);
	float lit = smoothstep(power * 0.7, power * 0.78, t);
	vec4 s = sunstone(q / 0.8, lock_, smoothstep(power * 0.74, power, t), lit);
	if (s.a > 0.0) return s;
	// Couronne de flammes noires.
	float a = polar(p);
	float f = noisep(vec2((a + t * 0.12) * 20.0, r * 5.0 - t * 5.0), 20.0) * 0.75 + 0.35 * noisep(vec2((a - t * 0.2) * 9.0, t * 2.0), 9.0) - (r - 0.72) * 3.2;
	if (f < 0.12) return vec4(0.0);
	return vec4(f > 0.42 ? vec3(0.02, 0.0, 0.03) : (f > 0.24 ? vec3(0.45, 0.03, 0.08) : c1.rgb), 0.97);
}

vec4 calendar(vec2 p, float rad) { // power = instant de la frappe
	float r = length(p) / rad;
	float in_ = clamp(t / power, 0.0, 1.0);
	float left = fade_out(0.8);
	float hit = t - power;
	if (r > 1.0) return vec4(0.0);
	if (hit < 0.0) { // l'ombre portée se resserre
		vec4 s = sunstone(p / rad, 1.0, 0.0, 0.0);
		return s.a > 0.0 && r < 1.0 ? vec4(s.rgb * 0.5 * in_, 0.55 * in_) : vec4(0.0);
	}
	vec4 s = sunstone(p / rad, 1.0, 1.0, 1.0);
	float heat = exp(-hit * 2.2);
	float carved = s.a > 0.0 ? dot(s.rgb, vec3(0.4, 0.4, 0.2)) : 0.0;
	vec3 col = mix(vec3(0.06, 0.02, 0.05), hot(carved * (0.35 + 0.9 * heat)), step(0.12, carved));
	float w = abs(r - hit * 2.6);
	if (w < 0.05) col = vec3(1.0, 0.95, 0.8);
	return vec4(col, 0.96 * left);
}

vec4 lavaflow(vec2 p, float rad) { // power = instant de l'éruption
	float r = length(p) / rad;
	float a = polar(p);
	float finger = 0.72 + 0.28 * noisep(vec2(a * 11.0, 2.0), 11.0) + 0.06 * (noise(p * 3.0) - 0.5);
	float go = clamp((t - power) / 1.0, 0.0, 1.0);
	float reach = finger * (0.18 * min(1.0, t * 6.0) + 0.82 * go * (2.0 - go));
	float left = fade_out(0.7);
	if (r > reach) return r < reach + 0.07 && t > power ? vec4(0.1, 0.05, 0.06, left) : vec4(0.0);
	vec2 q = p - normalize(p + 0.001) * t * 0.55;
	float crust = cracks(q * 1.25 + 0.4 * noise(p));
	float near = smoothstep(0.16, 0.0, reach - r);
	float v = 1.0 - crust * 1.9 + 0.35 * near + 0.3 * exp(-r * 3.0) - 0.35 * smoothstep(1.4, dur, t);
	float swell = 0.12 * sin(r * 16.0 - t * 9.0);
	return vec4(hot(max(0.08, v + swell)), 0.97 * left);
}

vec4 frostrose(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p) * 6.0 + 0.25; // aucune plume alignée sur la grille
	float grow = 1.0 - exp(-t * 8.0);
	float left = fade_out(0.45);
	if (r > grow) return vec4(0.0);
	// Six plumes de givre : nervure, barbes obliques.
	float side = (fract(a) - 0.5) / 6.0 * TURN * r * rad;
	float len = 1.0 - 0.12 * hash(vec2(floor(a), 1.0));
	float body = 0.34 * rad * r * (1.15 - r / len);
	float x = abs(side);
	if (r < len && x < 0.055) return vec4(1.0, 1.0, 1.0, left);
	if (r < len && x < body) {
		float barb = fract((r * rad - x * 0.8) * 5.5);
		if (barb < 0.55) return vec4(mix(c2.rgb, c1.rgb, cut(x / body, 4.0)), left * 0.95);
		return vec4(c1.rgb * 0.55, left * 0.5);
	}
	if (r < 0.92 && noise(p * 6.0) > 0.66) return vec4(c2.rgb, left * 0.6);
	return vec4(0.0);
}

vec4 freezing(vec2 p, float rad) { // power = instant du gel complet
	float r = length(p) / rad + 0.05 * (noise(p * 1.8) - 0.5);
	float live = min(1.0, t * 4.0);
	if (r > live) return vec4(0.0);
	float left = fade_out(0.5);
	float ice = smoothstep(0.35, power, t);
	vec3 col = mix(vec3(0.07, 0.2, 0.38), vec3(0.15, 0.38, 0.6), cut(noise(p * 1.4 + t * 0.3), 4.0));
	for (int i = 0; i < 7; i++) {
		float fi = float(i);
		float k = fract(t * 1.4 + fi * 0.37);
		vec2 c = (vec2(hash(vec2(fi, floor(t * 1.4 + fi * 0.37))), hash(vec2(fi + 9.0, floor(t * 1.4 + fi * 0.37)))) - 0.5) * 1.5 * rad;
		if (abs(length(p - c) - k * 0.75) < 0.035 && k < 0.9) col = mix(vec3(0.7, 0.92, 1.0), col, k);
	}
	// Le gel gagne depuis le bord, en dents.
	float edge = 1.02 - ice * 1.25 + 0.16 * (cracks(p * 1.5) - 0.3);
	if (r > edge) {
		float c = cracks(p * 1.5);
		col = c < 0.05 ? vec3(1.0) : icy(0.55 + 0.35 * noise(p * 2.0) + 0.2 * step(0.5, fract((p.x + p.y) * 0.7)));
		if (r < edge + 0.05) col = vec3(1.0);
	}
	return vec4(col, 0.92 * left);
}

vec4 globe(vec2 p, float rad) { // power = instant où le verre éclate
	vec2 q = p / rad;
	float r = length(q);
	float grow = 1.0 - exp(-t * 14.0) * cos(t * 18.0);
	if (r > min(1.0, grow)) return vec4(0.0);
	if (r > 0.955) return vec4(mix(c1.rgb, vec3(1.0), 0.6), 1.0);
	float crack = smoothstep(power - 0.55, power, t);
	if (crack > 0.0 && cracks(q * 3.0 + 0.7) < 0.015 + 0.05 * crack && length(q - vec2(0.3, 0.35)) < crack * 1.7) return vec4(1.0);
	// Reflets de verre : croissant à gauche, fenêtre à droite.
	if (r < 0.88 && r > 0.76 && q.x < -0.2 && q.y > -0.25 && q.y < 0.72) return vec4(1.0, 1.0, 1.0, 0.85);
	vec2 w = q - vec2(0.45, 0.48);
	if (abs(w.x) < 0.11 && abs(w.y) < 0.12 && min(abs(w.x), abs(w.y)) > 0.02) return vec4(1.0, 1.0, 1.0, 0.75);
	// Neige agitée.
	vec2 s = q * 7.0 + vec2(sin(t * 5.0 + q.y * 3.0), cos(t * 4.0 + q.x * 3.0)) * 1.3 + vec2(0.0, t * 2.0);
	vec2 g = floor(s);
	if (hash(g) > 0.6 && length(fract(s) - 0.5) < 0.14 + 0.16 * hash(g + 3.0)) return vec4(1.0, 1.0, 1.0, 0.95);
	float rim = smoothstep(0.45, 1.0, r);
	if (q.y < -0.62 + 0.07 * sin(q.x * 6.0)) return vec4(mix(vec3(0.75, 0.9, 1.0), vec3(1.0), step(-0.7, q.y)), 0.9);
	return vec4(mix(c2.rgb, c1.rgb, cut(rim, 4.0)), 0.14 + 0.42 * rim);
}

vec4 icelane(vec2 p, vec2 box) { // power = durée de la course
	float y = p.y + box.y * 0.5;
	float front = box.y * clamp(t / power, 0.0, 1.0);
	if (y > front) return vec4(0.0);
	float x = abs(p.x) / (box.x * 0.5);
	float left = fade_out(0.5);
	float teeth = 0.72 + 0.28 * abs(fract(y * 0.7 + 0.25 * sign(p.x)) - 0.5) * 2.0;
	float near = exp(-pow((front - y) / 1.0, 2.0));
	if (x > teeth) return vec4(0.0);
	if (x < 0.09) return vec4(mix(c2.rgb, vec3(1.0), near), left); // rainure de la lance
	float c = cracks(vec2(p.x * 1.6, y * 0.9));
	vec3 col = icy(0.35 + 0.35 * noise(vec2(p.x * 2.0, y)) + 0.3 * (1.0 - x) + near);
	if (c < 0.05 || x > teeth - 0.1) col = vec3(0.97, 1.0, 1.0);
	return vec4(col, 0.93 * left);
}

vec4 snowfield(vec2 p, float rad) {
	float r = length(p) / rad + 0.07 * (noise(p * 1.2) - 0.5);
	float live = min(1.0, t * 1.6) * (0.75 + 0.25 * fade_out(0.6));
	if (r > live) return vec4(0.0);
	float left = fade_out(0.6);
	// Rides sculptées par le vent, qui avancent.
	float n = noise(p * 0.8);
	float ridge = fract(p.y * 1.15 + 0.55 * sin(p.x * 1.1 + n * 3.0) - t * 0.22);
	float deep = smoothstep(0.0, 2.2, t);
	vec3 col = ridge < 0.16 ? vec3(0.5, 0.72, 0.92) : (ridge < 0.3 ? vec3(0.74, 0.88, 0.98) : vec3(0.95, 0.98, 1.0));
	float a = (ridge < 0.16 ? 0.75 : 0.9) * (0.45 + 0.55 * deep);
	vec2 g = floor(p * 6.0 + vec2(-t * 9.0, 0.0));
	if (hash(g) > 0.97) col = vec3(1.0);
	if (r > live - 0.04) col = vec3(1.0);
	return vec4(col, a * left);
}

vec4 aurora(vec2 p, vec2 box) {
	float y = p.y / box.y + 0.5;
	float x = p.x / box.x + 0.5;
	float live = smoothstep(0.0, 0.5, t) * fade_out(0.7);
	vec4 res = vec4(0.0);
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float base = 0.16 + 0.2 * fi + 0.10 * sin(x * 7.0 + t * 1.6 + fi * 2.1) + 0.05 * sin(x * 17.0 - t * 2.4 + fi);
		float h = y - base;
		if (h < 0.0 || h > 0.52) continue;
		float ray = 0.45 + 0.75 * noise(vec2(x * 34.0 + fi * 11.0, t * 1.5 + fi));
		float v = (1.0 - h / 0.52) * ray * (h < 0.03 ? 1.7 : 1.0);
		vec3 col = mix(mix(c1.rgb, c2.rgb, h / 0.4), vec3(1.0), step(h, 0.02) * 0.6);
		float a = cut(v, 5.0) * 0.72 * smoothstep(0.0, 0.12, x) * smoothstep(1.0, 0.88, x);
		res.rgb = mix(res.rgb, col, a / max(a + res.a * (1.0 - a), 0.001));
		res.a = a + res.a * (1.0 - a);
	}
	return vec4(res.rgb, res.a * live);
}

vec4 rosewindow(vec2 p, float rad) {
	vec2 q = p / rad;
	float r = length(q);
	float a = polar(p);
	float grow = 1.0 - exp(-t * 6.0);
	float left = fade_out(0.6);
	if (r > grow) return vec4(0.0);
	// Plombs de la rosace : cercles, douze lancettes, médaillons.
	float lead = 1.0;
	float hue = 0.0;
	if (r < 0.17) { hue = 0.9; lead = step(0.02, abs(length(q) - 0.10)); if (abs(fract(a * 6.0) - 0.5) < 0.07 && r < 0.1) lead = 0.0; }
	else if (r < 0.58) {
		float s = (fract(a * 12.0) - 0.5) / 12.0 * TURN * r;
		float arch = 0.115 * (r - 0.02) / 0.5;
		float top = r > 0.48 ? sqrt(max(0.0, 1.0 - pow((r - 0.48) / 0.1, 2.0))) : 1.0;
		hue = abs(s) < arch * top ? hash(vec2(floor(a * 12.0), floor(r * 9.0))) : 0.12;
		lead = step(0.012, abs(abs(s) - arch * top)) * step(0.013, abs(fract(r * 9.0) - 0.5) / 9.0 + step(arch * top, abs(s)));
	} else if (r < 0.9) {
		float s = fract(a * 12.0 + 0.5) - 0.5;
		vec2 m = vec2(s / 12.0 * TURN * 0.74, r - 0.74);
		float d = length(m);
		hue = d < 0.075 ? 0.95 : (d < 0.135 ? hash(vec2(floor(a * 12.0 + 0.5), 5.0)) : 0.2);
		lead = step(0.011, abs(d - 0.135)) * step(0.01, abs(d - 0.075));
	} else { hue = fract(a * 48.0) < 0.5 ? 0.9 : 0.35; }
	lead *= step(0.012, abs(r - 0.17)) * step(0.012, abs(r - 0.58)) * step(0.012, abs(r - 0.9));
	if (lead < 0.5) return vec4(0.93, 0.98, 1.0, left);
	vec3 col = hue > 0.8 ? vec3(0.95, 0.99, 1.0) : (hue > 0.55 ? c2.rgb : (hue > 0.3 ? c1.rgb : vec3(0.08, 0.22, 0.5)));
	float beam = 0.75 + 0.35 * step(0.5, fract((p.x + p.y) * 0.35 - t * 0.5));
	return vec4(col * beam, 0.9 * left);
}

vec4 frozenlake(vec2 p, float rad) {
	float r = length(p) / rad + 0.05 * (noise(p * 0.9) - 0.5);
	float front = 1.0 - exp(-t * 3.6);
	float left = fade_out(0.8);
	if (r > front) return vec4(0.0);
	float c = cracks(p * 0.42);
	float fine = cracks(p * 1.3 + 4.0);
	vec3 col = mix(vec3(0.04, 0.15, 0.32), vec3(0.2, 0.52, 0.76), cut(noise(p * 0.6) * 0.7 + noise(p * 2.4) * 0.3, 5.0));
	// Ce qui dort dessous passe lentement.
	vec2 s = p - vec2(rad * (0.9 - t * 0.55), 0.35 * sin(t * 1.5));
	float body = 1.0 - pow(abs(s.x) / 2.6, 2.0);
	if (body > 0.0 && abs(s.y - 0.18 * sin(s.x * 1.8 + t * 5.0)) < 0.55 * sqrt(body) * (s.x > 0.0 ? 1.0 - s.x / 3.2 : 1.0)) col *= 0.42;
	if (fine < 0.03) col = mix(col, vec3(0.75, 0.93, 1.0), 0.6);
	if (c < 0.03) col = vec3(0.97, 1.0, 1.0);
	else if (c < 0.06 && p.y < 0.0) col *= 0.7;
	if (fract((p.x * 0.8 + p.y) * 0.22) < 0.12) col = mix(col, vec3(1.0), 0.28); // reflets rasants
	if (r > front - 0.035) col = vec3(1.0);
	return vec4(col, 0.9 * left);
}

vec4 floes(vec2 p, float rad) {
	float r = length(p) / rad;
	if (r > 1.02) return vec4(0.0);
	// Plaques qui montent une à une, du centre au bord, et s'emboîtent.
	vec2 g = p * 0.85;
	vec2 best = vec2(9.0);
	vec2 id = vec2(0.0);
	vec2 b = floor(g);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = b + vec2(float(x), float(y));
		float d = length(g - c - 0.5 - 0.7 * (vec2(hash(c), hash(c + 17.0)) - 0.5));
		if (d < best.x) { best = vec2(d, best.x); id = c; } else if (d < best.y) best.y = d;
	}
	float gap = best.y - best.x;
	float when = 0.05 + 0.5 * length(id + 0.5) / 0.85 / rad + 0.1 * hash(id + 5.0);
	float k = clamp((t - when) / 0.22, 0.0, 1.0);
	float left = fade_out(0.6);
	if (k <= 0.0 || length(id + 0.5) / 0.85 / rad > 1.05) return vec4(0.0);
	float seam_ = mix(0.5, 0.05, k);
	vec3 sea = mix(vec3(0.03, 0.13, 0.28), vec3(0.08, 0.3, 0.48), step(0.6, noise(p * 2.0 + t)));
	if (gap < seam_) return vec4(sea, 0.9 * left * step(r, 1.0));
	vec3 col = mix(vec3(0.72, 0.89, 0.98), vec3(0.97, 1.0, 1.0), step(0.45, noise(p * 1.5 + hash(id) * 9.0)));
	if (gap < seam_ + 0.07) col = p.y - floor(p.y) > 0.5 ? vec3(1.0) : vec3(0.45, 0.72, 0.9);
	col = mix(vec3(1.0), col, smoothstep(0.0, 0.35, t - when - 0.12));
	return vec4(col, 0.93 * left);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	float rad = size.x * 0.5;
	vec4 c;
	if (mode == 80) c = scorch(p, rad);
	else if (mode == 81) c = pyre(p, rad);
	else if (mode == 82) c = flame(p, size);
	else if (mode == 83) c = firelane(p, size);
	else if (mode == 84) c = starcrater(p, rad);
	else if (mode == 85) c = blackjet(p, size);
	else if (mode == 86) c = sundisc(p, rad);
	else if (mode == 87) c = calendar(p, rad);
	else if (mode == 88) c = lavaflow(p, rad);
	else if (mode == 89) c = frostrose(p, rad);
	else if (mode == 90) c = freezing(p, rad);
	else if (mode == 91) c = globe(p, rad);
	else if (mode == 92) c = icelane(p, size);
	else if (mode == 93) c = snowfield(p, rad);
	else if (mode == 94) c = aurora(p, size);
	else if (mode == 95) c = rosewindow(p, rad);
	else if (mode == 96) c = frozenlake(p, rad);
	else c = floes(p, rad);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
