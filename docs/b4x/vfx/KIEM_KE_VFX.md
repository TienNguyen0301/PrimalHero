# Kiểm kê VFX, hoạt ảnh đòn, âm thanh chiến đấu (chỉ đọc mã, 01/01/2027)

Gốc mã: `/home/tiennh/lam_viec/ph_b4x/vfx/game`. Viết tắt: FXL=`scripts/b4x/fx_layer.gd`, VFX=`scripts/world/vfx.gd`, PRJ=`scripts/combat/projectile.gd`, CC=`scripts/combat/combat_controller.gd`, SKF=`scripts/combat/skill_fx.gd`, CN1=`scripts/b4x/canh_ngay1.gd`, MOOD=`scripts/b4x/beast_mood.gd`, TW=`scripts/turtle/turtle_world.gd`.
Chưa chạy game: đánh giá dựa trên cách dựng trong mã, không phải quan sát hình. Không xem được trong glb `env_brazier` có hình lửa hay không.
N1: Có = ngày 1 thấy được; Không; ? = chưa chắc.

Lưu ý phạm vi: **ngày 1 chỉ có Ná**. Lao mở ngày 2 sau khi dựng bàn (`turtle_main.gd:88`), hoặc trong phòng thử `?phongthu=1`.

## 1. Bảng hiệu ứng

### Môi trường
| Hiệu ứng | Chỗ | Khi nào | Dựng bằng | N1 | Đánh giá | Lý do |
|---|---|---|---|---|---|---|
| Lửa bếp làng | MOOD:116-139 | ngày chuyện, về làng | 3 đốm tròn gradient chồng, đổi cỡ theo sin; burst mảnh đá | Có | THAY | Không có hình lửa, chỉ là quầng tròn phập phồng |
| Bếp tắt: vòng đá, than, khói | MOOD:144-163 | trước khi mang lửa về | hộp, 3 đốm than, 5 đốm khói | Có | THAY | Khói là đĩa mờ đi thẳng theo công thức |
| Đuốc dọc đường săn | CN1:142-157, 375-376 | cả ngày săn | cọc trụ, vải tam giác, model chậu, **1 đốm tàn lửa mỗi đuốc** | Có | THAY | Đuốc không có ngọn lửa |
| Đuốc báo đêm | TW:1434-1438 | hoàng hôn | hộp gỗ + 2 đốm tròn đứng yên, burst | Có | THAY | Quầng tròn tĩnh giả làm lửa |
| Cột khói, tàn lửa Đá Lửa | CN1:356-376 | cuối đường ngày 1 | 22 đĩa mờ, 46 đốm tròn, vòng lặp sin | Có | THAY | Khói không giãn nở, xoắn hay có texture; lặp thấy được |
| Lõi lửa sau khi đá vỡ | `canh_da_lua.gd:42-71` | đá vỡ | 7 đa giác giọt nước phẳng, co giãn theo sin | Có | THAY | Đúng kiểu hình học thô bị chê |
| Vết nứt sáng Đá Lửa | `canh_da_lua.gd:21-33,73-83` | cú húc đầu | dải tam giác vẽ đè (đường kẻ) | Có | SỬA | Ý đúng nhưng là đường kẻ đè lên đá |
| Than hồng trên đất | CN1:90-103 | dấu dọc đường, quanh lõi | cầu 5 cạnh đen/đỏ | Có | SỬA | Đọc được, thiếu nhịp sáng thở |
| Quầng sáng đất (lửa, nắng) | CN1:326-339, `zones.gd:172` | tĩnh | mặt phẳng cộng sáng | Có | SỬA | Giữ được nhưng cần nhấp nháy theo lửa |
| Đèn lửa làng | TW:238,1365; MOOD:139 | làng | OmniLight rung sin | Có | SỬA | Giữ đèn, đổi nhịp theo flipbook/noise |
| `_halo` dùng chung | `story_day.gd:516-519` | lửa, mắt trùm, túi, cầu thang | đốm gradient | Có | SỬA | Giữ cho ánh hắt, cấm dùng làm lửa |
| Mảnh đá ấm (ember) | `story_day.gd:762-768`, MOOD:178-182 | nhặt lửa | model đá + 2 đốm + mặt sáng + đèn | Có | SỬA | Vật chính của ngày 1 chưa có lửa liếm, tàn |
| Cột sáng cầu thang | TW:246-255 | đích về | 6 đốm tròn + mặt sáng | Có | SỬA | Chuỗi tròn chồng nhau lộ rõ |
| Hoa văn mai ấm; sương lạnh | MOOD:56-83; `assets/shaders/frost*` | đặt lửa; lạnh | shader | Có | GIỮ | Shader có chủ đích |
| Hơi thở, sương mù rùa | MOOD:267-289 | lạnh | quad + shader `frost_puff` | Có | GIỮ | Đã có nhiễu shader |
| Bụi chân rùa | TW:1481-1483 | rùa bước (cảnh) | 4 chùm mảnh đá `burst` | ? | THAY | "Bụi" đang là khối đá văng |
| Bước chân hero | không có | | | | THÊM | Không bụi, không tiếng; chỉ bụi lấy đà Ná khi có quái |
| Gió, lá | không có hệ gió; lá chỉ khi chặt `harvest.gd:111-114` | | mảnh dẹt | Có (chặt) | THÊM | Cỏ cây đứng yên; `amb_gio.ogg` không được gọi |
| Chặt cây, đập đá | `harvest.gd:82-147` | khai thác | mảnh gem, dust flipbook | Có | SỬA | Đã tách gỗ/đá, mảnh còn là khối phẳng |

