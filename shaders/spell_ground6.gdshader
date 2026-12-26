// Décors des sorts de Terre du Mage (MageSig4). Même contrat que spell_ground2.
// 150 ronds dans la pierre, 151 jardin de gravier ratissé, 152 chaussée des géants, 153 parvis des moaï, 154 cratère d'éboulement,
// 155 parvis du temple, 156 géode, 157 plaques tectoniques, 158 mer de brume du phare ; dans l'air : 159 rayon du phare.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/spell_tools.gdshaderinc"

// Pavage hexagonal : xy = position dans la case, zw = numéro de la case.
vec4 hexcell(vec2 p) {
	vec2 s = vec2(1.0, 1.7320508);
	vec4 g = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 h = vec4(p - g.xy * s, p - (g.zw + 0.5) * s);
	return dot(h.xy, h.xy) < dot(h.zw, h.zw) ? vec4(h.xy, g.xy) : vec4(h.zw, g.zw + 0.5);
}

float hexedge(vec2 h) { return 0.5 - max(dot(abs(h), vec2(0.5, 0.8660254)), abs(h.x)); }

// Les deux germes les plus proches : x = écart, yz = case du plus proche.
vec3 plates(vec2 p) {
	vec2 g = floor(p);
	vec2 best = vec2(9.0);
	vec2 id = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = g + vec2(float(x), float(y));
			float d = length(p - c - 0.5 - 0.8 * (vec2(hash(c), hash(c + 17.0)) - 0.5));
			if (d < best.x) { best = vec2(d, best.x); id = c; }
			else if (d < best.y) best.y = d;
		}
	}
	return vec3(best.y - best.x, id);
}

vec4 ripples(vec2 p, float rad) {
	float r = length(p * vec2(1.0, 1.12)) / rad;
	float front = 1.0 - exp(-t * 5.0);
	if (r > front) return vec4(0.0);
	float w = sin((r - t * 1.1) * 30.0);
	float keep = (1.0 - t / dur) * smoothstep(0.0, 0.25, r + 0.1);
	if (w > 0.72 - 0.4 * (1.0 - r) * keep) return vec4(c2.rgb, keep);
	if (w < -0.55) return vec4(c1.rgb * 0.3, 0.6 * keep);
	return vec4(c1.rgb, 0.4 * keep * (1.0 - r));
}

vec4 karesansui(vec2 p, float rad) {
	float r = length(p) / rad;
	float a = atan(p.x, p.y) / TURN + 0.5; // le râteau fait le tour
	float edge = 0.93 + 0.05 * noisep(vec2(a * 14.0, 1.0), 14.0);
	if (r > edge || a > t / 0.38) return vec4(0.0);
	if (hash(floor(p * TEXELS)) > fade_out(0.55) * 1.4) return vec4(0.0);
	float line = r < 0.62 ? fract(r * 8.0) : fract(p.y * 3.4 + 0.12 * sin(p.x * 5.0));
	if (abs(r - 0.62) < 0.02) return vec4(c1.rgb * 0.45, 1.0);
	float grain = 0.9 + 0.2 * hash(floor(p * TEXELS) + 3.0);
	vec3 c = line < 0.28 ? c1.rgb * 0.55 : (line < 0.55 ? c1.rgb * 0.85 : c2.rgb);
	float comb = smoothstep(0.1, 0.0, t / 0.38 - a) * step(t, 0.42);
	return vec4(c * grain + comb * 0.5, 0.92);
}

vec4 causeway(vec2 p, vec2 box) { // power = instant de l'accord
	vec4 h = hexcell(p * 3.4);
	vec2 mid = p - h.xy / 3.4;
	float y = mid.y / box.y + 0.5;
	float k = t - y * 0.46;
	float side = abs(mid.x) / (box.x * 0.5);
	if (k < 0.0 || side > 0.72 + 0.28 * hash(h.zw + 4.0)) return vec4(0.0);
	if (hash(h.zw + 9.0) > (dur - t - (1.0 - y) * 0.25) * 2.4) return vec4(0.0);
	float e = hexedge(h.xy);
	if (e < 0.07) return vec4(0.03, 0.03, 0.06, 0.95);
	float l = hash(h.zw);
	vec3 c = c1.rgb * (0.55 + 0.6 * floor(l * 4.0) / 3.0);
	if (e < 0.17 && h.y > 0.0) c *= 1.5;
	c = mix(c, c2.rgb, clamp(exp(-k * 9.0) + 0.85 * exp(-max(0.0, t - power) * 5.0) * step(power, t) * (0.4 + 0.6 * l), 0.0, 1.0));
	return vec4(c, 1.0);
}

