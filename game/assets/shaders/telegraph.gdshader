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
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
    vec2 p = lp.xz; float r = length(p); float d; float f;
    if (shape == 2) { d = min(size.x * 0.5 - abs(p.x), min(p.y, size.y - p.y)); f = p.y / size.y; }
    else {
        d = size.x - r; f = r / size.x;
        if (shape == 1) { float a = abs(atan(p.x, p.y)); d = min(d, (half_ang - a) * r); }
        if (shape == 3) { d = min(d, r - inner); f = (r - inner) / (size.x - inner); }
    }
    if (d < 0.0) discard;
    float edge = smoothstep(0.16, 0.09, d);
    float stripe = smoothstep(0.42, 0.5, abs(fract((p.x + p.y) * 0.9) - 0.5) * 1.0 + 0.12);
    float fill = step(f, prog);
    ALBEDO = mix(col, vec3(1.0, 0.92, 0.72), edge * 0.85);
    ALPHA = clamp(0.20 + stripe * 0.16 + fill * 0.30 + edge * 0.75, 0.0, 0.95);
    float front = run * step(abs(f - prog), 0.045) * step(0.02, prog);
    ALBEDO = mix(ALBEDO, vec3(1.0, 0.95, 0.83), max(front, chop * 0.85));
    ALPHA = max(ALPHA, max(front * 0.85, chop * 0.8));
}
