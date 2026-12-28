shader_type spatial;
render_mode specular_disabled;
// Mat lung rua (mode 0, toa do rieng) va mat dat troi ben duoi (mode 1). Cung bang mau voi ground.gdshader.
uniform int mode = 0;
uniform float scroll = 0.0;
uniform vec2 oval = vec2(6.5, 9.4);
uniform vec3 g1 : source_color = vec3(0.235, 0.375, 0.155);
uniform vec3 g2 : source_color = vec3(0.295, 0.445, 0.180);
uniform vec3 d1 : source_color = vec3(0.440, 0.315, 0.195);
uniform vec3 d2 : source_color = vec3(0.510, 0.375, 0.235);
varying vec3 lp;
void vertex() { lp = VERTEX; }
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
    vec2 p = lp.xz; float m;
    if (mode == 0) {
        float r = length(p / oval); if (r > 1.0) discard;
        m = 0.5 + (0.70 - length(p / (oval * vec2(1.0, 0.95)))) * 1.6; m = max(m, 0.5 + (1.3 - abs(p.x)) * 0.5 - (1.0 - smoothstep(-4.0, 2.0, p.y)) * 0.9);
    } else { p.y -= scroll; m = 0.5 + (7.5 - abs(p.x)) * 0.3; }
    m += (n(p * 1.7) - 0.5) * 0.26;
    float k = n(p * 0.35) * 0.6 + n(p * 1.3) * 0.4; vec3 g = mix(g1, g2, smoothstep(0.38, 0.62, k));
    vec2 f = fract(p * 2.4) - 0.5; float b = h(floor(p * 2.4)); f.x += (b - 0.5) * 0.4; g = mix(g, g2 * 1.10, step(0.62, b) * step(abs(f.x) + abs(f.y) * 0.35, 0.11));
    vec3 d = mix(d1, d2, smoothstep(0.35, 0.65, n(p * 0.9 + 7.0)));
    float s = h(floor(p * 1.5) + 3.0); vec2 q = fract(p * 1.5) - 0.5 + (vec2(s, fract(s * 7.0)) - 0.5) * 0.5; d = mix(d, d1 * 0.86, step(0.72, s) * step(length(q * vec2(1.0, 1.5)), 0.13));
    float e = smoothstep(0.46, 0.54, m); vec3 col = mix(g, d, e); ALBEDO = mix(col, g1 * 0.72, smoothstep(0.40, 0.47, m) * (1.0 - e) * 0.8);
}
void light() { DIFFUSE_LIGHT += mix(vec3(0.50, 0.50, 0.56), vec3(1.0), ATTENUATION) * LIGHT_COLOR / PI * clamp(dot(NORMAL, LIGHT) * 1.3, 0.0, 1.0); }
