// Décors des sorts d'Ombre et d'Arcane du Mage (MageSig3). Même contrat que spell_ground2.
// 120 coupure du rônin, 121 sol avalé, 122 pavés de Londres, 123 encre du kraken, 124 puits initiatique, 126 ombre de l'éclipse,
// 127 sol du tribunal d'Osiris, 128 maux de Pandore, 129 figures de Chladni, 131 lumière du vitrail, 132 spectre du prisme,
// 133 espace-temps, 134 galaxie, 135 étoile du tarot, 138 sol brisé, 139 rune tracée ;
// face caméra : 125 couronne solaire, 130 vitrail, 136 nappe de brume, 137 miroir du réel, 140 tornade-sablier.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/spell_tools.gdshaderinc"

float polar(vec2 p) { return atan(p.y, p.x) / TURN + 0.5; }
vec3 hue(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }
vec2 spin(vec2 p, float a) { return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }

vec4 slash(vec2 p, vec2 box) { // power = instant où la coupure s'ouvre
	float y = p.y / box.y + 0.5;
	if (y > t / 0.1) return vec4(0.0);
	float d = abs(p.x + 0.16 * (y - 0.5));
	float taper = min(1.0, min(y, 1.0 - y) * 6.0);
	if (t < power) {
		float w = (0.03 + 0.12 * exp(-(t - y * 0.1) * 18.0)) * taper;
		if (d < w) return vec4(1.0);
		if (d < w + 0.07) return vec4(c1.rgb, 0.85);
		float veil = noise(vec2(p.x * 9.0, p.y * 0.8 - t * 4.0));
		return d < 0.6 * taper && veil > 0.45 ? vec4(0.03, 0.0, 0.07, 0.5) : vec4(0.0);
	}
	float s = t - power;
	float open_ = (1.0 - exp(-s * 30.0)) * (1.0 - smoothstep(0.22, dur - power, s));
	float w = open_ * taper * (0.5 + 0.34 * (noise(vec2(p.y * 2.6, 2.0)) - 0.5) + 0.2 * (noise(vec2(p.y * 9.0, 5.0)) - 0.5));
	if (d < w * 0.62) {
		vec2 g = floor(p * 7.5);
		return hash(g) > 0.93 ? vec4(c2.rgb, 1.0) : vec4(mix(vec3(0.01, 0.0, 0.03), c1.rgb * 0.35, step(0.6, noise(p * 2.0 + vec2(0.0, t * 3.0)))), 1.0);
	}
	if (d < w * 0.8) return vec4(c1.rgb, 1.0);
	if (d < w) return vec4(1.0);
	float ink = noise(vec2(p.x * 3.0, p.y * 7.0));
	if (d < w * (1.0 + 1.6 * ink * ink) && ink > 0.5) return vec4(0.03, 0.0, 0.07, open_);
	return vec4(0.0);
}

vec4 devoured(vec2 p, float rad) { // power = instant où tout s'effondre
	float r = length(p) / rad;
	float a = polar(p);
	float shut = 1.0 - smoothstep(0.0, 0.4, t - power);
	float edge = (1.0 - exp(-t * 5.0)) * 0.97 * shut;
	if (r > edge) return vec4(0.0);
	r /= max(0.05, shut);
	float l = log(r + 0.03);
	float pit = 0.2 + 0.012 * sin(t * 9.0);
	if (r < pit) return vec4(0.0, 0.0, 0.01, 1.0);
	if (r < pit + 0.035) return vec4(c1.rgb, 1.0);
	// Le sol, découpé en dalles que la rotation arrache et entraîne.
	vec2 g = vec2(a * 26.0 + (t * 2.6 - l * 3.4), l * 6.5 + t * 2.3);
	vec2 id = vec2(mod(floor(g.x), 26.0), floor(g.y));
	vec2 f = fract(g);
	float solid = smoothstep(0.42, 0.96, r);
	bool tile = hash(id) < solid && f.x > 0.12 && f.y > 0.14;
	if (r > 0.86 && !tile) return vec4(0.0);
	vec3 c = c1.rgb * 0.07;
	float fil = fract(a * 3.0 - l * 1.3 + t * 1.6); // filaments de lumière avalés
	float n = noisep(vec2((a + t * 0.55) * 24.0, l * 4.0), 24.0);
	float hot = smoothstep(0.75, pit, r);
	if (fil > 0.6) c = c1.rgb * mix(0.16, 0.34, hot);
	if (fil > 0.84 && n > 0.3) c = c1.rgb * mix(0.55, 0.95, hot);
	if (fil > 0.94 && n > 0.5) c = mix(c1.rgb, c2.rgb, hot);
	if (tile) c = (f.y > 0.75 ? 1.5 : 1.0) * mix(vec3(0.17, 0.12, 0.3), vec3(0.3, 0.23, 0.48), hash(id + 5.0));
	return vec4(c, 1.0);
}

