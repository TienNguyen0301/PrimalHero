shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Vung bao don: vien day + soc cheo + phan lap day dan, doc duoc ca khi khong phan biet mau.
uniform int shape = 0; // 0 tron, 1 quat, 2 dai, 3 vong
uniform vec2 size = vec2(2.0); // ban kinh hoac (rong, dai)
uniform float inner = 0.0;
uniform float half_ang = 0.8;
uniform float prog = 0.0;
uniform vec3 col : source_color = vec3(0.79, 0.30, 0.26);
uniform float run = 0.0;  // B4x juice: mep chay sang theo phan da day
uniform float chop = 0.0; // B4x juice: chop nga luc don danh xuong
uniform float mem = 0.0;  // B4x vfx2: đất nung nóng dần, mép cháy đứt nhịp, không viền kẻ không sọc
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform sampler2D ke : filter_linear_mipmap, repeat_enable;
varying vec3 lp; varying vec2 wp;
void vertex() { lp = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
    vec2 p = lp.xz; float r = length(p); float d; float f;
    if (shape == 2) { d = min(size.x * 0.5 - abs(p.x), min(p.y, size.y - p.y)); f = p.y / size.y; }
    else {
        d = size.x - r; f = r / size.x;
        if (shape == 1) { float a = abs(atan(p.x, p.y)); d = min(d, (half_ang - a) * r); }
        if (shape == 3) { d = min(d, r - inner); f = (r - inner) / (size.x - inner); }
    }
    if (d < 0.0) discard;
    if (mem > 0.5) {
        float n = texture(nhieu, wp * 0.20 + vec2(0.0, TIME * 0.03)).r; vec3 e = texture(ke, wp * 0.27).rgb;
        float ne = texture(nhieu, wp * 0.42 + vec2(TIME * 0.10, -TIME * 0.07)).r; d -= smoothstep(0.30, 0.70, ne) * 0.14; float song = 0.38 + 0.62 * smoothstep(0.38, 0.62, ne);
        float soi = (exp(-pow((d - 0.14) * 8.0, 2.0)) * 0.24 + exp(-max(d, 0.0) * 5.0) * 0.50) * (0.45 + 0.55 * song); float vao = exp(-d * 3.1) * (0.55 + 0.45 * song);
        float q = f + (n - 0.5) * 0.12 + (e.b - 0.5) * 0.14; float day = smoothstep(prog + 0.02, prog - 0.16, q) * step(0.01, prog); float mui = exp(-pow((q - prog) * 11.0, 2.0)) * step(0.02, prog);
        float khe = (smoothstep(0.05, 0.85, e.r) * 0.8 + e.g * e.g * 0.5) * max(day, mui * 0.7);  // kẽ đất đỏ rực ở phần đã nung
        float a = 0.10 + 0.08 * n + vao * 0.30 + day * (0.22 + 0.16 * n) + mui * 0.20; float nong = clamp(soi * 0.80 + mui * 0.30 * n + khe * (0.25 + 0.55 * prog) + vao * 0.15, 0.0, 1.0);
        vec3 c = mix(vec3(0.34, 0.055, 0.035), vec3(0.84, 0.20, 0.07), smoothstep(0.0, 0.45, nong + vao * 0.35 + day * 0.18)); c = mix(c, vec3(1.0, 0.62, 0.26), smoothstep(0.42, 0.95, nong));
        ALBEDO = mix(c, vec3(1.0, 0.90, 0.72), chop * 0.80); ALPHA = clamp(max(max(a, nong * 0.92), chop * 0.72), 0.0, 0.94) * smoothstep(0.0, 0.13, d);
    } else {
    float edge = smoothstep(0.16, 0.09, d);
    float stripe = smoothstep(0.42, 0.5, abs(fract((p.x + p.y) * 0.9) - 0.5) * 1.0 + 0.12);
    float fill = step(f, prog);
    ALBEDO = mix(col, vec3(1.0, 0.92, 0.72), edge * 0.85);
    ALPHA = clamp(0.20 + stripe * 0.16 + fill * 0.30 + edge * 0.75, 0.0, 0.95);
    float front = run * step(abs(f - prog), 0.045) * step(0.02, prog);
    ALBEDO = mix(ALBEDO, vec3(1.0, 0.95, 0.83), max(front, chop * 0.85));
    ALPHA = max(ALPHA, max(front * 0.85, chop * 0.8));
    }
}
