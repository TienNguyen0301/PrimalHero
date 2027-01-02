# Asset cần sản xuất cho chương 1

Mốc A chạy được bằng asset sẵn có; danh sách này để nâng lên chất lượng thương mại ở mốc B. Mọi hình theo phong cách đang có: **đá, gỗ, xương, hoa văn ngọc sáng, hoang dã ấm áp, toon 3D, khối tròn, không neon, không chữ trong ảnh**.

## Ưu tiên 0: thay chữ bằng hình (thêm 01/01/2027)
Ba ngày đầu nay kể bằng hình. Bản thử đang dùng tạm hiệu ứng tự dựng và icon sẵn có; các món dưới đây làm cho người không đọc hiểu nhanh hơn.

| Tên | Dùng ở đâu | Quy cách | Đang thay tạm bằng |
|---|---|---|---|
| hoạt ảnh `turtle_shiver`, `turtle_warm`, `turtle_call` | Cụ Rùa run lạnh, ấm lên, ngẩng đầu gọi | cùng bộ xương rùa, 1,2–2 giây, vòng lặp cho hai cái đầu; mí mắt sụp thấy rõ từ góc nhìn cao | run bằng mã, sương phủ mai |
| hoạt ảnh `npc_scared`, `npc_thanks`, `npc_point` | người bị vây, được cứu, chỉ hướng | bộ xương dân làng, 0,8–1,5 giây | clip đứng và chạy |
| hoạt ảnh `hero_lean` | bài đứng yên ném lao: ngả người lấy đà | bộ xương hero, 0,6 giây | nghiêng model bằng mã |
| `ember_stone` | mảnh đá ấm trên mai | model thấp đa giác, cỡ bằng đầu hero, thớ cam sáng | quầng sáng và hình lửa |
| icon `cage` | nơi ngày 4, người bị nhốt | 256×256, PNG nền trong | ổ khoá, trái tim |
| icon `cold`, `warm` của Cụ Rùa | thanh hành trình, bong bóng | 256×256, cùng một gương mặt rùa hai trạng thái | bông tuyết, lửa |

Prompt ảnh:
- **cage:** "Mobile game icon, a small wooden and bone cage tied with rope, a scared prehistoric child holding the bars inside, warm rim light, hand-painted toon style, chunky rounded shapes, dark brown outline, transparent background, 256 by 256, readable at 48 pixels, no text."
- **cold:** "Mobile game icon, face of a kind old giant turtle, frost on the brow, half-closed heavy eyelids, small pale breath cloud, cool blue-green palette, hand-painted toon style, dark outline, transparent background, 256 by 256, no text." **warm:** cùng khuôn mặt, cùng góc, "eyes open and smiling, amber glow from below, frost melting into two drops".

Âm thanh đi cùng (WAV 44,1 kHz mono, không lời nói): `rua_run` thở run 1,5 giây; `rua_am` thở phào trầm ấm 1,2 giây; `nguoi_keu` kêu thất thanh không thành lời 0,8 giây; `nguoi_mung` reo ngắn 0,6 giây; `da_lo` đất rung rồi đá lăn 2,5 giây; `keu_cuu_xa` tiếng gọi vọng xa 1,8 giây.

## Ưu tiên 1: nhìn thấy trong từng trận
| Tên | Dùng ở đâu | Quy cách |
|---|---|---|
| `fx_dust_low` | trúng đòn, lợn đâm đá | ảnh chuỗi 4×4, ô 256 px, PNG nền trong |
| `fx_crack_a`, `fx_crack_b` | ném nặng, sỏi mạnh, đâm đá | 512×512, PNG nền trong, nhìn thẳng từ trên |
| hoạt ảnh `sling_run` | thế chạy của Ná | cùng bộ xương hero, vòng lặp 0,6 giây |
| hoạt ảnh `spear_plant` | thế đứng của Lao | cùng bộ xương, 0,6 giây, giữ tư thế cuối |