float funnel(float v) { return v < 0.0 ? 0.2 + 0.6 * v * v : 0.2 + 0.92 * pow(v, 1.25); }

// Tornade en sablier étranglée par un trou noir : dessous elle avale, dessus elle tourne à l'envers, en couleurs inversées.
// Coupée en tranches indépendantes qui sautent de travers ; power = instant où elle s'effondre dans le trou.
vec4 hourglass(vec2 p, vec2 box) {
	p.y += box.y * 0.13; // le trou est plus bas que le milieu
	float rise = 1.0 - exp(-t * 7.0);
	float s = t - power;
	float fall = smoothstep(0.0, 0.34, s);
	float hole = 0.36 * rise * (1.0 + 0.06 * sin(t * 11.0)) * (1.0 + 0.5 * fall) * (1.0 - smoothstep(0.34, 0.43, s));
	if (hole < 0.02) return vec4(0.0);
	float d = length(p);
	vec2 flat_ = p * vec2(1.0, 4.2); // anneau de lumière couché autour du trou
	float e = length(flat_);
	float ang = polar(flat_);
	if ((p.y < 0.0 || d > hole + 0.07) && e > hole * 1.5 && e < hole * 3.0) {
		float k = (e - hole * 1.5) / (hole * 1.5);
		float n = noisep(vec2((ang + t * 1.3) * 12.0, k * 3.0), 12.0);
		if (n > 0.55 * k * k + 0.05) {
			vec3 c = k < 0.34 ? vec3(1.0) : (k < 0.7 ? vec3(1.0, 0.8, 0.55) : c2.rgb);
			return vec4(c * (p.x < 0.0 ? 1.0 : 0.72), 1.0); // le côté qui vient vers nous brille plus
		}
	}
	if (d < hole) return vec4(0.0, 0.0, 0.01, 1.0);
	if (d < hole + 0.07) return vec4(1.0);
	float bend = hole * hole / (d * d);
	vec2 q = spin(p * (1.0 - 0.8 * bend), 0.9 * bend); // la lumière se courbe autour du trou
	q /= max(vec2(0.02), rise * vec2(1.0 - 0.92 * fall, 1.0 - fall));
	vec4 back = vec4(0.0);
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0; // face avant, puis face arrière
		float big = funnel(q.y / (q.y > 0.0 ? 1.62 : 0.95));
		float y = q.y + side * 0.24 * sqrt(max(0.0, big * big - q.x * q.x));
		float cell = floor(y / 0.1334);
		float v = (cell + 0.5) * 0.1334 / (cell < 0.0 ? 0.95 : 1.62);
		float jump = hash(vec2(cell, floor(t * 11.0)));
		float x = q.x - 0.2 * v * sin(v * 3.6 - t * 6.0) - (jump > 0.9 ? 0.27 : (jump < 0.08 ? -0.27 : 0.0));
		float wide = funnel(v);
		if (abs(v) > 1.0 || abs(x) > wide) continue;
		float a = asin(x / wide) / TURN;
		if (k == 1) a = 0.5 - a;
		bool up = v > 0.0;
		float run = (up ? -1.0 : 1.0) * t * 1.7;
		float n = noisep(vec2((a + run) * 14.0, cell * 0.8), 14.0);
		if (abs(v) > 0.7 + 0.36 * n) continue; // bords effilochés
		float band = fract(a * 2.0 + (up ? -3.4 : 1.8) * abs(v) + run * 2.0 + 0.12 * n);
		if (n < 0.2 && band < 0.5) continue; // trouées
		float hot = 1.0 - smoothstep(0.1, 0.55, abs(v));
		vec3 c;
		if (up) {
			c = band > 0.74 ? vec3(0.02, 0.0, 0.05) : (band > 0.58 ? c1.rgb * 0.55 : (band > 0.4 ? c1.rgb : (band > 0.16 ? c2.rgb : vec3(1.0))));
		} else {
			c = band > 0.86 ? mix(c2.rgb, vec3(1.0, 0.8, 0.55), hot) : (band > 0.62 ? c1.rgb * 1.15 : (band > 0.34 ? c1.rgb * 0.62 : c1.rgb * 0.3));
		}
		if (abs(x) > wide - 0.07) c = up ? c1.rgb : c2.rgb; // liseré
		if (k == 0) return vec4(c * (0.72 + 0.28 * step(x, wide * 0.35)), 1.0);
		back = vec4(mix(c * 0.3, c1.rgb * 0.3, 0.6), 1.0);
	}
	return back;
}

