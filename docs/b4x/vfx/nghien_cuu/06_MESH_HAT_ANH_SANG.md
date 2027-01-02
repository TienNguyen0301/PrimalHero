# 06 — Mesh/trail/decal, hạt, ánh sáng, tối ưu di động (Godot 4.7 Compatibility)

01/01/2027. **[TL]** có nguồn; **[SL]** suy luận/đề xuất, CHƯA đo. Đoạn mã CHƯA chạy thử. Flipbook, premul alpha, làm nóng shader: xem `03_KY_THUAT_GODOT.md` (không chép lại).

**Đính chính 03 mục 0:** bảng tính năng 4.7 ghi Compatibility **KHÔNG hỗ trợ Decal**, particle trail, SDF collision của hạt, compute; CÓ depth texture; OmniLight 8/mesh. [TL] https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html

## 1. Chọn kỹ thuật theo bản chất hiệu ứng [SL]
| Bản chất | Chọn | Rẻ hơn khi thiếu ngân sách | Đừng |
|---|---|---|---|
| Khối mềm nở (lửa, khói, bụi, nổ) | flipbook trên MultiMesh | ít hạt, to hơn, đời ngắn | đĩa gradient trơn |
| Dòng liên tục (nước, luồng năng lượng) | mesh + texture cuộn | bỏ lớp méo | hàng trăm hạt |
| Đường mảnh tức thời (sét, vệt chém) | ribbon/mesh dựng sẵn | 1 lớp thay 2 | line ghép khúc đều |
| Vật rắn văng (đá, gỗ, xương) | mesh thật trên MultiMesh, CPU điều khiển | giảm số mảnh | billboard đá |
| Đốm nhỏ, tàn, lấp lánh | hạt tự bay trong shader (như `tan_lua`) | giảm instance | node riêng từng đốm |
| Để lại trên đất (nứt, cháy, vũng) | quad phẳng + shader | đời ngắn, thu nhỏ | Decal (không chạy) |
| Chiếu sáng xung quanh | quầng giả trên đất | bỏ quầng phụ | mỗi hiệu ứng một đèn |

## 2. Mesh, trail, decal, cuộn texture
### 2.1 Mesh + texture cuộn
- Dùng: dòng chảy, cột sáng, vòng sóng, lốc. Không dùng: khối đổi topo (khói nở).
- Asset: mesh Blender UV.x ngang, UV.y chạy dọc dòng (trụ, nón cụt, dải cong); 1 noise lặp được; ramp màu.
```glsl
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec3 c_toi : source_color; uniform vec3 c_sang : source_color; uniform float toc = 1.2;
void fragment() {
	float n = texture(noise, UV * vec2(2.0, 1.0) - vec2(0.0, TIME * toc)).r;
	float m = texture(noise, UV * vec2(3.0, 1.7) - vec2(0.13, TIME * toc * 1.63)).g;
	float v = n * 0.6 + m * 0.4;
	ALBEDO = mix(c_toi, c_sang, smoothstep(0.52, 0.62, v));
	ALPHA = smoothstep(0.0, 0.15, UV.y) * smoothstep(1.0, 0.8, UV.y) * smoothstep(0.25, 0.4, v);
}
```
- Lỗi: lộ mép mesh (mờ theo UV); hai lớp cùng tốc độ thành "tấm vải trượt"; texture không liền mép; `TIME` không theo khựng đòn (đòn đánh: truyền uniform tuổi).
- Kiểm: chụp 3 thời điểm từ máy cúi 57 độ trên nền sáng và tối. Phí: 1 draw/mesh; fill theo diện tích.

### 2.2 Ribbon / trail
- Dùng: lao, vung vũ khí, sét. Không dùng: đạn nhanh ngắn (quad kéo giãn là đủ). Particle trail không có [TL]; `ImmediateMesh` chỉ hợp hình đơn giản [TL] https://docs.godotengine.org/en/stable/classes/class_immediatemesh.html
```gdscript
# pts: Array[Vector3], mới nhất ở cuối; im: ImmediateMesh của một MeshInstance3D top_level
func ve(im: ImmediateMesh, pts: Array[Vector3], rong: float, eye: Vector3) -> void:
	im.clear_surfaces()
	if pts.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in pts.size():
		var u := float(i) / (pts.size() - 1)
		var d := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
		var s := d.cross(eye - pts[i]).normalized() * rong * u * 0.5
		im.surface_set_uv(Vector2(u, 0.0)); im.surface_add_vertex(pts[i] + s)
		im.surface_set_uv(Vector2(u, 1.0)); im.surface_add_vertex(pts[i] - s)
	im.surface_end()
```
- Lỗi: lấy điểm theo khung vẽ (120 fps thì vệt ngắn đi; lấy theo thời gian); xoắn khi hướng song song tia nhìn; `clear_surfaces` xong không thêm đỉnh nào; AABB. Phí: 1 draw/ribbon, gộp khi >3.

