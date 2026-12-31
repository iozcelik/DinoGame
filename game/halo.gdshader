shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform bool underwater = false;

void fragment() {
	vec2 uv = UV * 2. - 1.;
	float halo = max(0., 1. - dot(uv,uv));
	float core = 1. - smoothstep(.0,.35,length(uv));
	ALBEDO = underwater ? vec3(.09,1.,.78) : vec3(1.,.71,.14);
	ALPHA = (halo * halo * halo * .33 + core * .22) * smoothstep(1., 6., -VERTEX.z);
}
