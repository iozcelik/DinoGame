shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

// Sample the hide in bone space so the relief travels with the animal.
// The three projections share a single material, even across moving limbs.
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 haze = vec3(.68,.77,.79);
uniform float haze_start = 13.;
uniform float haze_end = 90.;
uniform vec3 shade_tint = vec3(1.);
varying vec3 local;
varying vec3 normal_local;
varying vec3 zenith;

void vertex() {
    COLOR = clamp(CUSTOM0, 0., 1.);
    local = VERTEX;
    normal_local = NORMAL;
    zenith = (VIEW_MATRIX * vec4(0.,1.,0.,0.)).xyz;
}

float scales(vec2 p) {
    vec2 uv = abs(fract(p * .5) * 2. - 1.);
    return texture(atlas, vec2(.518) + uv * .469).g;
}

void fragment() {
    vec3 n = normalize(NORMAL);
    vec3 weights = normal_local * normal_local;
    weights *= weights;
    weights /= max(dot(weights,vec3(1.)),.001);
    vec3 p = local * .956;
    vec3 pat = vec3(scales(p.zy),scales(p.xz),scales(p.xy));
    // Vertex alpha controls scale relief. Teeth and mouth lining are smoother.
    float bump = dot(pat,weights);
    float grain = clamp((bump - .438) * .896,-.31,.217);
    // Derivatives of the height field in the local tangent plane.
    vec3 dx = dFdx(VERTEX);
    vec3 dy = dFdy(VERTEX);
    vec3 u = cross(dy,n);
    vec3 v = cross(n,dx);
    float area = dot(dx,u);
    vec3 grad = u * dFdx(bump) + v * dFdy(bump);
    n = normalize(n - sign(area) * grad * (.009 * COLOR.a) / max(.000001,abs(area)));
    NORMAL = n;
    float sky = clamp(.47 + .53 * dot(n,zenith),0.,1.);
    float rim = pow(1. - clamp(dot(n,VIEW),0.,1.),3.);
    float fade = smoothstep(haze_start,haze_end,-VERTEX.z);
    float mottle = scales(local.zy * .33 + local.x * .17);
    vec3 color = COLOR.rgb * (1. + COLOR.a * (grain + (mottle-.465)*.60)) * shade_tint;
    vec3 bounce = mix(vec3(.32,.275,.235),vec3(.65,.723,.765),sky);
    EMISSION = mix(color * bounce + vec3(.062,.072,.08) * rim, haze, fade);
    ALBEDO = color * (1.-fade);
}

void light() {
    float key = max(0.,dot(NORMAL,LIGHT));
    float sheen = pow(max(0.,dot(normalize(LIGHT+VIEW),NORMAL)),29.);
    DIFFUSE_LIGHT += vec3(.63,.565,.469) * ATTENUATION * key;
    SPECULAR_LIGHT += vec3(.087,.083,.072) * sheen * ATTENUATION * key;
}