### 2.3 Dấu trên đất (thay Decal)
- `PlaneMesh` y = 0.02–0.05, unshaded, `depth_draw_never`, `render_priority` thấp hơn hạt; xoay ngẫu nhiên, tan bằng ngưỡng nhiễu. Đã có: `FxLayer.scar`, `FxBlastPool._mark`.
- Không dùng trên dốc/bậc (lơ lửng). Lỗi: z-fight (lệch y từng ô), lộ cạnh vuông, chồng nhiều lớp cùng chỗ. Phí: 1 draw/vết; nhiều thì MultiMesh + custom data.

## 3. Hạt trên Compatibility
| Cách | Dùng | Không dùng | Phí và lưu ý |
|---|---|---|---|
| MultiMesh + CPU (GDScript) | đường bay riêng, va đất, tua/khựng theo giờ game; kho dùng chung | >~300 hạt đổi mỗi khung [SL] | 1 draw/kho; CPU tỉ lệ số hạt |
| MultiMesh + shader tự bay | tàn, khói, mưa, lặp nền | cần biết vị trí hạt ở CPU, cần va chạm | gần 0 CPU; set transform một lần |
| `CPUParticles3D` | nguồn đơn giản, dựng nhanh, ít loại | cần gộp nhiều nguồn một draw | mỗi node ít nhất 1 draw [SL] |
| `GPUParticles3D` | rất đông hạt mà CPU không kham | cần trail/SDF; web yếu | thêm process shader phải làm nóng [SL] |

- [TL] Docs: CPU particles chạy trên dải máy rộng hơn, hợp điện thoại cũ; GPU chịu được số hạt rất lớn. https://docs.godotengine.org/en/4.7/tutorials/3d/particles/index.html
- [TL] MultiMesh không cull từng instance: cả khối hiện hoặc ẩn; vùng xa nhau thì tách. https://docs.godotengine.org/en/4.7/tutorials/performance/using_multimesh.html
- [SL] Mặc định của dự án: hai dòng MultiMesh. Không trộn thêm hệ thứ ba nếu không có số đo.
```gdscript
var mm := MultiMesh.new()
mm.transform_format = MultiMesh.TRANSFORM_3D
mm.use_colors = true; mm.use_custom_data = true   # đặt TRƯỚC instance_count
mm.mesh = QuadMesh.new()
mm.instance_count = 72; mm.visible_instance_count = 0
var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat
o.custom_aabb = AABB(Vector3(-40, -2, -40), Vector3(80, 20, 80)); add_child(o)
# mỗi khung: set_instance_transform/color/custom_data cho n hạt sống, rồi visible_instance_count = n
```
- Lỗi: đẻ hạt theo khung thay vì theo giây; `pop_front` làm mất hạt đang thấy rõ; hạt alpha không được xếp xa gần; `instance_count` đổi giữa trận.
- Kiểm: ép 30 và 120 fps, hình phải như nhau; bắn dồn 10 lần, xem trần kho.

## 4. Ánh sáng và tương tác môi trường
Thứ tự ưu tiên [SL]: (1) emission/màu của chính hiệu ứng; (2) quầng giả trên đất; (3) bóng tiếp đất; (4) một đèn thật.
### 4.1 Đèn thật
- Dùng: lửa trại chính, một chớp lớn (nổ, sét). Không: đuốc, đạn, hạt. `shadow_enabled = false`. 8 omni/mesh [TL]; mặt đất là một mesh lớn nên dễ chạm trần [SL].
- Không bật/tắt `visible` giữa trận (đổi biến thể shader, xem `warm.gd`): để sẵn, `light_energy = 0`. [SL] đèn energy 0 vẫn tốn; đo cả hai.
```gdscript
den.light_energy = goc * (1.0 + 0.07 * sin(t * 7.3) + 0.05 * sin(t * 13.1) + 0.04 * sin(t * 23.7))
```
### 4.2 Quầng giả và hắt sáng lên vật
- Quad phẳng `blend_add`, `pow(1.0 - r, 2.0)`, bán kính 1,5–2 lần bề cao lửa, nhịp chung hàm nháy (mẫu: `FxFire.GLOW`). Cộng màu trên đất sáng ban ngày dễ bạc: giảm cường độ theo buổi.
- Hắt lên vật không dùng đèn: `global uniform` vị trí + màu, shader `toon` cộng theo khoảng cách (khai ở Project Settings > Shader Globals).
```glsl
global uniform vec3 lua_pos; global uniform vec3 lua_mau;
// wp = vị trí thế giới (varying từ vertex)
EMISSION += ALBEDO * lua_mau * pow(clamp(1.0 - distance(wp, lua_pos) / 5.0, 0.0, 1.0), 2.0);
```
### 4.3 Bóng tiếp đất
- Quad tối `blend_mix`, alpha 0,3–0,5; vật bay cao thì bóng nhỏ và nhạt. Vật rơi/đạn bắt buộc có: máy cúi 57 độ khó đọc độ cao. Nhiều bóng: gộp một MultiMesh.
### 4.4 Bụi theo nền
- Một bảng `chất nền -> màu bụi, loại mảnh, tiếng`: đất nâu ấm + cục đất; đá xám nhạt ít bụi + mảnh góc cạnh; cỏ thêm lá; nước thay bụi bằng tia và vòng gợn. Dự án chưa có trường chất liệu (KIEM_KE mục 5).
- Lấy nền bằng raycast/nhóm của StaticBody hoặc tra vùng trong dữ liệu map; không đọc màu texture từ GPU.
- Soft particle: depth texture có [TL] nhưng thêm biến thể; ưu tiên mờ chân quad / nhích quad về máy quay như `hat_chuoi` [SL].

