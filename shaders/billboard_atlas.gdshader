// Sprites d'unités (MultiMesh) : quad face caméra, image tirée de l'atlas.
// INSTANCE_CUSTOM = rectangle UV dans l'atlas, COLOR = teinte (flash, statuts).
// COLOR.a = 1 d'ordinaire. Dépouilles (BattleFeel) : 2 × cran de rotation (32 crans) + part encore visible (dissolution).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform sampler2D atlas : source_color, filter_nearest;
uniform bool upright = false;
uniform float upright_stretch = 1.0;

varying vec4 v_rect;
varying vec4 v_tint;
varying float v_left;

void vertex() {
	v_rect = INSTANCE_CUSTOM;
	v_tint = COLOR;
	float turn = floor(COLOR.a * 0.5);
	v_left = COLOR.a - 2.0 * turn;
	float w = length(MODEL_MATRIX[0].xyz);
	float h = length(MODEL_MATRIX[1].xyz);
	if (turn > 0.5) {
		// Rotation autour du centre du sprite.
		float an = turn * 6.2831853 / 32.0;
		vec2 q = vec2(VERTEX.x * w, (VERTEX.y - 0.5) * h);
		q = vec2(q.x * cos(an) + q.y * sin(an), q.y * cos(an) - q.x * sin(an));
		VERTEX = vec3(q.x / w, q.y / h + 0.5, VERTEX.z);
	}
	vec3 right;
	vec3 up;
	vec3 fwd;
	if (upright) {
		right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
		up = vec3(0.0, upright_stretch, 0.0);
		fwd = normalize(cross(right, vec3(0.0, 1.0, 0.0)));
	} else {
		right = INV_VIEW_MATRIX[0].xyz;
		up = INV_VIEW_MATRIX[1].xyz;
		fwd = INV_VIEW_MATRIX[2].xyz;
	}
	mat4 bb = mat4(vec4(right * w, 0.0), vec4(up * h, 0.0), vec4(fwd, 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec4 c = texture(atlas, v_rect.xy + UV * v_rect.zw);
	if (c.a < 0.5) {
		discard;
	}
	ALBEDO = c.rgb * v_tint.rgb;
	if (v_left < 0.98) {
		// Dissolution pixel par pixel, de haut en bas, bord incandescent.
		vec2 cell = floor((v_rect.xy + UV * v_rect.zw) * vec2(textureSize(atlas, 0)));
		float hash = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		float edge = v_left - (hash * 0.6 + (1.0 - UV.y) * 0.4);
		if (edge < 0.0) {
			discard;
		}
		ALBEDO = edge < 0.13 ? v_tint.rgb * 1.3 : c.rgb * v_tint.rgb * 0.45;
	}
}