vec4 cobbles(vec2 p, float rad) {
	float r = length(p) / rad;
	float edge = (1.0 - exp(-t * 7.0)) * (0.86 + 0.12 * noise(p * 2.4)) * mix(0.5, 1.0, fade_out(0.5));
	if (r > edge) return vec4(0.0);
	vec2 g = p * vec2(2.5, 3.4);
	g.x += 0.5 * mod(floor(g.y), 2.0);
	vec2 f = fract(g) - 0.5;
	float h = hash(floor(g));
	float bevel = max(abs(f.x), abs(f.y));
	vec3 c = mix(vec3(0.11, 0.1, 0.17), vec3(0.22, 0.2, 0.31), h);
	if (f.y > 0.2) c *= 1.35;
	if (bevel > 0.41) c = vec3(0.045, 0.035, 0.08);
	vec2 q = (p - vec2(0.5, 0.36) * rad) / rad; // halo du réverbère
	float d = length(q * vec2(1.0, 1.3));
	float on = step(0.35, t) * (0.9 + 0.1 * step(0.2, hash(vec2(floor(t * 14.0), 3.0))));
	float lit = d < 0.32 ? 1.1 : (d < 0.55 ? 0.65 : (d < 0.85 ? 0.3 : 0.08));
	c += c2.rgb * lit * on * (bevel > 0.41 ? 0.12 : 0.24 + 0.34 * h);
	return vec4(c, r > edge - 0.09 ? 0.55 : 0.97);
}

vec4 fogbank(vec2 p, vec2 box) { // power = graine
	float n = noise(vec2(p.x * 1.0 + t * 0.55 + power, p.y * 2.6)) * 0.62 + noise(vec2(p.x * 2.8 - t * 0.8, p.y * 5.5 + 7.0 + power)) * 0.38;
	float side = 1.0 - pow(abs(p.x) / box.x * 2.0, 3.0);
	float high = 1.0 - smoothstep(0.05, 0.5, abs(p.y) / box.y);
	float v = n * side * high * smoothstep(0.0, 0.5, t) * fade_out(0.6);
	float a = v > 0.42 ? 0.62 : (v > 0.3 ? 0.42 : (v > 0.18 ? 0.2 : 0.0));
	return vec4(mix(c1.rgb, c2.rgb, cut(v * 1.4, 4.0)), a);
}

vec4 inksplat(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float wave = 1.0 - exp(-t * 6.5);
	float left = fade_out(0.55);
	float jets = 0.35 * noisep(vec2(a * 26.0, 1.0), 26.0) + 0.65 * pow(abs(cos(a * TURN * 4.0)), 3.0);
	float reach = wave * (0.46 + 0.5 * jets);
	float crest = wave * 0.95;
	float n = noisep(vec2(a * 34.0, r * 7.0 - t * 5.0), 34.0);
	if (t < 0.7 && abs(r - crest) < 0.05 + 0.05 * n && n > 0.35) return vec4(n > 0.6 ? c2.rgb : c1.rgb, 1.0 - t / 0.75);
	if (r > reach || noise(p * 5.0) > left * 1.15) return vec4(0.0);
	vec3 c = vec3(0.035, 0.01, 0.07);
	float gloss = noise(p * vec2(3.2, 4.6) + vec2(0.0, t * 0.6));
	if (gloss > 0.62) c = c1.rgb * 0.5;
	if (gloss > 0.76) c = c1.rgb;
	if (r > reach - 0.035) c = c1.rgb * 0.75;
	return vec4(c, 1.0);
}

vec4 well(vec2 p, float rad) { // power = lueur du fond
	float r = length(p) / rad;
	float a = polar(p) + t * 0.045;
	float open_ = 0.84 * min(1.0 - exp(-t * 6.0), fade_out(0.4));
	float left = fade_out(0.12);
	if (r > open_ + 0.13 || r > 0.98) return vec4(0.0);
	if (r > open_) { // margelle
		float st = fract(a * 26.0 + step(open_ + 0.065, r) * 0.5);
		float h = hash(vec2(floor(a * 26.0 + step(open_ + 0.065, r) * 0.5), 1.0));
		vec3 m = mix(vec3(0.3, 0.27, 0.42), vec3(0.46, 0.42, 0.6), h);
		if (st < 0.09 || abs(r - open_ - 0.065) < 0.008) m = vec3(0.08, 0.06, 0.13);
		if (r < open_ + 0.02) m = c2.rgb;
		return vec4(m, left);
	}
	float u = r / open_;
	float d = 1.0 / max(u, 0.02) - 1.0;
	if (u < 0.3) { // rose des vents, tout au fond
		float ray = abs(fract(a * 8.0) - 0.5) * 2.0;
		float star = 0.07 + 0.21 * pow(ray, 3.0) * (step(0.5, fract(a * 4.0 + 0.25)) * 0.35 + 0.65) * (0.8 + 0.2 * power);
		vec3 f = u < star ? c2.rgb * (0.85 + 0.5 * power) : c1.rgb * (0.25 + 0.7 * power);
		return vec4(f, left);
	}
	float lvl = d * 1.55 + a - t * 0.55;
	float fl = fract(lvl);
	float id = floor(lvl);
	float col = fract(a * 15.0) - 0.5;
	float shade = 1.0 / (1.0 + d * 0.62);
	vec3 stone = mix(vec3(0.34, 0.3, 0.48), vec3(0.52, 0.47, 0.68), hash(vec2(floor(a * 15.0), id)));
	vec3 c = stone;
	if (fl < 0.2) c = stone * 1.5 * (fract(a * 45.0) < 0.12 ? 0.6 : 1.0); // marches
	else if (fl < 0.27) c = stone * 0.35;
	else {
		float arch = 0.33 * sqrt(max(0.0, 1.0 - pow(max(0.0, fl - 0.7) / 0.22, 2.0)));
		if (fl < 0.92 && abs(col) < arch) {
			c = vec3(0.03, 0.015, 0.06);
			if (mod(floor(a * 15.0) + id, 3.0) < 0.5 && abs(col) < 0.13 && fl > 0.35 && fl < 0.72) { // torches
				float fk = 0.7 + 0.3 * hash(vec2(floor(t * 12.0), floor(a * 15.0) + id));
				return vec4(mix(c1.rgb, c2.rgb, step(abs(col), 0.07)) * fk * 1.2, left);
			}
		} else if (abs(col) > 0.4) c = stone * 1.2;
	}
	return vec4(c * shade * (0.9 + 0.6 * power * (1.0 - u)), left);
}

