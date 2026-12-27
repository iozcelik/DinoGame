shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment() {
    float distance_to_center = length(UV*2.0-1.0);
    ALBEDO = vec3(0.06,0.18,0.24);
    ALPHA = (1.0-smoothstep(0.37,0.99,distance_to_center))*0.29;
}