## 5. Tối ưu di động
| Nguồn phí | Cách giữ [SL] | Cách phát hiện |
|---|---|---|
| Overdraw | hạt ít mà to vừa; cắt quad sát hình; quầng nhỏ | giảm cửa sổ một nửa, frame time giảm mạnh = nghẽn fill |
| Draw call | một kho một draw; một vật liệu dùng chung | đếm trước/sau khi bắn hiệu ứng |
| Dịch shader | ít shader, cache `Shader` static, thêm vào `warm.gd` đúng dạng dùng | gai ở lần đầu, lần hai hết |
| CPU | tránh cấp phát Dictionary/Array mỗi khung | profiler, tắt render |
| Bộ nhớ ảnh | RGBA8 1024² = 4 MiB, mipmap +33% | `RENDER_TEXTURE_MEM_USED` |

Ngân sách: dùng bảng ở 03 mục 4 (≤10 draw VFX, ≤150 hạt flipbook, ≤48 MiB).
| Cấp (`FxTier`) | Giữ | Bớt |
|---|---|---|
| 2 đủ | tất cả | |
| 1 vừa | hình chính, vùng nguy hiểm, bóng | mảnh/tàn 65%, đèn chớp phụ |
| 0 gọn | hình chính, vùng nguy hiểm, bóng | mảnh/tàn 40%, khói, đèn, lớp lửa thứ hai |

## 6. Đo hiệu năng thật
Nguyên tắc [SL]: đo bản export release (kèm một bản debug để lấy monitor), máy đã nguội, cùng một cảnh kịch bản 30 s, chạy 3 lần, so A/B bật/tắt hiệu ứng.
```gdscript
var ms: PackedFloat32Array = []; var t0 := 0
func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if t0 > 0: ms.append((now - t0) / 1000.0)
	t0 = now
	if ms.size() == 600:
		ms.sort()
		print("p50 %.1f p95 %.1f max %.1f draw %d tex %.1fMB" % [ms[300], ms[570], ms[599],
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])
		ms.clear()
```
- [TL] Một số monitor chỉ có ở bản debug, trả 0 ở release. https://docs.godotengine.org/en/4.7/classes/class_performance.html
- [TL] `viewport_get_measured_render_time_cpu/gpu` có, nhưng chưa xác minh chạy đúng trên Compatibility/web; đừng dựa vào. https://docs.godotengine.org/en/4.7/classes/class_renderingserver.html
- **Android:** `adb logcat -s godot` đọc số; profiler editor qua USB cần export debug. [SL] `dumpsys gfxinfo` thường không phản ánh game GL vẽ trên SurfaceView, đừng dùng làm số chính. Android GPU Inspector cần Android 11+ và máy trong danh sách hỗ trợ [TL] https://developer.android.com/agi/supported-devices
- **Web trên Android:** bật USB debugging, PC mở `chrome://inspect#devices`, Inspect tab game, xem Console và tab Performance [TL] https://developer.chrome.com/docs/devtools/remote-debugging
- Lần đầu mỗi hiệu ứng: hồ sơ Chrome sạch / xoá dữ liệu app, ghi max frame time.
- Qua cửa [SL]: p95 không tăng quá 2 ms so với tắt hiệu ứng; không khung nào >100 ms ở lần đầu. Máy tính/headless KHÔNG thay được số Redmi.

## 7. Chọn kỹ thuật cho bảy bài kiểm tra (chỉ chọn và lý do)
| Bài | Kỹ thuật | Lý do |
|---|---|---|
| Thác nhỏ | mesh + cuộn texture; flipbook bọt ở chân; vòng gợn phẳng | dòng liên tục, hình ổn định, chỉ chuyển động bên trong |
| Sét xuống đất | ribbon/mesh gãy khúc; chớp + một đèn dựng sẵn; dấu cháy | đỉnh rất ngắn, đọc bằng silhouette và độ sáng |
| Vệt lao xuyên | ribbon theo đường đạn; splat có hướng; mảnh mesh | phải đọc được hướng và "đi qua" |
| Búa đập đá | mảnh đá mesh MultiMesh; flipbook bụi; dấu nứt; rung | trọng lượng đến từ vật rắn và nhịp rơi |
| Hồi máu | mesh/quầng quanh chân cuộn lên; hạt shader bay lên | dịu, không che nhân vật, khác hẳn ngôn ngữ đòn trúng |
| Thuần hoá | vòng/dải nối hai đối tượng; hạt shader; icon ngắn | phải đọc được quan hệ người và thú, và kết quả |
| Bụi bước cự thú | flipbook bụi; đá vụn; bóng tiếp đất; rung theo khoảng cách | gắn mốc chân chạm; lặp nhiều nên phải rẻ |
