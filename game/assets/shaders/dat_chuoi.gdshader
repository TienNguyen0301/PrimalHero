shader_type spatial;
// Ảnh chuỗi nằm trên mặt đất (sóng đập). Vẽ sát đất, có kiểm chiều sâu: người, quái, đá đứng đè lên nó, nên to mấy cũng không che mục tiêu.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable; uniform vec2 luoi = vec2(4.0); uniform float khung = 16.0; uniform float t = 0.0; uniform float op = 1.0; uniform vec3 nhuom : source_color = vec3(1.0);
void fragment() { float f = min(floor(t * khung), khung - 1.0); vec4 c = texture(tex, (vec2(mod(f, luoi.x), floor(f / luoi.x)) + clamp(UV, vec2(0.004), vec2(0.996))) / luoi); ALBEDO = c.rgb * nhuom * c.a * op; ALPHA = c.a * op; }
