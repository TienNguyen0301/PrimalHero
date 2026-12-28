shader_type canvas_item;
// Vien do hiem: vien bo goc theo mau bac, hai vet sang chay vong quanh o (ti le theo o vuong, moi co deu dung chung)
uniform vec4 col : source_color = vec4(1.0);
uniform float run = 1.0;   // 0 = vien dung yen (do thuong)
uniform float heads = 1.0; // so vet sang
uniform float w = 0.036;
float rbox(vec2 p, vec2 b, float r) { vec2 q = abs(p) - b + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
void fragment() {
    vec2 p = (UV - 0.5) * 1.12;
    float d = rbox(p, vec2(0.5), 0.13);
    float aa = fwidth(d);
    float line = 1.0 - smoothstep(w * 0.5 - aa, w * 0.5 + aa, abs(d + w * 0.5));
    float a = fract((atan(p.y, p.x) / 6.2831853 - TIME * 0.42) * heads);
    float c = pow(a, 5.0) * smoothstep(1.0, 0.985, a) * run;
    float halo = exp(-abs(d + w * 0.5) * 34.0) * (0.22 * run + 0.75 * c);
    vec3 k = mix(col.rgb * (0.62 + 0.38 * (1.0 - run)), mix(col.rgb, vec3(1.0), 0.72), c);
    COLOR = vec4(mix(col.rgb, k, line), max(line, halo));
}