vec4 corona(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float grow = 1.0 - exp(-t * 16.0);
	float left = fade_out(0.35);
	if (r < 0.31) return vec4(0.01, 0.0, 0.03, left);
	vec2 q = p / rad - vec2(0.215, 0.215);
	float bead = length(q);
	float gem = 0.17 * exp(-t * 2.4);
	if (bead < gem || (min(abs(q.x), abs(q.y)) < 0.014 && bead < gem * 3.2)) return vec4(1.0, 1.0, 1.0, left); // diamant
	if (r < 0.34) return vec4(1.0, 1.0, 1.0, left);
	float ray = 0.55 * noisep(vec2(a * 13.0, t * 0.9), 13.0) + 0.45 * noisep(vec2(a * 44.0, 5.0 + t * 1.6), 44.0);
	float len = 0.37 + 0.72 * pow(ray, 1.7) * grow * left;
	if (r > len) return vec4(0.0);
	float k = cut(1.0 - (r - 0.34) / max(0.01, len - 0.34), 5.0);
	return vec4(mix(c1.rgb, c2.rgb, k), (0.35 + 0.65 * k) * left);
}

vec4 umbra(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float in_ = 1.0 - exp(-t * 13.0);
	float left = fade_out(0.6);
	float edge = in_ * (0.9 + 0.08 * noisep(vec2(a * 22.0, t * 2.5), 22.0));
	if (r > edge) return vec4(0.0);
	if (r > edge - 0.035) return vec4(c2.rgb, left);
	if (r > edge - 0.09) return vec4(c1.rgb, left);
	vec2 g = p / 0.72 + vec2(0.5 * mod(floor(p.y / 0.72), 2.0), 0.0); // croissants projetés
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5 - 0.22 * (vec2(hash(id), hash(id + 9.0)) - 0.5);
	f = spin(f, t * 0.9 + 0.5);
	float phase = 0.05 + 0.07 * min(1.0, t * 0.9);
	if (length(f) < 0.31 && length(f - vec2(phase, phase * 0.6) * 1.25) > 0.26 && hash(id + 4.0) > 0.12) return vec4(mix(c2.rgb, vec3(1.0, 0.86, 0.5), 0.55), left * in_);
	return vec4(vec3(0.02, 0.005, 0.06) + c1.rgb * 0.13 * step(0.6, noise(p * 1.6 + t * 0.4)), 0.86 * left);
}

vec4 duat(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float left = fade_out(0.5);
	if (fract(a + 0.25) > t * 2.6 || r > 0.98) return vec4(0.0);
	vec3 gold = mix(vec3(0.62, 0.36, 0.1), vec3(1.0, 0.82, 0.38), step(0.45, noise(p * 3.0 + t * 1.4)));
	if (r > 0.955 || abs(r - 0.79) < 0.012) return vec4(gold, left);
	if (r > 0.79) { // hiéroglyphes : petites figures symétriques
		float n = 34.0;
		float cell = floor(a * n);
		vec2 f = vec2(abs(fract(a * n) - 0.5) * 2.0, (r - 0.802) / 0.153);
		vec2 b = floor(f * vec2(4.0, 7.0));
		bool on = f.x < 0.72 && f.y > 0.08 && f.y < 0.92 && hash(b + vec2(cell * 3.1, cell)) > 0.5;
		float wake = exp(-abs(fract(a - t * 0.5) - 0.5) * 9.0);
		return vec4(on ? mix(gold, vec3(1.0), wake) : vec3(0.1, 0.04, 0.16), left);
	}
	float ray = abs(fract(a * 20.0) - 0.5);
	if (r < 0.1) return vec4(mix(gold, vec3(1.0, 0.95, 0.8), 0.5), left);
	if (r < 0.13) return vec4(0.16, 0.05, 0.2, left);
	if (r < 0.17) return vec4(gold, left);
	float hand = 0.56 + 0.12 * step(0.5, fract(a * 10.0));
	if (r < hand && ray < 0.1 * (1.0 - r * 0.7)) return vec4(gold * 0.92, left); // rayons d'Aton
	if (abs(r - hand) < 0.03 && ray < 0.2) return vec4(c2.rgb, left);
	float water = abs(fract(r * 16.0 + 0.32 * abs(fract(a * 60.0) - 0.5) * 2.0) - 0.5);
	return vec4(mix(vec3(0.11, 0.03, 0.18), c1.rgb * 0.34, step(water, 0.12)), 0.92 * left);
}