vec4 forecourt(vec2 p, vec2 box) { // power = réveil des yeux
	vec2 q = p / box * 2.0;
	float n = noise(p * 4.0) * 0.4 + noise(p * 11.0) * 0.2;
	float d = pow(abs(q.x), 3.0) + pow(abs(q.y), 2.2) + n;
	if (d > 1.05 * min(1.0, t * 6.0) * fade_out(0.4)) return vec4(0.0);
	float glow = smoothstep(power, power + 0.3, t) * (0.6 + 0.4 * sin(t * 2.4 + p.x * 2.0));
	vec2 g = vec2(p.x * 2.6, (p.y + box.y * 0.27) * 2.6); // frise de pétroglyphes
	if (abs(g.y) < 0.5) {
		vec2 f = floor(vec2(abs(fract(g.x) - 0.5) * 2.0 * 3.0, (g.y + 0.5) * 6.0));
		if (fract(g.x) > 0.06 && fract(g.x) < 0.94 && hash(f + floor(g.x) * 7.3) > 0.5) return vec4(mix(c1.rgb * 0.5, c2.rgb, glow), 0.95);
	}
	if (cracks(p * 3.0) < 0.05) return vec4(0.08, 0.05, 0.05, 0.85);
	return vec4(c1.rgb * (0.65 + 0.5 * n), 0.62);
}

vec4 crater(vec2 p, float rad) { // power = grain
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float grow = 1.0 - exp(-t * 16.0);
	float edge = (0.72 + 0.28 * noisep(vec2((a / TURN + 0.5) * 11.0, power), 11.0)) * grow;
	if (r > edge) return vec4(0.0);
	float k = fade_out(0.5);
	float gap = cracks(p * 2.6 + power * 7.0);
	float wide = 0.17 * (1.0 - r * 0.8);
	if (gap < wide) return mix(vec4(0.05, 0.03, 0.03, k), vec4(c2.rgb, 1.0), step(gap, wide * 0.5) * exp(-t * 4.0));
	vec2 id = floor(p * 2.6 + power * 7.0);
	float tilt = 0.75 + 0.45 * hash(id) + (p.y > 0.0 ? 0.12 : -0.1);
	return vec4(c1.rgb * tilt * (0.5 + 0.5 * r), (r < 0.5 ? 0.92 : 0.7) * k);
}

const int KEY[7] = {255, 129, 189, 165, 173, 161, 191};

vec4 parvis(vec2 p, vec2 box) { // power = instant où les colonnes touchent le sol
	float x = abs(p.x) / (box.x * 0.5);
	float grow = clamp(t * 7.0 - x * 0.6, 0.0, 1.0);
	if (grow <= 0.0) return vec4(0.0);
	float k = fade_out(0.6);
	float hit = max(0.0, t - power);
	float open_ = 0.05 * grow + step(power, t) * 0.09 * (1.0 - exp(-hit * 20.0));
	vec3 v = plates(p * vec2(0.85, 1.0) + 3.0);
	float d = v.x * (1.0 + 0.5 * noise(p * 6.0));
	float edge = 1.0 - smoothstep(0.62, 1.0, abs(p.y) / (box.y * 0.5) + 0.25 * noise(p * 2.0));
	if (d < open_ * edge * 1.6) return vec4(mix(vec3(0.05, 0.03, 0.04), c2.rgb, exp(-hit * 6.0) * step(power, t) * step(d, open_ * 0.5)), k);
	float rim = box.y * 0.5 - abs(p.y); // la grecque en bordure, qui saute avec les dalles
	float lift = step(power, t) * 0.25 * (hash(v.yz) - 0.5);
	vec2 g = vec2(p.x * TEXELS, (rim - 0.12 + lift) * TEXELS);
	if (g.y >= 0.0 && g.y < 7.0) {
		int bit = 7 - int(mod(g.x, 8.0));
		if (((KEY[int(g.y)] >> bit) & 1) == 1 && hash(v.yz + 2.0) > hit * 1.1) return vec4(mix(c2.rgb, vec3(1.0), exp(-t * 6.0)), 0.95 * k);
	}
	float l = hash(v.yz + 5.0);
	float shade = step(power, t) * edge;
	return d < open_ * 3.4 && p.y > 0.0 ? vec4(1.0, 0.95, 0.85, 0.3 * edge * k) : (l > 0.5 ? vec4(1.0, 0.95, 0.85, 0.16 * shade * k) : vec4(0.05, 0.02, 0.05, 0.3 * shade * k));
}