### Đòn đánh và trúng
| Hiệu ứng | Chỗ | Dựng bằng | N1 | Đánh giá | Lý do |
|---|---|---|---|---|---|
| Lấy đà Ná (bụi gót, đốm sỏi, 2 hòn xoay) | `fx_ready.gd:46-68` | đốm tròn, sao shader, đường kẻ | Có | SỬA | "Sỏi xoay" là 4 đoạn thẳng |
| Bắn Ná/Lao | FXL:259-277 | bụi tròn, đường kẻ, sao | Có | SỬA | Vạch gió đường kẻ; bụi là đĩa mềm |
| Sỏi Ná + đuôi nêm | FXL:128-157,296-325 | cầu 7 cạnh, nón, viền đặc | Có | THAY | Đuôi là hình nón đặc |
| Vệt Lao | FXL:313-317 | 3 lớp đường kẻ + đốm bóng | N2 | THAY | Ruy băng ghép khúc, không thuôn |
| Vệt đạn chung | PRJ:84-88 → VFX:109 | đường kẻ 2 lớp | chòi | THAY | Mọi cung/nỏ/rìu/ống cùng một vệt |
| Sao trúng + nêm | FXL:159-184 | shader sao 4/8 cánh, nón | Có | THAY | Hình hình học đứng yên, không theo vật liệu |
| Chớp `flash`, tia `sparks` | VFX:113-120 | sao shader, đường kẻ | Có | THAY | Dùng khắp nơi, cùng một kiểu |
| Trúng Lao xuyên | FXL:404-420 | 2 đường kẻ dài, dăm gem | N2 | THAY | "Xuyên" là hai vạch thẳng |
| Lao găm/cắm đất | FXL:334-368,422-426 | model thật, rung | N2 | GIỮ | Có trọng lượng, dùng model |
| Mảnh đá/xương `chips`, `burst`, `rocks` | FXL:244, VFX:129,251 | khối gem 5 cạnh, không đèn | Có | SỬA | Giữ vật lý văng, thay lưới/texture |
| Bụi `puff`/`dust` FxLayer | FXL:95-115,252 | đĩa tròn mép mềm | Có | THAY | Bụi toàn đĩa tròn trơn |
| Bụi flipbook `Vfx.dust` | VFX:135 | flipbook eteru | Có | GIỮ | Nên dùng thay đĩa tròn |
| Vết đất `scar` (sóng, nứt, bóng) | FXL:236; shader VFX:32-52 | mặt phẳng + shader thủ tục | Có | SỬA | Nứt Voronoi nhìn ra ô; cần texture decal |
| Vòng `ring`/`smack` | VFX:141-145,266 | vòng shader + đường kẻ toả | Có | THAY | Vòng và vạch là nguồn cảm giác prototype |
| Giết quái: `death`/`burst`/`shatter` | FXL:514-546 | bụi tròn, gem, sao, vòng | Có | SỬA | Nhịp tốt, hình thô |
| Bẹp, đứng hình, giật lùi, chớp thân | `ai/enemy.gd:146-200,245-250` | tween scale, shader flash | Có | GIỮ | Phản ứng theo hướng đòn đã đúng |
| Sao choáng | `fx_stun.gd` | sao khối 3D quay | Có | SỬA | Rõ nghĩa, hình cứng |
| Vành giáp, mẻ, vỡ, "cạch", húc đá | FXL:428-504 | vòng shader, đường kẻ, model phiến | N2 | SỬA | Phiến đá bay thì giữ, vành/tia thay |
| Dấu thẻ nét | FXL:587-630 | icon + đường kẻ/gem | ? | SỬA | Nét kẻ giả hình cung, chữ thập |
| Số sát thương | `world/nums.gd` | chữ | Có | GIỮ | Không thuộc phạm vi lỗi |
| Vùng báo đòn địch | `world/telegraph.gd` | shader | Có | GIỮ | Đọc được, có chớp lúc giáng |
| Lợn cào đất | FXL:509-512 | 2 đĩa bụi, tiếng `buoc_co` | Có | SỬA | Thiếu vệt bụi lúc đang lao |
| Nổ, băng, độc, sét, gai | VFX:150-182,272-280; `world/flip.gd` | flipbook eteru; sét bằng đường kẻ; cầu lửa VFX:257 | một phần | GIỮ flipbook, THAY sét | Ảnh dựng sẵn đạt hơn phần vẽ mã |
| Đám khói/vũng | `combat/cloud.gd` | đĩa shader viền sin, vạch bốc | Không | THAY | Đĩa màu phẳng |
| Hồn thú bậc 8 | `combat/spirit.gd` | model trong suốt cộng sáng | Không | GIỮ | Dùng model thật |
| Bỏng/độc trên quái; tàn lửa | `enemy.gd:460-471`, VFX:284 | khối hộp 10 cm, đường kẻ | Không | THAY | Tàn lửa là hình lập phương |
| Tháp đồng, đài pha lê | TW:868-894 | chuỗi đường kẻ + flipbook | Không | THAY | Lửa và sét vẽ bằng đoạn thẳng |

