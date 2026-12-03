shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.5, 0.55, 0.57, 1.0);
uniform float metalness = 0.85;
uniform float base_roughness = 0.32;
varying vec3 local_position;
float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float grain(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(cell), hash21(cell + vec2(1.0, 0.0)), f.x),
               mix(hash21(cell + vec2(0.0, 1.0)), hash21(cell + vec2(1.0, 1.0)), f.x), f.y) - 0.5;
}
void vertex() { local_position = VERTEX; }
void fragment() {
    // Millimeter machining marks, attenuated before they become subpixel shimmer.
    vec3 p = local_position;
    float band = p.y * 2100.0 + p.x * 24.0;
    float resolve = 1.0 - smoothstep(0.3, 1.5, fwidth(band));
    float brush = sin(band) * resolve;
    float variation = grain(vec2(p.x + p.z * 0.67, p.y) * 47.0);
    float grime = (1.0 - smoothstep(0.1, 0.9, p.y)) * 0.12;
    ALBEDO = base_color.rgb * (1.0 - grime + variation * 0.012);
    METALLIC = metalness;
    ROUGHNESS = clamp(base_roughness + brush * 0.035 + variation * 0.025 + grime, 0.16, 0.95);
}