vec4 geode(vec2 p, vec2 box) {
	float y = p.y / box.y + 0.5;
	if (y > t / 0.22) return vec4(0.0);
	float zig = 0.5 * (noise(vec2(p.y * 0.8, 3.0)) - 0.5) + 0.2 * (noise(vec2(p.y * 3.1, 8.0)) - 0.5);
	float d = abs(p.x - zig * box.x * 0.35);
	float k = clamp((t - 0.12 - y * 0.24) * 5.0, 0.0, 1.0);
	float shut = 1.0 - smoothstep(dur - 0.75, dur - 0.05, t + (1.0 - y) * 0.15);
	float w = (0.05 + (0.3 + 0.2 * noise(vec2(p.y * 1.7, 5.0))) * (1.0 - (1.0 - k) * (1.0 - k)) * shut) * min(1.0, min(y, 1.0 - y) * 14.0) * box.x * 0.32;
	if (d < w) { // cristaux tapis au fond
		vec3 v = plates(p * 4.2);
		float deep = 1.0 - d / w;
		float l = hash(v.yz);
		if (v.x < 0.1) return vec4(c1.rgb * 0.25, 1.0);
		vec3 c = mix(c1.rgb * 0.45, c1.rgb, l);
		if (l > 0.72) c = mix(c1.rgb, c2.rgb, 0.7);
		if (sin(l * 40.0 + t * 7.0) > 0.86) c = vec3(1.0);
		return vec4(c * (0.6 + 0.6 * deep), 1.0);
	}
	float band = (d - w) / 0.052; // rubans d'agate
	if (band < 7.0 * k * shut) {
		int b = int(band + 0.35 * noise(p * 3.0));
		vec3 c = b == 0 ? vec3(1.0) : (b == 1 ? c2.rgb : (b == 2 ? vec3(0.42, 0.55, 0.78) : (b == 3 ? vec3(0.95, 0.9, 0.82) : (b == 4 ? vec3(0.86, 0.5, 0.24) : (b == 5 ? vec3(0.95, 0.78, 0.5) : vec3(0.3, 0.2, 0.17))))));
		return vec4(c, 1.0);
	}
	float reach = w + 0.62 + 0.4 * noise(vec2(p.y * 2.0, 1.0));
	if (d < reach && cracks(p * 2.4) < 0.1 * (1.0 - (d - w) / (reach - w))) return vec4(0.06, 0.04, 0.05, 0.9 * fade_out(0.4));
	return vec4(0.0);
}

const float SHUT = 1.72; // les plaques se referment

vec4 tectonic(vec2 p, vec2 box) { // power = hauteur de l'épicentre
	float far = length(p - vec2(0.0, power));
	float k = clamp(t * 5.0 - far * 0.32, 0.0, 1.0);
	if (k <= 0.0) return vec4(0.0);
	float open_ = 0.13 * k * (1.0 + 0.25 * sin(t * 5.0)) * (1.0 - smoothstep(SHUT - 0.1, SHUT, t));
	vec2 q = p * 0.42 + 0.05 * vec2(noise(p * 2.0), noise(p * 2.0 + 9.0));
	vec3 v = plates(q);
	float cool = max(0.0, t - SHUT);
	if (t > SHUT) { // la cicatrice refroidit
		if (v.x < 0.03) return vec4(mix(mix(c2.rgb, c1.rgb, min(1.0, cool * 3.0)), vec3(0.06, 0.03, 0.03), smoothstep(0.25, 0.8, cool)), fade_out(0.4));
		return vec4(1.0, 0.85, 0.6, 0.5 * exp(-cool * 9.0));
	}
	if (v.x < open_) {
		if (plates(q + vec2(0.0, 0.075 * k)).x > open_) { // tranche de la plaque : ses strates
			float s = fract(p.y * 5.0 + noise(p * 3.0));
			return vec4(s < 0.35 ? vec3(0.2, 0.12, 0.1) : (s < 0.7 ? vec3(0.42, 0.29, 0.21) : vec3(0.6, 0.45, 0.32)), 1.0);
		}
		float m = noise(p * 2.6 + vec2(t * 0.9, -t * 1.6)) * 0.65 + noise(p * 6.0 - t * 1.3) * 0.35;
		return vec4(m > 0.66 ? vec3(1.0, 0.97, 0.75) : (m > 0.48 ? c2.rgb : (m > 0.3 ? c1.rgb : c1.rgb * 0.5)), 1.0);
	}
	if (v.x < open_ + 0.035) return vec4(c2.rgb, 0.75 * k); // arête éclairée par le feu
	float l = hash(v.yz + 5.0) - 0.5 + 0.35 * sin(t * 6.0 + hash(v.yz) * 6.0) * step(0.3, t);
	return l > 0.0 ? vec4(1.0, 0.9, 0.75, 0.22 * l * k) : vec4(0.05, 0.0, 0.05, 0.5 * -l * k);
}

