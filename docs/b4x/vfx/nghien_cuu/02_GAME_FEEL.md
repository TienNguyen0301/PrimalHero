# 02 — Cảm giác đòn (game feel): nghiên cứu và đề xuất cho Ná, Lao, Sỏi khổng lồ

Ngày 01/01/2027. Chỉ nghiên cứu, chưa chạy game, không xem video nên **không có mốc thời gian**. Mọi số đề xuất là ƯỚC TÍNH để thử, không phải số lấy từ nguồn. Không đổi sát thương, hồi chiêu, tốc độ đạn, tầm, bán kính, độ đẩy. Bổ sung cho `../../05_VFX_CAM_GIAC_DON.md`.

## 0. Nguồn và độ tin
| Nguồn | Đã đọc gì | Rút ra |
|---|---|---|
| [Sakurai, cột về hitstop (bản dịch của fan)](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/) | trang | Khựng hai bên, bên trúng rung; đạn bay khựng ít hơn; có trần; đánh bầy dùng rất ít |
| [SmashWiki: Hitlag](https://ssbwiki.com/Hitlag) | trang (wiki cộng đồng) | Khựng tăng theo sát thương, có trần 20–30 khung; đạn trúng thì người bắn không bị nhân thêm theo số người |
| [PlayStation Blog: combat God of War 2018](https://blog.playstation.com/2022/10/04/game-developers-explain-what-makes-god-of-war-2018s-combat-tick/) | trang (dev hãng khác bình luận, không phải đội làm game) | Bật ngay tư thế trúng rồi giữ; máy xa thì bớt rung, bù bằng tiếng trầm và hoạt ảnh; phản ứng quái phóng đại |
| [Riot: Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) | trang | Độ nổi phải bằng độ quan trọng; hình không được báo tầm lớn hơn thật; đạn phải đọc được hướng |
| [VFX Apprentice: 10 ý từ LoL VFX Style Guide](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips) | trang (tóm lại của bên thứ ba; PDF gốc đã chuyển hướng) | Phần chính đậm, phần phụ mờ; đỉnh sáng chỉ ở chớp trúng; đỉnh va chạm nằm trong 1/4 đầu đời hiệu ứng; ngắn |
| [Audiokinetic: giới hạn voice](https://www.audiokinetic.com/en/how-to-get-a-hold-on-your-voices-optimizing-for-cpu-part-1) | đoạn trích tìm kiếm | Trần số bản phát theo nhóm, theo ưu tiên |
| [Splice: thiết kế tiếng vũ khí](https://splice.com/blog/design-weapon-sound-video-games/) | đoạn trích | Lớp chạm, thân, trầm, đuôi; lệch cao độ và âm lượng vài %; transient nằm ngay đầu file |
| [Naavik: Survivor.io theo dấu Archero](https://naavik.co/deep-dives/survivorio-archeros-footsteps/) | trang (bài kinh doanh, nói ít về hình) | Một ngón, tự ngắm; góc nhìn xa; sức mạnh truyền đạt rõ |
| [MH Wilds khôi phục hitstop](https://www.pcgamer.com/games/rpg/monster-hunter-wilds-game-director-says-the-betas-missing-hitstop-has-already-been-tweaked-thanks-to-very-positive-feedback-from-hitstop-hungry-veteran-hunters) | đoạn trích | Khựng quá mạnh bị chê vướng, bỏ nhiều thì vũ khí nặng mất lực |
| [Vlambeer, Art of Screenshake](https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games) | bài tóm tắt, **chưa xem talk** | Rung ngược hướng bắn; chồng nhiều chi tiết nhỏ |
| [Juice It or Lose It (GDC Vault)](https://gdcvault.com/play/1016789/Juice-It-or-Lose), [Eiserloh: Juicing Your Cameras](https://gdcvault.com/play/1023146/Math-for-Game-Programmers-Juicing), [God of War GDC 2019](https://gdcvault.com/play/1026423/Evolving-Combat-in-God-of) | **chỉ thấy trang mục** | Không trích nội dung |
| Hades | **không tìm được bài chính chủ** về độ đọc; chỉ có bài fan | Mục 5 về Hades là suy luận |

## 1. Khung nhìn thật trong mã (cơ sở cho mọi tỉ lệ)
- Trên lưng rùa/đi săn: cúi 57°, fov 34 theo bề ngang, cách 17,6–18,6 m (`turtle/turtle_world.gd` `_far`, `_tilt`), tức màn rộng khoảng **11 m**. Chế độ cũ trong `world.gd` là 42°/53°, cách 10,4–15,5 m.
- Vùng bán kính 3,2 m (Sỏi khổng lồ) chiếm khoảng **56% bề ngang, 12% diện tích** màn 9:16.
- Rung đòn thường hiện nay `shake(0.025)` lệch 0,012 m, khoảng 0,1% bề ngang: coi như không thấy.

## 2. Chuỗi một đòn (khung ở 60 fps)
| Pha | Nhanh-nhẹ | Chậm-nặng | Nguyên tắc |
|---|---|---|---|
| Lấy đà | 10–16 | 24–36 (2/3 cuối gần đứng yên) | Nằm **trong** hồi chiêu, không lùi thời điểm ra đòn |
| Ra đòn | 2–3 | 3–5 | Một khung nhảy tư thế rõ; không nội suy mềm |
| Bay | theo tốc độ đạn | theo tốc độ đạn | Hình kéo dài theo hướng, mũi sáng, đuôi mờ |
| Trúng | chớp 3–4 | chớp 4–6 | Tư thế trúng hiện ngay khung đầu |
| Dư âm | 8–12 | 20–30, vệt đất 60–90 (alpha thấp) | Tắt trước đòn kế |

| Phản hồi | Đủ | Quá (màn dọc, đánh liên tục) |
|---|---|---|
| Khựng (chỉ hình con trúng; **không** `Engine.time_scale`, AI và sát thương chạy nguyên) | nhẹ 0–2 khung; nặng 4–5; chí mạng/kỹ năng 5–7 | nhẹ ≥4 mỗi 0,8 s; bất kỳ >10; khựng cả hero hoặc cả game |
| Lùi hình (offset model, không đổi `knock`) | nhẹ 0,08–0,12 m, hồi 8 khung; nặng 0,25–0,35 m, hồi 14 | >0,5 m (hình lệch khỏi va chạm) |
| Rung quái | ±0,04–0,07 m, ngang, trong lúc khựng | rung dọc làm chân lún |
| Rung máy (% bề ngang, thời lượng) | nhẹ 0; nặng 0,4%/6 khung; kỹ năng 1,2%/12; trùm nện 1,8%/15 | >2,5% hoặc >0,35 s; rung ở mọi đòn thường |
| Giật máy theo hướng (một nhịp rồi về) | chỉ đòn nặng 0,3–0,5% ngược hướng bắn | cộng dồn theo số quái trúng |

Nhiều quái trúng cùng một đòn: khựng tối đa 3 con gần tâm, rung máy tính **một lần**.

## 3. Phân cấp (nhìn ra ngay, không che)
| Cấp | Khác bằng | Phủ màn tối đa (diện tích, thời gian đỉnh) |
|---|---|---|
| Thường | vệt mảnh + chớp nhỏ; không vòng đất, không rung | 2%, ≤4 khung |
| Cường hoá (phát thứ 5 Ná, trúng đầu đàn của Lao) | **đổi hình** đạn + báo trước lúc lấy đà + tiếng thêm một lớp | 4%, ≤6 khung |
| Chí mạng | chớp sao dài theo hướng, số to và nảy, tiếng "nứt" cao | 4%, ≤6 khung |
| Kỹ năng chủ động | tụ lực ở hero 20+ khung + vật thể riêng, lớn | 15%, ≤12 khung |
| Diện rộng | bóng/vùng hiện trước + một đỉnh duy nhất + bụi rìa, **tâm trống** | 30% (mảng đục ≤10%), ≤18 khung |
| Trùm | vùng báo đỏ (chỉ phe địch), tiếng cảnh báo, rung mạnh nhất | báo 40% được vì alpha thấp; nổ 25% |

Đỉnh trắng chỉ ở lõi chớp, ≤5 khung. Đổi cấp bằng hình, nhịp, tiếng trước; màu và cỡ sau.

## 4. Phản ứng mục tiêu và âm thanh
Mọi chất: đẩy và nghiêng **theo vận tốc đạn** (đạn nổ thì từ tâm ra); mảnh văng nón 60° quanh hướng đó, đòn xuyên văng thêm phía sau lưng.

| Chất | Hình | Mảnh | Tiếng (chạm + thân) |
|---|---|---|---|
| Sinh vật mềm | bẹp 12–25% rồi nảy, chớp ấm 5 khung | ít giọt, lông | "bốp" đục, trầm vừa |
| Giáp đá/vỏ | không bẹp; khựng, rung cứng, tia lửa tại điểm chạm, đạn nảy ra | dăm đá nhỏ | "cắc" cao + "cộp" ngắn |
| Gỗ | nghiêng rồi lắc tắt dần; lao **cắm lại** 30–50 khung | dăm dài xoay | "cụp" rỗng |
| Đất | không phản ứng vật; lõm tối + vòng bụi thấp | cục đất rơi nhanh | "phụp" trầm, không đuôi cao |
| Đá | nứt sáng ngắn, đứng yên | khối góc cạnh, nặng, nảy 1 lần | "rắc" + đá lăn |

Âm thanh theo trọng lượng (ms): transient 0–20, thân 20–120, đuôi 120–400. Nhẹ = transient + thân, <150. Nặng = đủ ba lớp cộng trầm 60–120 Hz, <500; loa điện thoại hụt trầm nên thân phải có 200–500 Hz. Mỗi nhóm 3–4 biến thể, không lặp liền, cao độ ±6% (nặng ±3%), âm lượng ±1,5 dB.
Chống ồn: một đòn trúng N con phát **một** tiếng va (thêm lớp "cụm" nếu N≥3, tối đa +3 dB); cùng tiếng cách ≥40 ms; trần 3 tiếng va nhẹ, 2 nặng, 8 toàn bộ; ưu tiên cảnh báo trùm > kỹ năng > chí mạng > thường > nhặt đồ. Không dùng tiếng nổ bom cho đá.

## 5. Giữ màn đọc được khi đông quái
Archero/Survivor.io: nguồn đọc được chỉ xác nhận tự ngắm, một ngón, máy xa; phần còn lại dưới đây là **suy luận thiết kế, chưa kiểm bằng hình**. Hades: tương tự, không có nguồn chính chủ.
- Thứ tự sáng cố định: vùng nguy hiểm > hero > quái > đòn ta > đồ rơi > trang trí.
- Mỗi phe một tổ màu và hình; đỏ chỉ dành cho địch.
- Đòn ta thấp, ngắn; phần lâu là vệt đất mờ dưới chân quái, không phải khói che thân.
- Khi quá tải (>12 quái hoặc >20 hiệu ứng sống): bỏ mảnh phụ, bỏ khựng đòn thường, gộp số sát thương.
- Người chơi thể loại này hay xin thanh giảm độ đục hiệu ứng và tắt số ([ví dụ diễn đàn Last Epoch](https://forum.lastepoch.com/t/adjustable-skill-transparency-visual-clarity-improvements/76947)): cân nhắc "Hiệu ứng: đủ/gọn".

## 6. Bảng đề xuất (khung 60 fps)
Giữ nguyên: Ná hồi 0,8 s, đạn 18 m/s, vòng cung 0,35; Lao hồi 1,6 s, 13 m/s, cung 1,3, bán kính 2 m; nhả đòn sau `WINDUP` 0,16 s (10 khung); Sỏi khổng lồ: tung sau 0,38 s (23 khung), bay 0,16–0,46 s (10–28 khung), bán kính 3,2 m.

| Pha | Ná (giòn, nảy) | Lao (nặng, xuyên) | Sỏi khổng lồ |
|---|---|---|---|
| Anticipation | 17 khung giương (`READY` 0,28 s) + 10 khung chờ nhả: dây căng, người ngả 5°, viên sỏi lấp ló; 4 khung cuối đứng hẳn. Phát thứ 5: viên to hơn 30%, dây rung | 17 + 10: kéo tay quá vai, vặn thân, chân trước dậm bụi nhỏ, đầu lao loé 3 khung | 23: giương quá cỡ, sỏi vụn hút vào ná, hero lún; bóng/vành đất mờ tại điểm rơi (phe ta, không đỏ) |
| Release | 2: dây bật quá đà, rung tắt 10 khung; 1 chớp 3 khung; không rung máy | 3: thân đổ tới, theo đà 14 khung; cung gió ngắn 5 khung; giật máy 0,25% | 4: dây quật, hero bật lùi hình 0,2 m, giật máy 0,5% |
| Travel (6 m) | ~20: sỏi xoay, vệt 0,6–0,8 m, rộng ≤0,15 m, tắt 6 khung | ~28: thân lao chúc theo cung, 2 vệt gió mảnh ở đuôi, bóng đất rõ dần | 10–28: đá xoay chậm, bóng đất to dần, đuôi bụi thưa |
| Impact | khựng 2 (phát 5: 5); lùi 0,1 m; 4–5 dăm bật **ngược và lên**, sỏi nảy 1 cái rồi mất (chỉ hình); chớp 4; không rung máy | khựng 5 (con chính), 3 (con bên, tối đa 2); lùi 0,3 m theo hướng lao; dăm văng ra **sau lưng**; lao cắm rung đuôi; rung 0,4%/6 | khựng 7; chớp 5; nứt sao + vòng bụi tới đúng 3,2 m trong 8 khung; 8–12 khối đá to; rung 1,5%/15; quái hất từ tâm |
| Dissipation | ≤10 khung, không để lại gì | lao đứng 40 khung rồi co 10; vết nứt 45 | bụi rìa ≤30, vết nứt mờ 90 (alpha <0,4), mảnh con theo nhịp mã hiện có |
| Âm | dây "tách" + rít rất nhẹ; trúng "cắc" <120 ms | "hự" tụ + vút trầm; trúng "phập" + gỗ rung đuôi 300 ms | cọt kẹt tụ; vút trầm; "rầm" đá ba lớp + sỏi rơi 500 ms |
| Phủ màn | ≤2% | ≤4% | ≤15% đỉnh (mảng đục), vòng mảnh tới 30% |

Lưu ý cho chủ dự án: mã hiện **bắn thẳng** Sỏi khổng lồ từ ná (`skill_fx.gd` `boulder`, đúng mô tả trong `skills.json`), không phải đá rơi. Nếu muốn "đá từ trời rơi xuống": giữ nguyên khung va chạm, chỉ đổi đường bay (bắn vút lên 6 khung, biến mất, rơi xuống kèm bóng). Đây là đổi hình ảnh/mô tả, cần duyệt.

## 7. Thứ tự làm và cách nghiệm
1. Phản ứng mục tiêu (khựng riêng, lùi hình, rung) và tiếng theo loại: lợi nhất.
2. Dáng lấy đà, hình đạn/vệt riêng Ná và Lao. 3. Sỏi khổng lồ.
Nghiệm: quay 60 fps trên điện thoại, tắt tiếng vẫn phân biệt được Ná/Lao; nhắm mắt nghe vẫn phân biệt; 12 quái vẫn thấy hero và vùng nguy hiểm.