vec4 pandora(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = polar(p);
	float grow = 1.0 - exp(-max(0.0, t - 0.35) * 2.6);
	float left = fade_out(0.6);
	if (r > 0.83 && r < 0.97) { // frise à la grecque
		if (fract(a + 0.25) > t * 1.9) return vec4(0.0);
		int col = int(fract(a * 22.0) * 8.0);
		int row = int((r - 0.83) / 0.14 * 5.0);
		int bits = row == 4 ? 254 : (row == 3 ? 130 : (row == 2 ? 186 : (row == 1 ? 162 : 191)));
		bool on = ((bits >> (7 - col)) & 1) == 1;
		return vec4(on ? mix(c2.rgb, c1.rgb, 0.35 + 0.3 * sin(a * TURN * 3.0 - t * 5.0)) : vec3(0.05, 0.02, 0.09), left * (on ? 1.0 : 0.85));
	}
	float edge = grow * 0.83;
	if (r > edge) return vec4(0.0);
	float l = log(r + 0.08);
	float arm = abs(fract(a * 7.0 + l * 1.1 + 0.5 * (noise(p * 1.8 + t * 0.4) - 0.5) - t * 0.18) - 0.5);
	float w = 0.17 * (1.1 - r / 0.83);
	if (arm < w) return vec4(c2.rgb, 0.9 * left);
	if (arm < w + 0.1) return vec4(c1.rgb, 0.85 * left);
	float n = noise(p * 2.2 + vec2(t * 0.5, -t * 0.3));
	return vec4(mix(vec3(0.05, 0.015, 0.09), c1.rgb * 0.4, step(0.58, n)), 0.72 * left);
}

float plate(vec2 q, float n, float m) {
	return cos(n * q.x) * cos(m * q.y) - cos(m * q.x) * cos(n * q.y);
}
vec4 chladni(vec2 p, float rad) { // power = durée d'une figure
	float r = length(p) / rad;
	float edge = 1.0 - exp(-t * 11.0);
	float left = fade_out(0.45);
	if (r > edge * 0.97) return vec4(0.0);
	if (r > edge * 0.97 - 0.03) return vec4(c2.rgb, left);
	float k = t / power;
	float i = floor(k);
	float mixing = smoothstep(0.0, 0.35, fract(k));
	vec2 q = p / rad * 3.1416;
	float n0 = 2.0 + mod(i + 3.0, 4.0);
	float n1 = 2.0 + mod(i, 4.0);
	float f = mix(plate(q, n0, n0 + 1.0 + mod(i + 1.0, 2.0) * 2.0), plate(q, n1, n1 + 1.0 + mod(i, 2.0) * 2.0), mixing);
	float shake = 1.0 - mixing;
	float grain = hash(floor(p * TEXELS) + floor(t * 20.0) * shake);
	if (abs(f) < 0.1 + 0.1 * grain) return vec4(mix(vec3(1.0, 0.9, 0.62), vec3(1.0), step(0.6, grain)), left);
	if (shake > 0.3 && grain > 0.88) return vec4(1.0, 0.9, 0.62, left);
	float sheen = 0.5 + 0.5 * sin(f * 7.0 - t * 16.0);
	return vec4(mix(c1.rgb * 0.16, c1.rgb * 0.5, cut(sheen * abs(f) * 0.8, 4.0)), 0.93 * left);
}

