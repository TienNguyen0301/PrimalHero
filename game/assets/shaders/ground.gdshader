shader_type spatial;
render_mode specular_disabled;
// Dat rung: co + duong dat pha theo mask, vet co net cung kieu toon; khong can texture nang.
uniform sampler2D mask : filter_linear, repeat_disable;
uniform float half_size = 45.0;
uniform vec3 g1 : source_color = vec3(0.235, 0.375, 0.155);
uniform vec3 g2 : source_color = vec3(0.295, 0.445, 0.180);
uniform vec3 d1 : source_color = vec3(0.440, 0.315, 0.195);
uniform vec3 d2 : source_color = vec3(0.510, 0.375, 0.235);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
    vec2 p = wp.xz; float k = n(p * 0.35) * 0.6 + n(p * 1.3) * 0.4;
    float m = texture(mask, p / (2.0 * half_size) + 0.5).r + (n(p * 1.7) - 0.5) * 0.26;
    vec3 g = mix(g1, g2, smoothstep(0.38, 0.62, k));
    vec2 c = floor(p * 2.4); vec2 f = fract(p * 2.4) - 0.5; float b = h(c); // vet co nho
    f.x += (b - 0.5) * 0.4; g = mix(g, g2 * 1.10, step(0.62, b) * step(abs(f.x) + abs(f.y) * 0.35, 0.11));
    vec3 d = mix(d1, d2, smoothstep(0.35, 0.65, n(p * 0.9 + 7.0)));
    float s = h(floor(p * 1.5) + 3.0); vec2 q = fract(p * 1.5) - 0.5 + (vec2(s, fract(s * 7.0)) - 0.5) * 0.5; d = mix(d, d1 * 0.86, step(0.72, s) * step(length(q * vec2(1.0, 1.5)), 0.13)); // soi
    float e = smoothstep(0.46, 0.54, m); vec3 col = mix(g, d, e);
    col = mix(col, g1 * 0.72, smoothstep(0.40, 0.47, m) * (1.0 - e) * 0.8);
    ALBEDO = col;
}
void light() { DIFFUSE_LIGHT += mix(vec3(0.50, 0.50, 0.56), vec3(1.0), ATTENUATION) * LIGHT_COLOR / PI * clamp(dot(NORMAL, LIGHT) * 1.3, 0.0, 1.0) * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION); }