vec4 beacon(vec2 p, float rad) { // power = allumage ; deux faisceaux opposés, 5 rad/s
	float r = length(p) / rad;
	float a = atan(p.y, p.x);
	float go = max(0.0, t - power);
	float turn = go * 5.0;
	float k = fade_out(0.45);
	float edge = 0.86 + 0.14 * noisep(vec2((a / TURN + 0.5) * 12.0, t * 0.7), 12.0);
	if (r > edge) return vec4(0.0);
	float diff = mod(turn - a - TURN * 0.25, TURN * 0.5); // angle depuis le dernier passage
	bool swept = turn > 0.0 && turn > diff;
	if (go > 0.0 && t < dur - 0.6 && (diff < 0.16 || diff > TURN * 0.5 - 0.13)) return vec4(mix(c2.rgb, vec3(1.0), 0.5), 0.85 - 0.45 * r);
	if (!swept) { // la brume qui reste
		float m = noise(p * 1.7 + vec2(t * 0.8, 0.0)) * 0.6 + noise(p * 4.3 - vec2(0.0, t)) * 0.4;
		float puff = cut(m, 4.0);
		return vec4(mix(c1.rgb * 0.3, c1.rgb, puff), (0.45 + 0.45 * puff) * min(1.0, t * 6.0));
	}
	float wave = sin(r * 26.0 - t * 7.0 + 2.0 * noise(p * 3.0)); // une mer calme et dorée derrière le faisceau
	float warm = exp(-diff * 0.9);
	if (wave > 0.8) return vec4(mix(vec3(0.6, 0.95, 1.0), c2.rgb, warm), 0.9 * k);
	if (hash(floor(p * 5.0)) > 0.95 && sin(t * 9.0 + hash(floor(p * 5.0) + 1.0) * 6.0) > 0.4) return vec4(1.0, 1.0, 1.0, k);
	return vec4(mix(vec3(0.12, 0.42, 0.6), c2.rgb * 0.8, warm * 0.7), 0.6 * k);
}

vec4 shaft(vec2 p, vec2 box) {
	float u = p.x / box.x + 0.5;
	float w = mix(0.06, 0.5, u) * box.y;
	float d = abs(p.y) / w;
	if (d > 1.0) return vec4(0.0);
	float dust = noise(vec2(p.x * 3.0 - t * 5.0, p.y * 6.0));
	float a = (d < 0.35 ? 0.62 : (d < 0.7 ? 0.36 : 0.18)) * (1.0 - 0.55 * u) + (dust > 0.72 ? 0.18 : 0.0);
	return vec4(mix(c2.rgb, vec3(1.0), 1.0 - d), a * min(1.0, t * 8.0) * fade_out(0.15));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(size.x, -size.y);
	p = (floor(p * TEXELS) + 0.5) / TEXELS;
	float rad = size.x * 0.5;
	vec4 c;
	if (mode == 150) c = ripples(p, rad);
	else if (mode == 151) c = karesansui(p, rad);
	else if (mode == 152) c = causeway(p, size);
	else if (mode == 153) c = forecourt(p, size);
	else if (mode == 154) c = crater(p, rad);
	else if (mode == 155) c = parvis(p, size);
	else if (mode == 156) c = geode(p, size);
	else if (mode == 157) c = tectonic(p, size);
	else if (mode == 158) c = beacon(p, rad);
	else c = shaft(p, size);
	if (c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