vec3 pane(float h) { // teintes des verres
	return h < 0.2 ? vec3(0.42, 0.16, 0.88) : (h < 0.36 ? vec3(0.8, 0.36, 1.0) : (h < 0.52 ? vec3(0.12, 0.3, 0.9) : (h < 0.66 ? vec3(0.95, 0.24, 0.5) : (h < 0.8 ? vec3(1.0, 0.72, 0.2) : (h < 0.95 ? vec3(0.16, 0.75, 0.72) : vec3(0.92, 0.86, 1.0))))));
}
vec4 stained(vec2 p, vec2 box, bool cast_) { // power = durée de l'assemblage
	float y = p.y / box.y + 0.5;
	float bay = 1.0;
	float edge;
	vec2 id;
	float lead;
	float rose = length(p - vec2(0.0, box.y * 0.04));
	float rr = box.y * 0.44;
	if (rose < rr) { // rosace
		float a = polar(p - vec2(0.0, box.y * 0.04));
		float ring = floor(rose / rr * 3.0);
		float n = ring < 0.5 ? 6.0 : (ring < 1.5 ? 12.0 : 24.0);
		id = vec2(floor(a * n), ring + 40.0);
		lead = min(abs(fract(a * n + 0.5) - 0.5) / n * TURN * rose, min(fract(rose / rr * 3.0), 1.0 - fract(rose / rr * 3.0)) * rr / 3.0);
		id.x = ring < 0.5 ? 0.0 : mod(id.x, 2.0) + ring * 3.0;
		edge = rr - rose;
	} else { // lancettes
		float x = p.x / bay;
		float i = floor(x);
		float fx = (fract(x) - 0.5) * bay;
		float top = 0.84 - 1.35 * fx * fx - 0.12 * abs(fx) + 0.1 * step(0.5, mod(i, 2.0));
		if (y > top || abs(p.x) > box.x * 0.5 - 0.05) return vec4(0.0);
		edge = min(0.5 * bay - abs(fx), (top - y) * box.y);
		if (rose < rr + 0.07) edge = 0.0;
		vec2 g = p * vec2(2.7, 2.3);
		vec2 c = floor(g);
		float b1 = 9.0;
		float b2 = 9.0;
		for (int yy = -1; yy <= 1; yy++) for (int xx = -1; xx <= 1; xx++) {
			vec2 q = c + vec2(float(xx), float(yy));
			float d = length(g - q - 0.5 - 0.75 * (vec2(hash(q), hash(q + 17.0)) - 0.5));
			if (d < b1) { b2 = b1; b1 = d; id = q; } else if (d < b2) b2 = d;
		}
		lead = (b2 - b1) * 0.2;
	}
	float h = hash(id + 3.0);
	float born = hash(id + 8.0) * power;
	if (rose < rr) born = power * (0.35 + 0.2 * (id.y - 40.0));
	float out_ = dur - 0.6 + 0.55 * hash(id + 5.0);
	if (t < born || t > out_) return vec4(0.0);
	vec3 c = pane(h);
	if (cast_) return vec4(c, 0.3 * (1.0 - smoothstep(0.1, 0.5, 0.5 - y)) * step(0.05, edge));
	if (edge < 0.055 || lead < 0.028) return vec4(0.06, 0.04, 0.1, 1.0);
	c *= 0.72 + 0.35 * noise(p * 5.0);
	float ray = fract((p.x + p.y * 0.7) * 0.11 - t * 0.55);
	if (ray < 0.1) c += 0.5;
	c = mix(vec3(1.0), c, smoothstep(0.0, 0.16, t - born));
	return vec4(c, 0.9);
}

vec4 spectrum(vec2 p, vec2 box) {
	float y = p.y / box.y + 0.5;
	if (y > t / 0.12) return vec4(0.0);
	float left = fade_out(0.4);
	float half_ = mix(0.12, box.x * 0.5, smoothstep(0.0, 0.8, y));
	float x = p.x / half_;
	if (abs(x) > 1.0) return vec4(0.0);
	float band = floor((x + 1.0) * 3.5);
	vec3 c = mix(hue(band / 7.0 * 0.83), vec3(1.0), 0.12);
	float flow = noise(vec2(band * 5.0, p.y * 1.6 - t * 14.0));
	c = mix(c * 0.62, mix(c, vec3(1.0), 0.45), cut(flow, 4.0));
	c = mix(c, vec3(1.0), exp(-y * 9.0) + 0.7 * exp(-t * 9.0));
	return vec4(c, (0.6 + 0.35 * flow) * left);
}

vec4 spacetime(vec2 p, float rad) { // power = écart signé du pendule
	float r = length(p) / rad;
	float in_ = 1.0 - exp(-t * 5.0);
	float left = fade_out(0.45);
	if (r > in_ * 0.98) return vec4(0.0);
	float phi = 0.5 + 0.42 * t;
	vec2 bob = vec2(cos(phi), sin(phi)) * power;
	vec2 q = p - bob;
	float d = length(q);
	float dip = exp(-d * d * 0.85);
	vec2 g = p - q * dip * 0.72 / (0.35 + d * 0.6);
	vec2 f = abs(fract(g * 1.9) - 0.5);
	float line_ = max(f.x, f.y);
	if (r > in_ * 0.98 - 0.03) return vec4(c2.rgb, left);
	if (line_ > 0.44) return vec4(mix(c1.rgb * 0.85, c2.rgb, cut(dip * 1.4, 4.0)), left);
	vec3 c = mix(vec3(0.05, 0.03, 0.13), c1.rgb * 0.34, cut(dip, 5.0));
	float ring = abs(fract(d * 1.4 - t * 0.9) - 0.5);
	if (ring < 0.05) c += c1.rgb * 0.28;
	if (hash(floor(p * 7.5)) > 0.975) c = c2.rgb;
	return vec4(c, 0.92 * left);
}