## 2. Vũ khí thật trong dữ liệu (`data/weapons.json` khối `fam`: 6 loại × 8 bậc)
| Loại | Đòn | Đạn | Trail | Trúng | Tiếng bắn/trúng | Lấy đà (`actors/held.gd`) | Kết thúc |
|---|---|---|---|---|---|---|---|
| sling (Ná) | đá bám đích, đơn; phát 5 choáng | `pr_ball_1..8` (Juice tự vẽ sỏi) | nêm nón FXL | `_hit_sling`; bậc ≥3 thêm flipbook | `ban_na` / `da_trung_nguoi`+`dap_da` | 0,28 s kéo dây | sỏi biến mất, quái bẹp |
| spear (Lao) | `bomb` vùng 2 m, không bám; to +30% | `wp_spear_1..8` | 3 đường kẻ FXL | `_hit_spear` + `smack` | `nem_vut`+`vut_lon` / FXL **và** Audio | 0,55 s, cả thân ngả | găm/cắm, rung |
| bow (Cung) | đá bám đích, xuyên 1 | `pr_arrow_1..8` | đường kẻ theo màu bậc | `impact` (LOOK bậc) | `ban_cung` / `da_trung_nguoi` | 0,28 s giương | tên biến mất |
| xbow (Nỏ) | đá bám, vùng 1,2 m, đẩy | `pr_bolt_1..8` | như cung, rộng ×1,15 | `impact` + `smack` + rung | `ban_no` / `da_trung_nguoi` | lên dây (`_load`) | giật vai, tên mất |
| rang (Boomerang) | vùng 1,6 m, bay về | `wp_rang_1..8` | đường kẻ | `smack` không đất | `nem_vut` / `da_trung_nguoi` | vung ngang | về tay |
| blow (Ống thổi) | độc, vùng 1,7 m, lây | `pr_dart_1..8` | đường kẻ | flipbook `toxic` | `thoi_ten` / `no_doc` | đưa lên miệng | tên mất |

