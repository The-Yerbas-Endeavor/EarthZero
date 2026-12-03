shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D albedo_map : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D roughness_map : filter_linear_mipmap_anisotropic;
void fragment() {
    vec3 color = texture(albedo_map, UV).rgb;
    // Asset-specific palette masks: this fixed atlas has neutral knit, blue denim,
    // warm skin/hair and white rubber. This is not a general character material.
    float skin = smoothstep(0.24, 0.36, color.r) * smoothstep(0.06, 0.13, color.r - color.g);
    float denim = smoothstep(0.005, 0.025, color.b - color.r);
    float neutral = 1.0 - smoothstep(0.015, 0.06, abs(color.r - color.b));
    float cloth = max(denim, neutral * (1.0 - smoothstep(0.4, 0.7, color.r))) * (1.0 - skin);
    vec2 weave_uv = UV * 1850.0;
    float resolved = 1.0 - smoothstep(0.18, 0.8, max(fwidth(weave_uv.x), fwidth(weave_uv.y)));
    float weave = sin(weave_uv.x * 6.283185) * sin(weave_uv.y * 6.283185) * resolved;
    float pore_phase = dot(UV, vec2(9600.0, 11700.0));
    float pores = sin(pore_phase) * sin(pore_phase * 1.37);
    pores *= 1.0 - smoothstep(0.4, 1.5, fwidth(pore_phase));
    ALBEDO = color * (1.0 + cloth * weave * 0.035 + skin * pores * 0.008);
    float source_roughness = texture(roughness_map, UV).g;
    ROUGHNESS = mix(clamp(source_roughness, 0.48, 0.86), 0.86 + weave * 0.035, cloth);
    ROUGHNESS = mix(ROUGHNESS, 0.49 + pores * 0.035, skin);
    METALLIC = 0.0;
    SPECULAR = mix(0.28, 0.38, skin);
    NORMAL_MAP = texture(normal_map, UV).rgb;
    NORMAL_MAP.xy += vec2(weave * 0.035 * cloth + pores * 0.01 * skin);
    NORMAL_MAP_DEPTH = 0.8;
}
