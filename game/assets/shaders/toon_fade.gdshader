shader_type spatial;
render_mode specular_disabled;
uniform float keep = 0.34;
// To bong 2 tong mem + lop phat sang (goc: hero_v3.gdshader cua nem-da-dat-bom-3d), them chop trang khi trung don.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D glow : source_color, filter_linear_mipmap, repeat_enable, hint_default_black;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 base_col = vec3(1.0);
uniform vec3 s_col = vec3(0.56, 0.44, 0.42);
uniform float glow_k = 0.6;
uniform float ramp_th = 0.6;
uniform float ramp_sm = 0.42;
uniform vec3 flash_col : source_color = vec3(1.0);
uniform float flash = 0.0;
// Bot chay sang (23/12/2026): phan sang tu 0,42 (tuyen tinh) tro len cong mem ve tran 0,90, giu nguyen sac mau
vec3 soft(vec3 c) {
    float m = max(max(c.r, c.g), max(c.b, 0.0001));
    float k = 0.42 + 0.48 * (1.0 - exp(-(m - 0.42) / 0.48));
    return m > 0.42 ? c * (k / m) : c;
}
void fragment() {
    vec2 q = mod(FRAGCOORD.xy, 4.0); float b = fract(52.9829189 * fract(dot(floor(q), vec2(0.06711056, 0.00583715)) * 40.0));
    if (b > keep) discard;
    ALBEDO = mix(soft(texture(tex, UV).rgb * tint.rgb * base_col), flash_col, flash);
    EMISSION = texture(glow, UV).rgb * glow_k + flash_col * flash * 0.35;
}
void light() {
    float ndl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
    float r = smoothstep(ramp_th - ramp_sm * 0.5, ramp_th + ramp_sm * 0.5, ndl);
    r = min(r, ATTENUATION);
    DIFFUSE_LIGHT += mix(s_col, vec3(1.0), r) * LIGHT_COLOR / PI;
}