Dùng chung:
- Màu `hit`/`trail` giống hệt nhau giữa 6 loại ở cùng bậc; `LOOK[tier]` (PRJ:39) cũng chung: bậc quyết định hình, không phải loại.
- Bậc 3 `frost`, bậc 4 tiếng `set_danh`, bậc 5-6 `explosion`+`bom_no`: mọi loại như nhau (PRJ:170-182).
- cung/nỏ/boomerang/ống cùng vệt `Vfx.trail`, cùng tiếng trúng. Chỉ Ná và Lao có lớp riêng (`Juice.own`).
- Không loại nào có trail của chính vũ khí lúc vung tay.
- Khối `items` (pebble, fire_bomb, oil_flask), `rua` (7 món + 6 ghép) là đời cũ; chòi gác và một số đòn của rùa còn mượn model (`wp_pebble`, `wp_fire_bomb`, TW:900).

## 3. Kỹ năng và đòn boss: 5 giai đoạn
Có = có VFX riêng; anim = chỉ hoạt ảnh/tiếng; — = thiếu.
| Đòn | Lấy đà | Giải phóng | Bay | Tác động | Dư âm | Thiếu |
|---|---|---|---|---|---|---|
| boulder (Ná, N1) SKF:126 | anim 0,38 s | tiếng | model, vệt, bóng | Có | nứt, đá 2 s | VFX lấy đà, giải phóng |
| javelins (Lao) SKF:190 | anim | tiếng | lao rơi, bóng | Có | lao đứng 1 s, nứt | lấy đà |
| rain SKF:157 | anim | chớp | tên | chớp/tia | tên cắm (bậc 6+ vũng) | lấy đà, tác động vật liệu |
| volley SKF:172 | anim | chớp | tên | chớp/tia | — | lấy đà, dư âm |
| whirl SKF:214 | — | — (hiện luôn) | quỹ đạo | chớp/tia | — (không bay về tay) | lấy đà, giải phóng, dư âm |
| darts SKF:229 | anim | đám độc nhỏ | phi tiêu | chớp/tia | khói | lấy đà |
| Boss quét `ai/boss.gd:82-86` | báo vùng, anim | — | không | mảnh đá, rung | — | vệt quét, dư âm |
| Boss dậm `boss.gd:92-95` | báo vùng, anim | — | không | vòng, mảnh | — | nứt đất, bụi, dư âm |
| Boss húc `boss.gd:96,124` | báo vùng | tiếng | **không bụi** | mảnh đá | — | giải phóng, vệt chạy, dư âm |
| Boss gai `boss.gd:87,104` | báo vùng | anim | gai mọc | vòng, mảnh | gai lún 0,3 s | vết đất |
| Lợn lao (N1) `enemy.gd:383,405` | cào đất, báo | tiếng | — | đâm đá mới có | — | vệt bụi, cú húc trúng người |
| Thằn lằn cắn (N1) `enemy.gd:390` | co người, báo | — | — | **không** | — | toàn bộ, chỉ người chơi chớp + `bi_trung` |
| Khỉ ném `enemy.gd:400` | báo vòng | tiếng | sỏi, vệt | mảnh | — | lấy đà VFX, dư âm |

Khi tung kỹ năng `_cast=0.55` hạ vũ khí (`held.gd:133`): ná không giương khi ra sỏi khổng lồ. Kỹ năng nổ bằng timer 0,38 s (`actors/player.gd:135`), không theo mốc hoạt ảnh. Ngày 1 không có boss.