vec4 galaxy(vec2 p, float rad) {
	float r = length(p) / rad;
	float in_ = 1.0 - exp(-t * 5.5);
	float left = fade_out(0.5);
	if (r > in_ * 0.98) return vec4(0.0);
	float a = polar(p) - t * 0.175;
	float n = noise(spin(p, -t * 1.1) * 2.1);
	float arm = abs(fract(a * 2.0 - log(r + 0.06) * 0.62 + 0.12 * (n - 0.5)) - 0.5) * 2.0;
	float dens = pow(1.0 - arm, 0.95) * (1.0 - smoothstep(0.72, 1.0, r)) * (0.55 + 0.75 * n) + exp(-r * 9.0) * 1.3;
	float k = cut(dens, 6.0);
	vec3 c = mix(vec3(0.05, 0.02, 0.14), c1.rgb * 0.75, smoothstep(0.0, 0.4, k));
	c = mix(c, vec3(1.0, 0.42, 0.72), smoothstep(0.35, 0.7, k) * step(0.45, noise(p * 1.3 + 5.0)));
	c = mix(c, c2.rgb, smoothstep(0.62, 1.0, k));
	float rim = 1.0 - smoothstep(0.7, 0.98, r);
	return vec4(c, clamp(0.55 + k, 0.0, 1.0) * (0.35 + 0.65 * rim) * left);
}

vec4 starcard(vec2 p, float rad) {
	float r = length(p) / rad;
	float in_ = 1.0 - exp(-t * 14.0);
	float left = fade_out(0.35);
	float a = polar(p);
	float ray = abs(fract(a * 8.0 + 0.5) - 0.5) * 2.0;
	float big = step(0.5, fract(a * 4.0 + 0.25));
	float star = (big > 0.5 ? 0.95 : 0.62) * pow(1.0 - ray, 2.2) + 0.14;
	star *= in_;
	if (r < star * 0.6) return vec4(1.0, 1.0, 1.0, left);
	if (r < star) return vec4(c2.rgb, left);
	if (abs(r - 0.74 * in_) < 0.03) return vec4(1.0, 0.8, 0.35, left);
	return r < 0.74 * in_ ? vec4(c1.rgb * 0.3, 0.7 * left) : vec4(0.0);
}

vec4 mirror(vec2 p, vec2 box) { // power = instant où il éclate
	vec2 q = p / (box * 0.5);
	float r = length(q);
	if (r > 1.0) return vec4(0.0);
	float a = polar(q);
	float sector = floor(a * 15.0);
	float heal = dur - 0.7;
	if (t > power && t < heal + 0.45) {
		float jag = 0.62 + 0.36 * hash(vec2(sector, 2.0)) - 0.22 * abs(fract(a * 15.0) - 0.5) - max(0.0, t - heal - 0.03 * mod(sector * 4.0, 15.0) * 0.6) * 5.0;
		jag *= min(1.0, 0.75 + (t - power) * 5.0);
		if (r < jag) { // l'autre côté : une ville à l'envers sous une lune annelée
			float x = floor(p.x * 3.4 + t * 0.3);
			float roof = box.y * (0.44 - 0.12 - 0.34 * hash(vec2(x, 6.0)) * (0.5 + 0.5 * abs(q.x)));
			vec3 sky = mix(vec3(1.0, 0.45, 0.62), vec3(0.24, 0.07, 0.5), cut(q.y * 0.5 + 0.5, 7.0));
			vec2 m = p - vec2(-0.5, -0.32);
			if (length(m) < 0.42) sky = mix(vec3(1.0, 0.9, 0.75), vec3(1.0, 0.68, 0.5), step(0.1, m.x + m.y * 0.4));
			if (abs(length(spin(m, 0.35) * vec2(1.0, 3.4)) - 0.68) < 0.07 && (length(m) > 0.42 || m.y < 0.0)) sky = vec3(1.0);
			if (hash(floor(p * 7.5)) > 0.97) sky = vec3(1.0);
			if (p.y > roof) {
				sky = vec3(0.09, 0.03, 0.2);
				vec2 w = fract(p * vec2(6.8, 6.0));
				if (w.x > 0.3 && w.x < 0.7 && w.y > 0.35 && w.y < 0.75 && hash(floor(p * vec2(6.8, 6.0))) > 0.5) sky = vec3(1.0, 0.8, 0.4);
			}
			return vec4(sky, 1.0);
		}
		if (r < jag + 0.035) return vec4(1.0);
		if (r < jag + 0.075) return vec4(c1.rgb, 1.0);
	}
	float reach = t < 0.12 ? 0.0 : (t < 0.36 ? 0.5 : (t < power ? 0.82 : 1.0));
	float fade = t > heal + 0.45 ? fade_out(0.25) : 1.0;
	float web = fract(a * 15.0 + 0.16 * sin(r * 9.0 + sector));
	float spoke = min(web, 1.0 - web) / 15.0 * TURN * r * box.x * 0.5;
	float hoop = abs(fract(r * 4.2 + 0.3 * hash(vec2(sector, 1.0)) - 0.1 * abs(fract(a * 15.0) - 0.5)) - 0.5) / 4.2 * box.x * 0.5;
	bool line_ = r < reach && (spoke < 0.03 || (hoop < 0.03 && hash(vec2(sector, floor(r * 4.2))) > 0.35));
	if (line_) return vec4(mix(c2.rgb, vec3(1.0), step(0.5, hash(vec2(sector, floor(t * 14.0))))), 0.95 * fade * (1.0 - smoothstep(0.9, 1.0, r)));
	float sheen = fract(p.x * 0.22 + p.y * 0.3 - t * 0.8);
	float glass = (r < reach ? 0.16 + 0.12 * hash(vec2(sector, floor(r * 4.2) + 3.0)) : 0.1) + (sheen < 0.12 ? 0.3 : 0.0);
	return vec4(c2.rgb, glass * fade * (1.0 - smoothstep(0.8, 1.0, r)) * min(1.0, t * 14.0));
}

