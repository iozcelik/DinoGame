shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

varying vec3 impact;

// A ripple lies flat on the pond. Individual airborne particles move
// in world space with the initial impulse and their own flight time.
void vertex() {
	impact = INSTANCE_CUSTOM.rgb;
	if (impact.x < .25) {
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX.x, .0, VERTEX.y, 1.);
	} else {
		float width = length(MODEL_MATRIX[0].xyz);
		vec3 center = MODELVIEW_MATRIX[3].xyz;
		POSITION = PROJECTION_MATRIX * vec4(center + VERTEX * width, 1.);
	}
}

void fragment() {
	vec2 p = UV * 2. - 1.;
	float r = length(p);
	float t = impact.y;
	float opacity;
	vec3 tint;
	if (impact.x < .25) {
		float wobble = .024 * sin(23. * p.x + 3. * t) * cos(19. * p.y);
		float band = 1. - smoothstep(.01, .066, abs(r - .88 + wobble));
		float inner = 1. - smoothstep(.0, .061, abs(r - .58 + wobble));
		opacity = (.66 * band + .27 * inner) * (1. - t) * (1. - t);
		tint = vec3(.79, .95, .96);
	} else if (impact.x < .75) {
		opacity = .32 * (1. - smoothstep(.07, .98, r)) * (1. - t);
		tint = vec3(.84, .71, .55);
	} else {
		opacity = .81 * (1. - smoothstep(.1, .98, r)) * (1. - t * t);
		tint = vec3(.80, .95, 1.);
	}
	ALBEDO = tint * impact.z;
	ALPHA = opacity;
}
