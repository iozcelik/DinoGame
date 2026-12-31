shader_type canvas_item;

uniform sampler2D soil : source_color, filter_linear_mipmap, repeat_disable;

void fragment() {
	// The brush edits a tiny, single-channel coverage mask. Sand grains
	// feather the edge without allocating a full-resolution scratch image.
	vec3 dirt = texture(soil, vec2(.515,.046) + UV * vec2(.468,.312)).rgb;
	float grain = dirt.g + texture(soil, vec2(.534,.023) + UV.yx * vec2(.293,.444)).r;
	float clearing = texture(TEXTURE, UV).r;
	float edge = smoothstep(.14, .86, clearing + clamp(.58 - grain, -.36, .09));
	float light = 1. - .52 * (1. - smoothstep(.0, .53, 1. - clearing)) * (1.-edge);
	COLOR = vec4(dirt * vec3(1.24,1.08,.94) * light,1.-edge);
}