## 4. Thứ tự một đòn Ná và Lao (vật lý 60 nhịp/giây)
| Mốc | Việc | Chỗ |
|---|---|---|
| T-0,28 s (Ná) / T-0,55 s (Lao) | Held giương trước theo hồi chiêu | `held.gd:113-131` |
| T-0,16 s | Combat `_begin`: đặt hồi, chọn đích; Lao nặng loé mũi | CC:45-47, 95-105 |
| T0 (≈10 nhịp) | `_release`: `Stance.take` → `world.throw_weapon` → `Projectile.fire` + `vfx.sparks` | CC:113-125, `world.gd:331-340` |
| T0 cùng nhịp | `Juice.shot`: tiếng, bụi, giật máy, ghi `_fly` → `held.fire()` buông tay | CC:127-129, FXL:259 |
| khung vẽ kế | FxLayer dò viên đạn, thay hình sỏi/phóng to lao | FXL:279-300 |
| bay | Ná: dist/18 (bám đích). Lao: dist/13 (tới chỗ đích đứng lúc ném); kẹp 0,12-1,2 s | PRJ:51-83 |
| T1 | `_land`: Lao nặng báo chuyện `_ground_hit` → `_land_fam` → `_strike` | PRJ:94-110,156,237 |
| T1 | `health.hit` **trừ máu** → `_on_damaged` (chớp) → nếu chết: `Juice.death` | `combat/health.gd:40-66`, `enemy.gd:430-455` |
| T1 | `Juice.hit`: hình, khựng (`freeze`), tiếng, giật, rung | PRJ:250, FXL:370-420 |
| T1 | `e.knock`; Lao: `smack` vòng + `Audio.sfx` + `world.shake(0.1)` | PRJ:172-176 |
| T1+0,08 s | số sát thương | `enemy.gd:251-255` |

Khựng hình: Ná thường không khựng; Ná mạnh 0,067, chí mạng 0,033; Lao 0,05/0,10; chết 0,05/0,20 s.

Chỗ hình lệch với lúc gây sát thương:
1. Đích là **tâm** quái (`world.gd:336`): đạn chui qua nửa thân rồi mới trừ máu.
2. Đạn có nội suy (`world.gd:45`) nên hình trễ tối đa 1 nhịp, nhưng `stop()` ẩn ngay: sỏi mất khi còn cách đích chừng 0,3 m (PRJ:94-95).
3. **Ná hụt câm**: đích chết hoặc lạc khi đạn đang bay thì `_land_fam` không có hình, không tiếng (PRJ:158-169, vì `Juice.own`).
4. **Lao gây vùng, hiệu ứng nhân bản**: mỗi con trong 2 m đều có vạch xuyên + lao găm (PRJ:172 → FXL:404,422); một cây lao thành nhiều cây, 4 chỗ dùng lại.
5. Lao không bám đích: đích chạy khỏi 2 m thì lao cắm chỗ trống; hình ném vào chỗ cũ.
6. Lao trúng có hai lớp tiếng và hai lần rung (FXL:415-420 + PRJ:176).
7. Loé mũi lao quyết ở `_begin`, đòn nặng quyết ở `_release` (CC:47 với CC:123): có thể không khớp.
8. Quái xuất hiện khi đã hồi xong: chỉ có 0,16 s, dáng giương Lao giật nhanh.
9. `_big_ms` (FXL:383): 330 ms sau sỏi khổng lồ, Ná thường chỉ còn tiếng, không sao, không bẹp.
10. Lao trượt dò bằng `_pinned_at` 0,12 s (FXL:303): vừa ghim con khác thì cây hụt không cắm đất.

Phụ thuộc khung hình / giờ máy:
- Giờ máy: `Audio` chặn trùng 40 ms (`services/audio.gd`), `snd` 45 ms (FXL:76), `chip` 120 ms (FXL:443), `_big_ms` (FXL:383), pha rung máy (`world.gd:193`), bolas quay (`held.gd` nhánh bolas). Đều không theo `Engine.time_scale` (TW:1293 có slow-mo 0,22).
- Theo khung vẽ: `_run_shots` thả bụi/vệt mỗi khung (FXL:306-322), máy 120 fps dày gấp đôi, dễ chạm trần `DUSTS=80`, `LINES=380`.
- Theo nhịp vật lý: vệt đạn PRJ, `freeze`, hạt trạng thái `_status_fx` (mỗi 6 nhịp), `Engine.get_physics_frames()%N` trong `story_day.gd`.