vec4 fracture(vec2 p, float rad) {
	float r = length(p) / rad;
	float reach = (1.0 - exp(-t * 18.0)) * (0.8 + 0.2 * noise(p * 2.0));
	float left = fade_out(0.6);
	if (r > reach) return vec4(0.0);
	vec2 q = p * (1.25 - 0.45 * r);
	float d = cracks(q);
	float w = 0.13 * (1.0 - r) + 0.02;
	vec2 id = floor(q);
	if (d < w) return vec4(d < w * 0.5 ? c2.rgb : c1.rgb, left);
	if (d < w + 0.05) return vec4(0.04, 0.0, 0.09, left);
	return hash(id) > 0.72 ? vec4(hash(floor(p * 7.5)) > 0.95 ? c2.rgb : vec3(0.09, 0.02, 0.2), 0.8 * left * (1.0 - r)) : vec4(0.0);
}

vec4 drawnrune(vec2 p, float rad) { // power = durée du tracé
	float r = length(p) / rad;
	float a = fract(polar(p) + 0.25);
	float front = t / power;
	float left = fade_out(0.4);
	float glow = 0.6 + 0.4 * sin(t * 9.0);
	vec4 c = r < 0.9 ? vec4(c1.rgb * 0.22, 0.55 * smoothstep(0.7, 1.2, front) * left) : vec4(0.0);
	float d = a < front ? min(abs(r - 0.88), abs(r - 0.76)) : 9.0;
	if (a < front && r > 0.77 && r < 0.87 && fract(a * 24.0) > 0.45 && hash(vec2(floor(a * 24.0), floor((r - 0.77) * 30.0))) > 0.4) d = 0.0; // signes
	for (int i = 0; i < 7; i++) { // étoile à sept branches
		float k = (front - 1.0) * 9.0 - float(i);
		if (k <= 0.0) break;
		float a0 = (float(i) * 3.0 / 7.0 + 0.25) * TURN;
		float a1 = (float(i + 1) * 3.0 / 7.0 + 0.25) * TURN;
		vec2 p0 = vec2(cos(a0), sin(a0)) * 0.74;
		d = min(d, seg(p / rad, p0, mix(p0, vec2(cos(a1), sin(a1)) * 0.74, min(1.0, k))));
	}
	if (d < 0.028) return vec4(mix(c2.rgb, vec3(1.0), glow), left);
	if (d < 0.07) return vec4(c1.rgb, 0.85 * left);
	return c;
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	float rad = size.x * 0.5;
	vec4 c;
	if (mode == 120) c = slash(p, size);
	else if (mode == 121) c = devoured(p, rad);
	else if (mode == 122) c = cobbles(p, rad);
	else if (mode == 123) c = inksplat(p, rad);
	else if (mode == 124) c = well(p, rad);
	else if (mode == 125) c = corona(p, rad);
	else if (mode == 126) c = umbra(p, rad);
	else if (mode == 127) c = duat(p, rad);
	else if (mode == 128) c = pandora(p, rad);
	else if (mode == 129) c = chladni(p, rad);
	else if (mode == 130) c = stained(p, size, false);
	else if (mode == 131) c = stained(p * vec2(1.0, -1.0), size, true);
	else if (mode == 132) c = spectrum(p, size);
	else if (mode == 133) c = spacetime(p, rad);
	else if (mode == 134) c = galaxy(p, rad);
	else if (mode == 135) c = starcard(p, rad);
	else if (mode == 136) c = fogbank(p, size);
	else if (mode == 137) c = mirror(p, size);
	else if (mode == 138) c = fracture(p, rad);
	else if (mode == 140) c = hourglass(p, size);
	else c = drawnrune(p, rad);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
