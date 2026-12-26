// Outils communs aux décors de sorts (spell_ground2, spell_ground3).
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
