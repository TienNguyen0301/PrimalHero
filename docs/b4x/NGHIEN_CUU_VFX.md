# Nguyên tắc cảm giác đòn và VFX áp cho Ná, Lao (Agent B, 01/01/2027)

Nguồn đọc trên mạng; phần lớn là bài tóm lược, chưa xem video gốc thì ghi rõ. Chỉ rút ý, không chép hình của game nào.

| # | Nguyên tắc | Áp vào đâu | Nguồn |
|---|---|---|---|
| 1 | Một đòn có ba pha: lấy đà ngắn, đỉnh gắt đến sớm, tan dần dài hơn nhưng nhạt. | Lao: ngả người 0,4 s, chạm thì chớp dưới 0,1 s, lao cắm rung rồi mới tan. | [VFX Apprentice: timing](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx), [anticipation-impact](https://sites.google.com/view/art379/lessons/anticipation-impacts) (chỉ đọc đoạn trích) |
| 2 | Lấy đà làm bằng chuyển động nhỏ ngược hướng trước cú chính. | `held.gd`/`player.gd`: người ngả ra sau rồi chồm tới; không thêm hình báo trên đất cho đòn thường. | [VFX Apprentice: FX timing](https://www.vfxapprentice.com/courses/fx-timing-principles) (đoạn trích) |
| 3 | Khựng hình: cả hai bên dừng một nhịp, đòn ném khựng ít hơn đòn cận, có trần, game đánh bầy dùng rất ít. | Chỉ con TRÚNG đòn đứng hình (Ná 45 ms, Lao 90-140 ms); hero và thời gian chung không dừng để không hỏng điều khiển. | [Sakurai, cột báo về hitstop (bản dịch)](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/) |
| 4 | Trong lúc khựng, con bị đánh rung ngang rồi tắt dần. | `enemy.gd` `freeze()`: mô hình rung theo phương vuông góc hướng đòn. | như trên |
| 5 | Rung máy theo hướng ngược phát bắn, tắt nhanh; không rung đều tay. | `fx_layer.gd` `kick()`: chỉ Lao, đòn mạnh, kỹ năng, quái gục. | [Vlambeer, Art of Screenshake (tóm lược)](https://www.gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games) |
| 6 | Nhiều lớp phản hồi cho cùng một hành động, đúng cùng một khung. | `FxLayer.hit()` là một chỗ duy nhất phát hình, khựng, tiếng, rung, quái giật. | [Juice It or Lose It](https://gdcvault.com/play/1016789/Juice-It-or-Lose) (chỉ thấy mục, chưa xem) |
| 7 | Đầu đạn sáng và sắc nhất, đuôi nhạt và mảnh: đọc được hướng và tốc độ. | Viên sỏi có viền sẫm, đuôi ngà ngắn; lao có sống ngà mảnh như lưỡi dao. | [Riot VFX style guide qua VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips) (đoạn trích) |
| 8 | Tránh trắng và đen tuyệt đối trên mảng lớn; giá trị sáng cao chỉ ở điểm cần nhìn. | Không chớp trắng cả màn; lõi ngà `#fff4dc` bán kính dưới 1,2 m, dưới 100 ms. | [Riot: LoL VFX style guide](https://nexus.leagueoflegends.com/en-us/2017/10/dev-leagues-vfx-style-guide/) (đoạn trích) |
| 9 | Hình dáng và nhịp phải tự nói khác biệt, màu chỉ là lớp phụ. | Ná: chấm tròn, sao 4 cánh, vụn nảy, tiếng cao. Lao: vạch dài, rãnh đất, cán cắm, tiếng trầm. | [VFX staples: shape, color, motion](https://80.lv/articles/vfx-staples-shape-color-and-motion/) (đoạn trích) |
| 10 | Giữ thứ tự nhìn: báo đòn địch > hero > quái > đòn của ta > trang trí. Đỏ chỉ của địch. | Mọi mảng của ta thấp, mờ, không đỏ; vùng báo vẽ sau cùng (test giữ). | [Riot: clarity in League](https://riotgames.com/en/news/dev-clarity-in-league) (đoạn trích) |
| 11 | Cái chết có nhịp riêng: dừng, bật, tan thành mảnh; một phần ngẫu nhiên cho khỏi đều. | `enemy.gd` gục: khựng 110 ms, bật cung, rơi xuống thì vỡ bụi, đá và xương. | [Vlambeer (tóm lược)](https://www.gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games) |
| 12 | Báo trước chỗ rơi bằng bóng lớn dần: người xem chờ được cú chạm nên cú chạm nặng hơn. | Sỏi khổng lồ bay cầu vồng, bóng trên đất đậm và to dần. | Suy luận của agent từ nguyên tắc 1 |

Số đo Archero, Survivor.io, Hades do nhóm khác làm: `nghien_cuu/D_chien_dau_vfx.md`.
