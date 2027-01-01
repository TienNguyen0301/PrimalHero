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
// Đất săn có dựng cảnh riêng (canh = 1): mask G = đường chính, B = đất cháy, A = đường phụ. Các vùng khác để 0.
uniform float canh = 0.0;
uniform vec2 fire_at = vec2(1000.0);  // Đá Lửa: 12 m cuối đường mới ngả cam
uniform vec3 r1 : source_color = vec3(0.485, 0.400, 0.295);
uniform vec3 r2 : source_color = vec3(0.560, 0.470, 0.350);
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
    if (canh > 0.5) {
        vec4 t = texture(mask, p / (2.0 * half_size) + 0.5); float j = (n(p * 1.7) - 0.5) * 0.22;
        col = mix(col, col * vec3(0.66, 0.62, 0.62), smoothstep(0.30, 0.62, t.a + j)); // đường phụ: tối hơn, thấy rõ là lối mòn
        float b = smoothstep(0.25, 0.75, t.b + j);
        if (b > 0.001) {
            vec3 ash = mix(vec3(0.150, 0.095, 0.075), vec3(0.260, 0.170, 0.115), smoothstep(0.3, 0.7, n(p * 0.8 + 3.0)));
            ash = mix(ash, vec3(0.085, 0.055, 0.050), step(0.74, s) * step(length(q), 0.17));
            col = mix(col, ash, b);
            float v = abs(n(p * 0.75 + 11.0) - 0.5); float hot = (1.0 - smoothstep(0.004, 0.017, v)) * smoothstep(0.55, 0.95, t.b) * step(0.58, n(p * 0.23 + 5.0));
            EMISSION = vec3(1.0, 0.36, 0.05) * hot * 0.45;
        }
        float m2 = t.g + j; float w = smoothstep(0.46, 0.54, m2);
        vec3 road = mix(r1, r2, smoothstep(0.35, 0.65, n(p * 0.8 + 7.0)));
        road = mix(road, r1 * 0.80, step(0.72, s) * step(length(q * vec2(1.0, 1.5)), 0.13));
        road = mix(road, r2 * 1.10, step(s, 0.16) * step(length(q), 0.09));
        road = mix(road, road * vec3(1.22, 0.86, 0.56), 1.0 - smoothstep(10.0, 14.0, distance(p, fire_at)));
        road = mix(road, road * vec3(0.62, 0.50, 0.42), b); // qua sân cháy thì đường sém đi
        col = mix(col, r1 * 0.42, smoothstep(0.24, 0.46, m2) * (1.0 - w) * 0.9);
        col = mix(col, road, w);
    }
    ALBEDO = col;
}
void light() { DIFFUSE_LIGHT += mix(vec3(0.50, 0.50, 0.56), vec3(1.0), ATTENUATION) * LIGHT_COLOR / PI * clamp(dot(NORMAL, LIGHT) * 1.3, 0.0, 1.0) * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION); }