Prompt ảnh:
- **fx_dust_low:** "Sprite sheet, 4 by 4 grid, 16 frames in reading order, low ground dust puff seen from a high three-quarter top-down camera, expands outward and flattens, then breaks into wisps. Hand-painted toon style, soft rounded shapes, two tone cream and warm brown (#e8dcc4, #b79a72), no outline, transparent background, each frame centred in its cell with 16 px margin, no text."
- **fx_crack_a / _b:** "Ground crack decal seen straight from above, one impact point slightly off centre, five to seven uneven branches of different length and thickness, some forking, a few small stone chips along the edges. Hand-painted toon style, dark warm brown (#2a1d14) with a thin lighter rim, transparent background, 512 by 512, no perfect symmetry, no glow, no text." Bản b: "three long branches pointing one direction, as if hit by a thrown spear".

Mô tả hoạt ảnh:
- **sling_run:** nửa dưới chạy như clip `run`; tay trái giữ chạc ná trước ngực, tay phải kéo dây ra sau tai, vai nhún theo bước.
- **spear_plant:** hai chân mở rộng, hạ gối, tay phải đưa lao ra sau ngang tai, tay trái chỉ về trước; 0,4 giây đầu hạ người, sau đó giữ, thân hơi run vì căng sức.

## Ưu tiên 2: làm rõ câu chuyện
| Tên | Dùng ở đâu | Quy cách |
|---|---|---|
| `map_rung_soi` | nền bản đồ hành trình | 1000×1100, đúng bảy nơi: bìa rừng, mỏ đá, suối, trảng, hẻm, đồi, tổ |
| `trait_*` (8 hình) | thẻ nét | 520×400, thay hình người que |
| `env_cliff_a/b/c` | vách, bậc đá | model thấp đa giác, dài 4 m, ghép nối được |
| `env_wall_cracked` | tường nứt | dài 4 m, kèm bản vỡ thành 6–8 mảnh |

Prompt ảnh:
- **map_rung_soi:** "Top-down illustrated journey map of a prehistoric forest valley, portrait 1000 by 1100. A dirt trail winds from the bottom right up to the top, passing in order: forest edge with tall ferns, an old grey stone quarry with stepped ledges, a blue stream with a broken log bridge, a yellow grass clearing, a narrow rocky gorge, a rounded hill that subtly looks like a sleeping giant's head, and a dark rocky den with a pair of huge horns above it. Hand-painted toon mobile game style, warm greens and earth browns, soft light, gentle dark vignette at top and bottom, no text, no icons, no characters."
- **trait_*:** "Mobile game skill card illustration, 520 by 400, a small brown-haired prehistoric hunter boy with a teal scarf, dark green background (#14201a), one clear action, bold silhouette readable at thumbnail size, hand-painted toon style, amber and jade accents, no text." Hành động: *Đà chạy* lao tới, viên sỏi khổng lồ rời ná · *Đứng vững* khuỵu gối sau khiên ánh ngọc đỡ cú húc · *Nổ xác* con thằn lằn vỡ tung thành đá văng vào hai con bên cạnh · *Choáng lan* vòng sao đá nhảy từ con này sang con kia · *Né sát* lăn khỏi vòng đỏ trong gang tấc · *Vét đồ* ôm gỗ đá, móng vuốt phát sáng · *Phá đòn* lao nổ trước mặt con lợn đang gồng, nó khựng lại · *Giữ lều* đứng trước lều, lưng tựa lửa, tay siết ná.

## Ưu tiên 3: âm thanh
| Tên | Lúc nào | Mô tả |
|---|---|---|
| `giap_me` | đánh vào giáp đá | "cạch" khô, ngắn 0,15 giây, 3 biến thể: đá nhỏ gõ vào đá dày |
| `giap_vo` | giáp vỡ | 0,7 giây: rắc một nhịp, rồi mảnh đá nặng rơi lộp độp |
| `da_tang_vo` | lợn đâm đá, tường nứt đổ | 1 giây: thịch trầm, vỡ đục, sỏi lăn |
| `tich_day` | thế Ná, Lao vừa đầy | "ting" xương gõ vào ngọc, 0,25 giây, nhẹ |
| `lao_cam_dat` | lao cắm xuống | phập gỗ vào đất, đuôi rung 0,3 giây |
| `cau_do` | gỗ đổ thành cầu | 1,5 giây: gỗ nứt dài, đổ, chạm nước |
| `sung_rong` | bóng Vua Sừng Đá | 2 giây: rống trầm từ xa, vọng vách đá |

Quy cách: WAV 44,1 kHz mono, đỉnh −3 dB, không nhạc nền, không tiếng người.