## 5. Phân biệt chất liệu
Chưa có hệ chất liệu; dữ liệu quái/vật cản không có trường material.
| Chất | Hiện có | Chỗ |
|---|---|---|
| Đất | bụi, vết nứt khi lao cắm/sỏi khổng lồ; không theo mặt địa hình | FXL:334-340,548 |
| Đá | mảnh `STONE` văng cả khi trúng sinh vật; đạn đụng tường: burst xám; đập mỏ, tường vỡ | PRJ:84-85, `harvest.gd:143`, `terrain.gd` |
| Gỗ | chặt cây (dăm, lá, `chat_go`), cổng/thân đổ; `WOOD` trong đòn Lao là cán lao, không phải chất đích | `harvest.gd:105-130`, FXL:412 |
| Giáp | rõ nhất: mẻ, vành xám, "cạch", vỡ phiến, húc đá | FXL:441-504 |
| Sinh vật | chỉ chung `da_trung_nguoi`; chết văng `BONE`/`SOIL`, không có hiệu ứng thịt/da/vảy | FXL:523-546 |

## 6. Còn thiếu (asset/texture/shader/âm thanh)
Hiện có: `assets/vfx/eteru/` (flipbook WebP, Apache 2.0) + `digits.png`; **không có** texture lửa, khói, tàn, vệt, decal.
- Flipbook: lửa lớn (trại), lửa nhỏ (đuốc), lửa liếm mảnh đá; khói giãn nở; bụi bước chân; tia trúng stylized theo vật liệu.
- Texture: tàn lửa, dải vệt thuôn (sỏi, lao, tên), vệt vung tay, decal nứt/cháy/lỗ cắm, noise méo, mảnh lá, mảnh đá/gỗ/vảy có vân.
- Shader: lửa noise-scroll + ramp vàng trắng→cam đỏ; khói soft-particle tan; ribbon trail liền; gió cho cỏ/cây/vải đuốc; decal nhạt dần.
- Lưới: ngọn lửa chéo 2-3 mặt, ribbon, mảnh vỡ vài biến thể.
- Âm: lửa trại/đuốc lách tách (lặp), bước chân theo nền, trúng thịt/đá/gỗ/giáp riêng, dây ná kéo căng, lao xé gió, cắm đất, thằn lằn cắn; bật `amb_gio`.
- Dữ liệu/công cụ: trường chất liệu cho quái/vật cản; cảnh VFX Showcase (hiện chỉ có `phong_thu` cho Ná/Lao/kỹ năng).
- Trước khi vẽ mới: thử dùng lại flipbook eteru có sẵn (hướng chủ dự án từng chốt: lấy hiệu ứng có sẵn, chỉnh cho hợp). `quills orbit nails briar claws rift_*` có hàm `Vfx.skill` nhưng chưa thấy nơi gọi.

## 8 thứ THAY trước ở ngày 1
1. Lửa bếp làng và bếp tắt/khói (MOOD:116-163).
2. Lửa đuốc dọc đường và đuốc báo đêm (CN1:142; TW:1435).
3. Đá Lửa: lõi lửa đa giác (`canh_da_lua.gd:42`).
4. Cột khói, tàn lửa Đá Lửa (CN1:356).
5. Sỏi Ná + đuôi nón (FXL:128-157).
6. Sao trúng, `flash`, `sparks` (FXL:159; VFX:113-120).
7. Bụi đĩa tròn `puff`/`dust` (FXL:95-115), thêm bụi bước chân.
8. Vòng và vạch `ring`/`smack`/`line` trong đòn, chết quái, sỏi khổng lồ (VFX:141,266).
Sửa kèm: Ná hụt câm, quái cắn không có hiệu ứng.
