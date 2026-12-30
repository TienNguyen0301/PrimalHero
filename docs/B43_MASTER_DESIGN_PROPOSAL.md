# B4.3.1-R1 — Beastback: thiết kế tổng thể, phương án B+

Ngày 29/12/2026. Baseline review `c2605b2`, baseline gameplay `65bcf4a60535d7fd66f05ba711243eef577dba67`. **Trạng thái: được duyệt có điều kiện ngày 29/12/2026, chỉ `.0` và `.1`** ([báo cáo triển khai](B432_IMPLEMENTATION_REPORT.md)); `.2` và `.3` đã làm, `.3` được chấp thuận có điều kiện; phần MUST còn lại (`.4`, `.6`, `.7`, `.8`) được duyệt làm trong một batch ngày 29/12/2026 và **đã làm xong** (báo cáo mục 15); ba lỗi bản lưu và thưởng tìm thấy khi nghiệm thu (F-4323A-05, F-4323A-06, F-4324-01) đã sửa và **source được reviewer chấp thuận ngày 30/12/2026** (báo cáo mục 16). **Chưa qua toàn bộ cổng phát hành:** tiêu chí bot 12/12 và không quá 5 lần thua tại một đêm mới đạt 11/12, chuyển thành cổng của B4.5. Mười quyết định đã có trong code được duyệt bù cùng ngày (mục 12); các số kinh tế trong đó là **thông số thử nghiệm Alpha**. B4.4 xong phần code, B4.5 đã đo xong, chưa áp số nào ([báo cáo](B44_B45_BAO_CAO.md)). Cửa đo đêm có tên: **không đạt**. **MD-27 hoãn tới B4.5** (chủ dự án quyết ngày 29/12/2026): trong B4.3.2 không sửa `nights.json`, không icon hay UI báo đêm. Các hệ thống B+ khác không bị thu hẹp.

Bản này thay bản B đã nghiệm thu về tài liệu ở `c2605b2` (chủ dự án chưa duyệt phương án B nguyên trạng). Chi tiết: [chiều sâu gameplay](b43/GAMEPLAY_DEPTH_BPLUS.md) · [bốn kiểu chơi](b43/PLAYER_STRATEGY_PROFILES.md) · [kinh tế, rủi ro](b43/BPLUS_ECONOMY_AND_RISK.md) · [biên bản phản biện](b43/REVIEW_BPLUS_DESIGN.md). Sáu báo cáo cũ A–F ở [docs/b43/](b43/) còn nguyên; chỗ nào khác nhau thì theo bản này.

Nhãn: **FACT** đọc thấy trong code, dữ liệu · **ESTIMATE** ước tính · **HYPOTHESIS** cần kiểm chứng · **PROPOSAL** đề xuất. Không chạy Godot ở giai đoạn này.

## 1. Tóm tắt B+

1. **B+ không thêm nhiều nội dung hơn B; nó làm cho lựa chọn thành thật.** Đọc lại code cho thấy trong B, lối dữ vẫn thắng ở mọi tài nguyên, đầu đàn chỉ là lợn hiện có đổi tên, và báo trước đêm không giúp được gì vì các đêm quá giống nhau.
2. **Trụ cột: ngày nối với đêm, có điều kiện.** Bảy đêm có kiểu rõ (đêm Dơi: rào gần như vô dụng; đêm Phá Rào: rào là tất cả), báo từ hôm trước. Về lưng trước chuông thì xây kịp đêm nay, sau chuông thì để cho mai: luật này đã có sẵn. **Đo ngắn ở mốc đầu tiên, đạt mới làm.**
3. **Bốn loại mục tiêu, mỗi loại một phần thưởng riêng:** dấu chân (thú), rương (trang bị), đầu đàn lớn (Lõi Thú), mạch (gỗ hoặc đá, thứ kho đang thiếu). Luân phiên bằng bảng dữ liệu, không ngẫu nhiên.
4. **Quyền chọn của người chơi:** game không thay con thú đã chọn, cấp thú dùng chung nên đổi con miễn phí, mũi tên vàng thôi ép thứ tự xây.
5. **Bốn kiểu chơi** (thám hiểm, săn, xây, thuần thú) không kiểu nào trội mọi mặt trong mô hình (đứng ở 8 trên 9 tổ hợp hệ số). Người thuần thú **có lẽ** không bị kẹt; chưa chứng minh, có lượt bot riêng để kiểm (HYPOTHESIS).
6. **Phát hiện mới, phải sửa trước Alpha:** bản lưu hỏng hoặc của phiên bản lạ bị ghi đè ngay khi mở game, không giữ lại bản cũ.
7. **Bản nháp đầu bị phản biện bác bốn điểm chặn** và đã làm lại: đêm "dồn cổng", gỗ hay đá theo đêm, lỗ hổng Lõi, cửa hàng bán gỗ đá ([biên bản](b43/REVIEW_BPLUS_DESIGN.md)). Chưa có gì chứng minh game vui hay cân bằng hơn.
8. Giờ làm mới: **MUST 18,5–31, cả SHOULD 22,5–40**, trần đề nghị 40. Có **40 quyết định**, 14 mới; mọi dòng đang chờ duyệt.

## 2. So bốn phương án

| Tiêu chí | A. Tối thiểu | B. Bản cũ | **B+ (đề xuất)** | C. Sâu |
|---|---|---|---|---|
| Nội dung | sửa lỗi, 2 khung đường, tên nơi | A + dấu chân, rương hay thú | B + ngày nối đêm, thưởng theo loại, bốn kiểu chơi | B + độ hiếm, biến thể, luật farm từng vùng, thử thách |
| Quyết định mỗi ngày có hệ quả | khoảng 0–1 | 1, nhưng lối dữ trội | 1 chắc chắn (lối); thêm 1–2 khi có lý do: xây món nào, về sớm, thú nào (HYPOTHESIS) | nhiều, dễ quá tải |
| Lối trội tuyệt đối | có | có, khi hết dấu | không, theo mô hình | chưa biết |
| Ngày ảnh hưởng đêm | gián tiếp | gián tiếp | trực tiếp ở 7 đêm **nếu đạt cửa đo**, và 5 trận trùm | có |
| Asset mới | 0 | 1 hình, 1–2 icon | 1 hình, khoảng 6 icon | nhiều |
| UI | không đổi | icon trên thẻ | icon trên thẻ, icon đêm | kho đồ, so sánh, phân giải |
| Rủi ro kỹ thuật | thấp | vừa | vừa; đụng kinh tế gỗ đá, cửa hàng và 7 đêm | cao |
| Cân bằng phải làm lại | rất ít | ít | vừa: kiểm bốn kiểu chơi, vài đêm | gần như toàn bộ B1–B4 |
| Đạt yêu cầu ALPHA 1 | không, thiếu thuần hoá | có | có | có |
| Giờ (ESTIMATE, tin thấp) | 5–8 | 12–20 | **22,5–40**, MUST 18,5–31 | chưa ước được |

**Vì sao không giữ B:** rẻ hơn khoảng 10 giờ nhưng sau khi hết dấu chân thì quay về "luôn đi lối dữ". **Vì sao không chọn C:** đoán trước điều người chơi chưa nói và làm mất số đã đo.

## 3. Phần thay đổi từ B sang B+

| Chủ đề | Bản B | B+ | Vì sao |
|---|---|---|---|
| Vị trí thưởng | thú ở lối an toàn, rương ở lối dữ, cố định | luân phiên theo bảng, hai lối luôn khác loại | cố định là một câu hỏi lặp 20 lần |
| Thưởng lối dữ | gỗ đá ≥1,5 lần, máu ≥1,35 lần | thưởng theo loại; máu ×1,35 chỉ ở rương và đầu đàn | xoá lối trội |
| Đầu đàn | thay lợn giữa ngày | thêm ngoài lợn, cho 2 Lõi | bản cũ trùng thứ đang có |
| Rương lối | trang bị, Lõi, 12/12 | 2 lượt trang bị, không Lõi, không gỗ đá | mỗi nguồn một vai |
| Mạch quý | gỗ đá gộp, tổng không đổi | mạch gỗ **hoặc** đá, là thứ kho đang thiếu; ×2,0 | gỗ luôn nghẽn, đá dư về cuối |
| Đêm | giữ nguyên | **chuyển B4.6** (MD-27, đo hai lần không đạt); B4.3.2 giữ nguyên lịch đêm. Trước đó: 7 đêm có tên, bỏ 3 cặp trùng | đêm quá giống nhau |
| Bù người săn thú | một món trang bị | 12 gỗ, 12 đá và 3 Lõi mốc | món trang bị chỉ đáng khoảng 13 Vỏ Sò |
| Tự cưỡi | so tốc độ | tốc độ, nhưng **không bao giờ đè lựa chọn tay** | quyền chọn |
| Cấp thú | riêng từng con | chung cả đàn | đổi thú không bị phạt |
| Dê Núi | giảm sát thương tro, dung nham | thêm 1 món mỗi mỏ khi cưỡi | bản cũ không ai dùng |
| Rương gỗ | mua không giới hạn | 1 mỗi ngày | không thì săn đồ vô nghĩa |
| Cửa hàng bán gỗ đá | 40 mỗi loại mỗi ngày, không nhắc tới | 10 mỗi loại | không thì mọi quyết định vật liệu giải bằng 40 Vỏ Sò |
| Yêu cầu chuồng | 8 con cấp 4–5 về 3 | bậc 1 cần 1, bậc 2–3 cần 2, từ bậc 4 cần 3 | nhịp chuồng thật: cấp 3 chỉ có ở ngày 24–27 |
| Ngày 41–42 | một lối | mở chọn đường, không sự kiện | vùng 5 không có lựa chọn |
| Số ngày có dấu | 28 | 20 | cái giá của luân phiên |
| Bản lưu | giữ VERSION 3 | thêm: chép file hỏng; file phiên bản mới hơn thì không cho vào chơi | lỗi mất dữ liệu |
| Quảng cáo Alpha | giữ hết | tắt hai chỗ tạo tài nguyên | luật Alpha |
| Giữ nguyên | 7/14 thú, bản đồ bán ngẫu nhiên, dạy không chữ, Endgame tối thiểu, biến thể vũ khí ở B4.6 | như B | – |

## 4. Gameplay loop và cách các hệ nối nhau

```
SÁNG trên lưng                NGÀY dưới đất               CHUÔNG                     ĐÊM
icon đêm nay, đêm mai ─┐  ┌─> D thú ──> cưỡi, vét nhanh ─┐
thoại "dơi phá lều"    ├─>│   R trang bị ─> hero trụ     ├─> về sớm: xây ngay ──> kiểu đêm thử
chọn thú, cự thú       │  │   A Lõi ──> vũ khí lên bậc   │   vét thêm: để mai      đúng món đã xây
góp vật liệu ──────────┘  └─> M thứ kho thiếu ──> xây ───┘                              │
     ^──────────────── nhà hỏng, thưởng, Vỏ Sò, nơi mới <───────────────────────────────┘
```

| Hệ | Nhận từ | Đưa cho | Quyết định sinh ra |
|---|---|---|---|
| Chọn đường | bảng luân phiên, đêm sắp tới | loại thưởng hôm nay | thiếu gì nhất |
| Farm | lối, tốc độ thú | gỗ, đá riêng loại | về sớm hay vét |
| Thuần hoá | chuồng, cờ truyện, dấu chân | tốc độ, giáp, húc, gom | cưỡi con nào, theo dấu con nào |
| Vật phẩm | rương, đầu đàn, Vỏ Sò | sức hero | trang bị hay Lõi; mua hay săn |
| Làng | gỗ, đá, dân | sức giữ đêm, vũ khí, kinh tế | hướng nào sau phần nền |
| Cự thú | trùm vùng | nét đêm, ngày dài, ô nhà | con nào cho đêm nay |
| Đêm | kiểu đêm, công trình | thưởng, hỏng hóc, lời nhắc | vật liệu ít ỏi vào món nào |

Đầy đủ: [GAMEPLAY_DEPTH_BPLUS](b43/GAMEPLAY_DEPTH_BPLUS.md) mục 2 (ngày–đêm), 3 (mục tiêu, bảng 45 ngày), 4 (farm), 5 (21 thú), 6 (vật phẩm), 7 (làng), 8 (cự thú), 9 (tình huống từng vùng).

## 5. Bốn kiểu chơi

| | Thám hiểm | Thợ săn | Xây dựng | Thuần thú |
|---|---|---|---|---|
| Ưu tiên | R, D | A, D | M | D, A |
| Hơn ở | trang bị | Lõi, vũ khí | gỗ, thứ nghẽn | thú |
| Kém ở | Lõi | gỗ | không thú săn | trang bị; 350 vật liệu cho Chuồng 3 |
| Ngày 45: gỗ đá / Lõi / cấp đồ / thú (ESTIMATE) | 4.574 / 95 / 284 / 11 | 4.536 / 110 / 269 / 7 | 4.658 / 101 / 260 / 0 | 4.618 / 104 / 259 / 14 |

Không phải class, đổi lúc nào cũng được. Khác biệt tổng thu chỉ 3% (cộng gỗ đá) tới 16% (Lõi); khác biệt chính ở thú, thứ tự có đồ và cách tiêu. Chi tiết và câu hỏi về người thuần thú: [PLAYER_STRATEGY_PROFILES](b43/PLAYER_STRATEGY_PROFILES.md).

## 6. Mô phỏng 45 ngày (thiết kế, chưa phải kết quả đo)

| Mốc | Câu hỏi của người chơi | Bỏ qua gì | Ngày sau đổi gì | Vì sao chơi tiếp |
|---|---|---|---|---|
| 5 phút đầu, ngày 1 | chặt thêm hay về | không đáng kể | Bàn xong thì có Lao | nhà mọc trên lưng thú |
| 3 | rương hay mạch gỗ | loại kia | cứu Bụp dễ, hoặc nhà vững | lựa chọn đầu tiên có hậu quả |
| 5 | về sớm xây rào trước trùm? | phần đồ cuối ngày | mở Ma Mút, chuồng, tiến hoá | mai có thú để tìm |
| 10 | 2 lượt giáp hay 2 Lõi | thứ kia | Cung lên bậc, hoặc trụ đêm 11 | Thạch Vương ngày 13 |
| 20 | thú hay Lõi; mai là đêm Dơi | thứ kia | 21 có kịp nâng đài không | thú của vùng |
| 30 | đêm Dơi: rương hay gỗ để xây Lò gạch, có về sớm không | thứ kia | sáng 31 thấy nhà mới đỡ được không | cứu Gầm ngày 33 |
| 40 | đánh ngay hay chuẩn bị thêm | một ngày | Rồng, Đất Xanh | trùm lớn, cảnh đổi màu |
| 45 | vật liệu cuối vào đâu, cự thú nào | không còn lý do để dành | thắng là kết truyện | giữ được nhà |
| Sau 45 | còn thiếu con nào, xây gì nốt | – | – | Sổ bộ lạc; đủ hết thì **hết quyết định**, đợi B4.6 |

Bản đủ, có bốn kiểu chơi ở từng mốc: [PLAYER_STRATEGY_PROFILES](b43/PLAYER_STRATEGY_PROFILES.md) mục 5. Ít nhất ba tình huống mỗi vùng: GAMEPLAY_DEPTH mục 9.

## 7. Thay đổi code, data, UI, asset

| Loại | Thứ |
|---|---|
| **Data mới** | `layouts.json` (khung đường, điểm neo), `poi.json` (loại mục tiêu, thưởng, bảng luân phiên, công tắc) |
| **Data sửa** | `nights.json` (7 đêm), `mounts.json` (chuồng, Dê), `turtle.json` (thoại, sự kiện, luật lối, vùng tự do), `shop.json` (hạn rương, lượng gỗ đá, giá cấp thú), `unlocks.json` |
| **Code mới** | `hunt_map.gd`, `hunt_poi.gd` |
| **Code sửa** | `tribe.gd` (lối, thưởng, sở hữu thú, đêm), `turtle_world.gd` (móc nhỏ), `progress.gd` (thú, rương, Ngọc), `save_store.gd` (bảo vệ), `zones.gd`, `mount_perk.gd`, `beast_power.gd` (SHOULD), `turtle_guide.gd`, `turtle_main.gd` (hộp thoại bản lưu, quảng cáo), `enemy.gd` hoặc `night_enemy.gd` (đếm sát thương lều), `services.gd` |
| **UI sửa** | `route_screen.gd` (loại, ô đồ, gỗ đá riêng, đầu lâu), HUD buổi sáng (icon đêm), `kit_screen.gd` (chọn thú, theo dấu, cấp chung), `journey_screen.gd` (Sổ bộ lạc), `shop_screen.gd`, `offer_screen.gd` |
| **UI không thêm** | nút chiến đấu, màn chuyển ngày, dải chữ hướng dẫn, bảng số sau đêm |
| **Asset mới** | 1 vết chân; khoảng 6 icon (mạch gỗ, mạch đá, đầu đàn, đêm Dơi, đêm Phá Rào, sổ), ưu tiên ghép từ icon có sẵn. **0 model mới** |
| **Save** | `rua.tame_v`, `rua.trail`, `rua.tamed`, `rua.today`, `rua.mount_pick`; VERSION vẫn 3 |
| **Đóng băng** | `combat/`, `weapons.json`, `gear.json` |

## 8. Chi phí và rủi ro từng tính năng

S dưới 1 giờ, M 1–3 giờ, L trên 3 giờ (làm và test, ESTIMATE).

| Tính năng | Lựa chọn tạo ra | Phí | Rủi ro | Xếp loại |
|---|---|---|---|---|
| Bảo vệ bản lưu | – | S–M | test cũ dựa vào cách cũ | **MUST BEFORE ALPHA** |
| Lỗi P1, tắt gói giả, Tháp đồng Cụ Rùa | – | S | thấp | **MUST** |
| Dấu chân 14 thú, bù, mốc Lõi | săn con nào | L | bản lưu cũ | **MUST** |
| Cờ chọn tay, cấp thú chung | cưỡi con nào | S | mất chỗ tiêu Vỏ Sò | **MUST** |
| Luân phiên, thưởng theo loại, thẻ | lối nào hôm nay | L | bớt gỗ đá 26–28% cho người đi lối dữ | **MUST** |
| Đầu đàn lớn | Lõi hay đồ | M | nhịp Lõi | **MUST** |
| Hạn rương gỗ, bớt gỗ đá cửa hàng | săn hay mua | S | Vỏ Sò dư cuối game | **MUST** |
| Mũi tên thôi ép thứ tự, chỉ cả bốn ô bị bỏ quên | xây gì | S | người mới ít được dẫn | **MUST** |
| 4 hình đường, tên nơi, chọn đường 41–42 | hành trình | M–L | kẹt đường | **MUST** |
| Đo ngắn đêm | – | S | – | xong ở `.0`, không đạt |
| Sửa cặp đêm trùng; thoại sáng báo đêm | – | S–M | – | **chuyển B4.6** (MD-27) |
| Đêm có tên, icon | xây món nào, về sớm | M | không khác thấy được | **chuyển B4.6** (MD-27) |
| Dạy không chữ, Endgame tối thiểu | – | M | khó dạy | **MUST** |
| Mẻ cuối chuông | tham hay về | M | gây bực | SHOULD BEFORE ALPHA |
| Dê Núi | gom hay nhanh | S | thấp | SHOULD |
| Ba Sừng | cự thú theo đêm | S + đo | yếu con đang được thích | SHOULD, sau đo |
| Sự kiện một lối, Sổ, khung thứ 5, cảnh lưng | nhịp | M | thấp | SHOULD |
| Biến thể vũ khí, nét ngày cự thú, luật farm vùng, thử thách | – | L | trượt Alpha | AFTER ALPHA FEEDBACK |
| Mọi con số thưởng, giá, chuồng 4–5 | – | – | – | B5 BALANCE |
| Ghim ô đồ, "xa/gần", icon cổng mọi đêm | giả | – | – | OPTIONAL / DROP |

Sổ rủi ro 11 dòng: [BPLUS_ECONOMY_AND_RISK](b43/BPLUS_ECONOMY_AND_RISK.md) mục 6.

## 9. Roadmap B4.3.2

```
.0 Nền, bản lưu, đo cửa ─> .1 Lỗi, luật nền ─> .2 Bản đồ ─> .3 Thú ─> .4 Mục tiêu, thưởng ─> .5 Đêm ─> .6 Dạy chơi ─> .7 Endgame ─> .8 Tích hợp ─> B4.4
(.2 và .3 chỉ chạy song song khi đủ điều kiện ở mục 10)
```

| Mốc | Phạm vi | Nghiệm thu chính | Giờ | Rollback |
|---|---|---|---|---|
| **.0 Nền, đo cửa** | bảo vệ bản lưu; khung `hunt_map`, `hunt_poi`; luật sở hữu thú; **mọi móc trong `turtle_world.gd`**; thử cách ly asset; test 45 ngày trên bản đồ hiện tại; mốc hiệu năng; **đo ngắn đêm có tên trên bản chép** | 16 bản mẫu không mất gì; file hỏng còn nguyên, version lạ không vào chơi được; cửa đo có kết luận | 2,5–4 | gỡ commit, khoá mới vô hại |
| **.1 Lỗi, luật nền** | thắng khi lều sập sau trùm; Ngọc; tắt gói, hai chỗ quảng cáo; Tháp đồng; hạn rương, gỗ đá cửa hàng; chọn tay, cấp thú chung | test tái hiện đỏ trước, xanh sau; regression xanh | 1,5–2,5 | mỗi việc một commit |
| **.2 Bản đồ** | 2 khung mới, điểm neo theo loại, tên hai lối, mở 41–42 | mọi điểm tới và về được với 6 cự thú; hai lối khác hình; [tiêu chí hiệu năng](B432_IMPLEMENTATION_REPORT.md#6-đề-xuất-đánh-giá-hiệu-năng-cho-2) | 2–3,5 | tắt khung bằng dữ liệu |
| **.3 Thuần hoá** | dấu chân, cứu, dắt về, bù, mốc Lõi, theo dấu, yêu cầu chuồng mới | bản cũ không mất, không nhân đôi con nào ([ma trận migration](B432_IMPLEMENTATION_REPORT.md#7-tiêu-chí-kiểm-thử-migration-cho-3)); trễ thì mai còn; thưởng đúng một lần; **bot dồn Chuồng 3 qua được Thạch Vương** | 3–5 | tắt `trail`: 14 con tự mở như cũ |
| **.4 Mục tiêu, thưởng** | bảng luân phiên, M/A/R, luật thưởng theo loại, thẻ, việc ngày | bảng 45 ngày đúng; D không bao giờ thành A; không lối nào hơn mọi mặt | 3,5–5,5 | tắt từng loại; luật cũ còn trong git |
| **.5 Đêm** | phần đêm **chuyển B4.6** (MD-27, đo hai lần không đạt); còn đo Ba Sừng (SHOULD, MD-35 chưa duyệt) | `nights.json` không đổi | ít hơn 1–2,5, chưa ước lại | – |
| **.6 Dạy chơi** | thoại, bàn tay, huy hiệu; mũi tên thôi ép; ẩn Nạp tới sau trùm đầu | một người lạ qua vùng 1 không cần giúp | 1–2 | gỡ commit |
| **.7 Endgame** | ngày 46+ không cụt, thưởng đêm có trần; Sổ (SHOULD) | 10 ngày sau 45 không lỗi | 1–1,5 | dữ liệu cũ |
| **.8 Tích hợp** | regression; bot bốn kiểu chơi; đo máy thật | mục 11 | 3–4,5 | quay về mốc gần nhất |

MUST cộng lại **18,5–31**. SHOULD (4–9 giờ) gắn vào mốc có cùng file. Chương trình sau đó không đổi: B4.4 → B4.5 → **ALPHA 1** → FEEDBACK → B4.6 → B5 → B6.

## 10. Phụ thuộc và người giữ file

| Mốc | Cần xong trước | Quyết định phải duyệt | Agent (đề xuất) | File sở hữu |
|---|---|---|---|---|
| .0 | – | 01, 02, 05, 15, 21, 27, 37, 39 | Lead Opus | `save_store.gd`, `data_db.gd`, `tools/ph_test.sh`, `turtle_world.gd`, khung `hunt_*.gd`; tạm giữ `tribe.gd`, `progress.gd`, `turtle_main.gd` |
| .1 | .0 | 14, 17, 26, 30, 31, 38, 40 | **Lead** phần trong `turtle_world.gd` (thắng cuối, Tháp đồng); 1 Sonnet phần còn lại | `progress.gd`, `services.gd`, `shop.json`, `shop_screen.gd`, `offer_screen.gd`, `kit_screen.gd`, `turtle_main.gd` (quảng cáo) |
| .2 | .1 | 06, 07, 08, 09 | Map, Sonnet | `hunt_map.gd`, `layouts.json`, `zones.gd`, `tribe.gd` |
| .3 | .1; móc của .0 | 03, 25, 32 | Gameplay, Sonnet | `hunt_poi.gd`, `poi.json`, `mounts.json`, `mount_perk.gd`, `progress.gd`, `kit_screen.gd`, `turtle_guide.gd`, `bot_rua.gd` |
| .4 | .2, .3 | 04, 10, 11, 28, 29, 33, 36 | Gameplay, Sonnet | `poi.json`, `tribe.gd`, `route_screen.gd`, `zones.gd`, `tasks.gd`, `unlocks.json`, phần `risk` và sự kiện trong `turtle.json` |
| .5 | .4; kết quả cửa đo ở .0 | 35 | 1 Sonnet | `nights.json`, `beast_power.gd`, `enemy.gd`, `turtle_hud.gd`, `route_screen.gd` (icon đêm) |
| .6 | .5 | 18, 34 | UI, Sonnet | `turtle_coach.gd`, `turtle_hud.gd`, `turtle_guide.gd`, `shop_screen.gd`, `offer_screen.gd`, thoại trong `turtle.json` |
| .7 | .6 | 19 | UI, Sonnet | `journey_screen.gd`, phần vùng tự do trong `turtle.json`, `tribe.gd`, `progress.gd` (thưởng đêm) |
| .8 | tất cả | 16, 22, 23 | Lead; một lượt `advanced-reviewer` vì đụng save | `tests/`, tài liệu |

- `turtle_world.gd`, `save_store.gd`, `test_rua.gd`: **chỉ Lead sửa** suốt đợt. Mỗi file trung tâm một người giữ mỗi mốc.
- **Mặc định tuần tự.** `.2` và `.3` không chung file trên giấy nhưng `.3` cần móc trong `turtle_world.gd` và hàm dựng lồng, vết ở `zones.gd` do `.2` giữ. Chỉ song song (tối đa 2 agent) khi `.0` đã đặt sẵn mọi móc, hàm dựng, và cách ly asset đạt (MD-21).
- Interface: phụ lục P5. Thêm `Tribe.plan_day(day)` trả hai loại mục tiêu, gỗ hay đá, ô rương (tính một lần buổi sáng, lưu `rua.today`), `Tribe.night_kind(day)` trả `""`, `bat`, `fence`, `boss`. Hai hàm này Lead viết khung ở `.0`.

## 11. Nghiệm thu và kế hoạch test

**Nghiệm thu B4.3.2:**

1. 46 phần regression cũ xanh; test cũ đổi kỳ vọng đều có lý do ghi lại.
2. Bốn kiểu bot đi từ ngày 1 tới 55, không quảng cáo, không cửa hàng, không thua quá 5 lần liền ở một đêm. Hỏng thì **báo, không tự chỉnh số**.
3. Bản lưu: không mất tiến trình ở mọi ca hỏng, version lạ, quay về bản cũ.
4. Không lối nào hơn lối kia ở mọi loại thưởng trong 45 ngày.
5. Cửa kiểm đêm có tên có kết luận rõ: **đã có, không đạt**; cơ chế xét lại ở B4.5.
6. Máy tầm thấp từ 30 FPS ở đêm 30, 37, 39, 44 (cần máy: MD-23).
7. Một người chưa biết game qua vùng 1 và nói được vì sao chọn lối.
8. Bảy ranh giới "không thành C" còn đúng.

Danh sách test mới, đo ngắn, giới hạn: [BPLUS_ECONOMY_AND_RISK](b43/BPLUS_ECONOMY_AND_RISK.md) mục 8, 9. Không mở lại batch cân bằng dài của B3.2. Bot chứng minh **qua được**, không chứng minh **vui** hay **cân bằng**.

## 12. Quyết định cần duyệt

Dòng nào không ghi khác thì vẫn **PENDING APPROVAL**. ⛔ phải chốt trước khi viết code; còn lại chốt trước mốc dùng tới (mục 10).

### 12.1. Quyết định mới

| ID | Đề xuất | Lý do | Phí | Rủi ro | Phụ thuộc | Trạng thái |
|---|---|---|---|---|---|---|
| **MD-27** ⛔ | Cho phép **đo ngắn** (12 lượt, trên bản chép) ở .0; đạt thì làm đêm có tên: 2 kiểu Dơi và Phá Rào, 7 đêm, icon đêm nay và đêm mai. Dù đạt hay không vẫn bỏ ba cặp đêm trùng và thêm câu thoại sáng | đêm hiện nay quá giống nhau nên báo trước vô nghĩa | M | không khác thấy được, khi đó bỏ | – | **DEFERRED TO B4.5** (đo xong, không đạt). Hoãn toàn bộ, kể cả sửa ba cặp đêm trùng và thoại sáng · **CHỐT 30/12/2026: không đạt, chuyển B4.6** |
| **MD-28** ⛔ | Thay "lối dữ được nhiều hơn" bằng thưởng theo loại | lối dữ đang thắng mọi mặt | L | bớt 26–28% gỗ đá của người đi lối dữ | MD-04 | **ĐÃ DUYỆT 29/12/2026** (master batch) |
| **MD-29** ⛔ | Đầu đàn lớn cho 2 Lõi, thêm ngoài lợn thường; rương lối cho 2 lượt đồ, không Lõi, không gỗ đá; mạch cho thứ kho thiếu ×2,0; hết dấu chân thì thành mạch, **không bao giờ thành đầu đàn** | mỗi nguồn một vai; tổng Lõi từ lối tối đa 16 + 3 | M | nhịp tiến hoá đổi | MD-28 | **ĐÃ DUYỆT 29/12/2026** (master batch). Đầu đàn: đúng 2 Lõi, không trang bị; mạch: loại kia ×0,8; rương: 2 lượt vào ô đã ghi + 20 Vỏ Sò |
| **MD-30** | Mua tối đa 1 rương gỗ mỗi ngày trong game, không đổi giá (thay MD-13) | không giới hạn thì săn đồ vô nghĩa | S | Vỏ Sò dư | – | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`shop.json` `chests.wood.day_max`) |
| **MD-31** | Cấp thú dùng chung, giá nâng gấp ba | đổi con đang mất 450 Vỏ Sò | S | chỗ tiêu Vỏ Sò giảm từ 9.450 xuống 1.350 | MD-17 | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`progress.gd` `mount_lv`) |
| **MD-32** | Dê Núi: +1 món mỗi mỏ khi cưỡi, có trần ngày | lợi thế hiện nay vô tác dụng | S–M | thêm vật liệu | MD-02 | **ĐÃ DUYỆT 29/12/2026** (master batch): giữ +1 món mỗi mỏ, tối đa 10 mỗi ngày, khi cưỡi |
| **MD-33** | Mẻ cuối chuông, lấy từ 24 mỏ nhỏ | chưa có căng thẳng "tham hay về" | M | gây bực | MD-05 | **KHÔNG LÀM trong B4.3.2** (29/12/2026) |
| **MD-34** | Từ vùng 2 mũi tên vàng thôi ép thứ tự xây, chỉ cả ô vừa mở | bốn công trình không bao giờ được chỉ, đá dư không có chỗ dùng | S | người mới ít được dẫn | – | **ĐÃ DUYỆT 29/12/2026** (master batch). Gợi ý theo ngữ cảnh B4.5: riêng ngày vừa nhắc sửa bàn chế tạo, mũi tên chỉ bàn trước nhà hỏng khác; không khoá gì |
| **MD-35** | Ba Sừng bỏng 9% → 5%, **chỉ sau đo ngắn**; Rồng để B5 | một con trội mọi đêm | S + đo | yếu con đang được thích | – | **CHỐT 30/12/2026: giữ 9%**, không chỉnh |
| **MD-36** | Lái buôn, làng hoang chỉ ở một lối; vùng 4 đặt ngày cố định | sự kiện nay đắp cả hai lối nên không phải lựa chọn | S | ít | MD-10 | **CHƯA LÀM**: giữ sự kiện ở cả hai lối (29/12/2026) |
| **MD-37** ⛔ | File lưu hỏng thì chép lại trước; file phiên bản mới hơn thì không cho vào chơi | đang bị ghi đè không báo trước | S–M | test cũ | MD-15 | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`save_store.gd` `locked`, nguồn "newer") |
| **MD-38** ⛔ | Alpha tắt quảng cáo rương miễn phí và nhân đôi đồ dân; giữ ba chỗ chỉ hoàn lại. **Đã chọn 30/12/2026:** ba chỗ cứu nguy một lần mỗi ngày trong game; hai chỗ tạo tài nguyên tiếp tục tắt, khi triển khai thật tính theo ngày UTC | hai chỗ này tạo tài nguyên, lớn hơn khác biệt giữa các kiểu chơi | S | Alpha khác bản phát hành ở hai nút | MD-26 | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`shop.json` `ads`: `chest`, `double` tắt; khi bật tính theo ngày UTC) |
| **MD-39** ⛔ | Trần 40 giờ cho B4.3.2, cắt theo mục 13 | B+ dễ phình | 0 | mất một phần SHOULD | MD-01 | PENDING APPROVAL |
| **MD-40** ⛔ | Cửa hàng bán 10 gỗ, 10 đá mỗi ngày thay vì 40, giá theo tỉ lệ | mua đều là thêm 3.600 vật liệu, xoá nghĩa mọi quyết định vật liệu | S | người mua quen thấy ít đi | MD-28 | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`shop.json` `deal.wood`, `deal.stone`) |

### 12.2. Quyết định cũ, cập nhật theo định hướng của chủ dự án

| ID | Bản B đề xuất | R1 đề xuất | Trạng thái |
|---|---|---|---|
| **MD-01** ⛔ | B | **B+**, có trần giờ và ranh giới | PENDING APPROVAL |
| **MD-02** ⛔ | 7 cốt truyện, 14 săn | giữ; đủ bộ không bao giờ bắt buộc | PENDING APPROVAL |
| MD-03 | chuồng 4–5 hạ còn 3 | **hạ theo bậc:** bậc 1 cần chuồng 1, bậc 2–3 cần 2, từ bậc 4 cần 3 | **ĐÃ DUYỆT 29/12/2026** |
| **MD-04** ⛔ | thú lối an toàn, rương lối dữ | **luân phiên theo bảng**, một mục tiêu mỗi lối | **ĐÃ DUYỆT 29/12/2026** (master batch), bảng ở [B4324_PLAN](B4324_PLAN.md) mục 1 |
| **MD-05** ⛔ | bán ngẫu nhiên, 2 khung mới | giữ; khác cả **hình đường** lẫn **loại thưởng**, có điểm neo từng loại | PENDING APPROVAL |
| MD-06, 07, 08 | hai nơi khác tên; banner và cảnh; vật có việc mới cho phép | giữ (cảnh quanh lưng là SHOULD) | PENDING APPROVAL |
| MD-09 | 41–42 một lối | **mở chọn đường, không sự kiện** | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`layouts.json` `on.open5`, `tribe.gd` `needs_route`) |
| MD-10 | sự kiện từ ngày 10 | giữ, thêm MD-36 | **CHƯA LÀM**: giữ ngày mở sự kiện hiện tại (29/12/2026) |
| MD-11 | rương ghi ô; biến thể ở B4.6 | giữ, thêm **săn có mục tiêu**: Lõi ở đầu đàn, đồ ở rương, thú theo dấu | **ĐÃ DUYỆT 29/12/2026** (master batch): thẻ và rương ghi rõ ô; biến thể để B4.6 |
| MD-12 | viền là bậc | giữ | PENDING APPROVAL |
| MD-13 | rương gỗ giữ nguyên | **thay bằng MD-30** | **THAY BẰNG MD-30** (chủ dự án xác nhận 30/12/2026) |
| **MD-14** ⛔ | sửa 3 lỗi chính, còn lại B5 | giữ, thêm bảo vệ giao dịch Ngọc và Tháp đồng Cụ Rùa (phụ lục P7) | PENDING APPROVAL |
| **MD-15** ⛔ | VERSION 3, chuyển một lần | giữ **có điều kiện**: chép gốc, thử chuyển và quay lại, kèm MD-37 | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`save_store.gd` `VERSION` 3, `tame_v`) |
| MD-16 | sửa hẹp tụt sức mạnh ở B4.5 | giữ việc xem xét **trước Alpha**, chỉ đo ngắn; đụng file đóng băng nên cần cho phép riêng | PENDING APPROVAL |
| **MD-17** ⛔ | so tốc độ, bậc | **lựa chọn tay luôn thắng**; luật tốc độ chỉ dùng khi chưa từng chọn | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (`progress.gd` `ride`, `rua.mount_pick`) |
| MD-18, 19 | dạy không chữ; Endgame tối thiểu | giữ | **ĐÃ DUYỆT 29/12/2026** (master batch): thoại, icon, bàn tay, mũi tên; không bật lại dải chữ; Endgame tối thiểu |
| MD-20 | bỏ gói +9 cấp, Ngọc thiên trang trí | giữ, chốt trước khi bán thật | PENDING APPROVAL |
| **MD-21** ⛔ | thử chép asset | **chép hẳn trên SSD, không symlink**, có tiêu chí đạt; không đạt thì tuần tự | PENDING APPROVAL |
| MD-22, 23 | ngày 2–3 phút; chủ dự án chỉ định máy đo | giữ | PENDING APPROVAL |
| MD-24 | vai thú, nét cự thú, luật vùng sau góp ý | **phần tối thiểu trước Alpha** (Dê, Ba Sừng, Tháp đồng; đêm có tên chuyển B4.6); còn lại sau góp ý | PENDING APPROVAL |
| MD-25 | bù một món trang bị | **thú chở 12/12 và Lõi mốc 4, 8, 12** (chỉ đếm con bắt bằng dấu chân) | **ĐÃ DUYỆT 29/12/2026** |
| **MD-26** ⛔ | tắt gói, giữ quảng cáo giả lập | giữ, thêm MD-38: không cấp tài nguyên đặc biệt | **ĐÃ DUYỆT 30/12/2026**, đã có trong code (gói nạp tắt trong Alpha, `shop.json` `ads`) |

Lý do, chi phí, rủi ro của các quyết định không đổi: phụ lục P6.

## 13. Cắt gì khi vượt ngân sách

Cắt từ trên xuống, dừng khi đủ:

1. Cảnh quanh lưng theo ngày
2. Khung đường thứ 5
3. Sự kiện cố định ngày, sự kiện một lối
4. Chỉnh Ba Sừng
5. Dê Núi
6. Mẻ cuối chuông
7. Sổ bộ lạc

Đêm có tên và icon không nằm trong danh sách này: cửa đo ở `.0` không đạt, đã hoãn tới B4.5. Việc hoãn không phải lý do để cắt thêm hệ thống B+ khác.

**Không cắt:** bảo vệ bản lưu; lỗi P1; tắt gói giả; thuần hoá 14 con; luân phiên và thưởng theo loại; hạn rương gỗ và gỗ đá cửa hàng; mũi tên thôi ép; 4 hình đường; dạy chơi; Endgame không cụt; bot bốn kiểu chơi trọn chiến dịch.

Nếu mốc `.4` xong mà đã quá 25 giờ: bỏ toàn bộ SHOULD còn lại.

## 14. Ước tính thời gian

| | Bản B | B+ MUST | B+ SHOULD | Tổng B+ |
|---|---|---|---|---|
| Giờ | 12–20 | **18,5–31** | 4–9 | **22,5–40**; trượt 30% thì tới khoảng 52 |

**ESTIMATE, độ tin thấp.** Tính là giờ Lead và agent làm cùng chạy test trên máy hiện tại. Cơ sở: B4.1 mất 73 phút, B4.2 27 phút, bốn sửa đổi B3.2 kèm test khoảng 50 phút, B4 cả hệ khoảng 3 giờ 15 phút. Chưa việc nào trước đây cùng loại với bản đồ và dấu chân, nên phần `.2` tới `.4` dễ sai nhất. **Không gồm:** chờ duyệt, người chơi thử, B4.4, B4.5, sửa sau khi bot kẹt.

Không dùng lại con số 12–20 giờ: phần đó chưa có thưởng theo loại, việc đêm, bảo vệ bản lưu và bốn kiểu bot. Reviewer cho rằng `.1` và `.4` ở bản nháp còn thấp; hai mốc này đã được nâng.

---

# Phụ lục: phần còn hiệu lực từ bản B

Giữ để tra cứu khi viết code. Nếu mâu thuẫn với mục 1–14 thì theo mục 1–14. Số mốc đã đổi theo roadmap mới. Bản B nguyên văn: commit `c2605b2`.

## P1. Các nhận định ban đầu: đúng tới đâu

| Nhận định trong đề bài | Kết luận | Căn cứ |
|---|---|---|
| Map lặp quá nhiều | **Đúng ở cấp hình học.** Chỉ có 2 kiểu đường; ngày 6–45 dùng 9 tổ hợp (bố cục, lật), mỗi tổ hợp trung bình 4,4 lần. Trong cùng một vùng thì hai ngày liền không trùng y hệt | FACT, A §3.5 |
| Di cư chưa tạo cảm giác qua vùng đất mới | **Đúng một phần.** Đổi vùng có đổi màu, quái, cự thú. Nhưng trong một vùng, cảnh quanh lưng không đổi và tên nơi chỉ hiện sau khi xuống đất | FACT, A §3.4 |
| Farm đơn điệu, thiếu quyết định | **Đúng.** Dưới đất khoảng một quyết định mỗi ngày (chọn đường); khoảng 34/40 ngày cùng cặp việc "hạ N, gom N" | FACT/ESTIMATE, B §3.5 |
| Vũ khí, trang bị, thú quá dễ nhận | **Đúng với thú** (21/21 con tự đến). **Đúng một phần với trang bị** (đủ 4 ô vào ngày 4–6). Vũ khí có nhịp mở hợp lý (ngày 2, 6, 10, 14, 26) nhưng không phải săn | FACT, C §3.4, D §3.5 |
| Nâng cấp chỉ tăng số | **Đúng một phần.** Mỗi loại vũ khí có nội tại và kỹ năng riêng, mở dần theo bậc; trang bị thì chỉ có chỉ số | FACT, C §3.2 |
| Thiếu mục tiêu các tầng | Ngắn hạn: có nhưng giống nhau. Trung hạn: tốt (trùm, cự thú, công trình). Dài hạn: **thiếu**, không có gì đếm tiến độ sưu tầm | E §7.4 |
| Chưa có Endgame | Sau ngày 45 game **vẫn chạy** (bản đồ tự do, đêm khó thêm trong 10 ngày) nhưng không có mục tiêu mới; đồ mọc còn khoảng một nửa vùng 5 | FACT/ESTIMATE, E §3.8 |
| Tận dụng asset | Không hạng mục nào trước Alpha bắt buộc phải có model mới | F §11 |

## P2. Bản sắc, người chơi

**Beastback: bộ lạc sống trên lưng một con thú khổng lồ đang đi.** Ban ngày nhảy xuống săn, tối trèo lên giữ nhà. Ba thứ làm game khác game sinh tồn hay game thủ thành thông thường:

| Trụ | Nghĩa trong game |
|---|---|
| **Nhà biết đi** | Làng nằm trên lưng cự thú; đổi vùng là đổi cự thú, làng đi theo nguyên vẹn |
| **Chuông về** | Mỗi buổi săn có hạn; đi thêm một chút hay về ngay là căng thẳng chính của ban ngày |
| **Thú là bạn đồng hành** | Cự thú chở làng, thú cưỡi theo mình đi săn; cả hai được cứu và thuần hoá, không mua |

- Chơi một tay, màn dọc, phiên 10–20 phút (4–8 ngày trong game). Tự đánh, chỉ kéo để chạy.
- Cảm giác cần có: *"hôm nay mình đi tìm cái này"*, rồi *"đêm nay nhà mình đứng vững"*.
- Một ngày 2–3 phút. Chiến dịch lượt đầu 2,5–3,5 giờ (HYPOTHESIS; bot chơi thuần khoảng 100 phút).

## P3. Bản đồ và di cư

- **Bán ngẫu nhiên từ mảnh làm sẵn**, không procedural. Giữ kích thước, tổng đồ, máu quái đã đo.
- **Khung đường mới:** 2 khung bắt buộc (*vòng cung*, *bãi giữa*), 2 khung nên có (*hai bờ suối*, *chạc ba*).

| Số bố cục | Tổ hợp với lật | Trung bình mỗi tổ hợp trong 40 ngày |
|---|---|---|
| 5 (hiện nay) | 9 đang dùng | 4,4 lần |
| 7 (thêm 2) | 14 | 2,9 lần |
| 9 (thêm 4) | 18 | 2,2 lần |

- **Trọng tâm đồ** mỗi ngày (gỗ, đá, cân bằng): đổi tỉ lệ 24 mỏ nhỏ, giữ tổng.
- **Tên nơi đến** hiện buổi sáng bằng banner có sẵn. Hai lối ở vùng 2–4 là **hai nơi khác tên** (26 ngày có chọn đường). Bảng gợi ý 45 ngày: A §7.7.
- **Cảnh quanh lưng** đổi theo nơi đến mỗi sáng (nên có). Code hiện chỉ dựng cảnh này khi đổi cự thú hoặc đổi vùng; phải gỡ bản cũ khi dựng bản mới để không rò node.
- Điểm nhấn chỉ dùng thứ đã có hàm dựng (làng hoang, lái buôn, suối, mỏ). *Khe lửa một dải* là code mới, để sau Alpha.
- **Người chơi chọn hướng đi của cự thú** (kế hoạch B4.3 có nêu để xem xét): **không làm trước Alpha.** Cốt truyện là một đường thẳng 5 vùng và mỗi vùng gắn một trùm; rẽ nhánh cần thêm vùng, trùm và cân bằng. Quyền chọn đặt ở hai lối mỗi ngày. Chuyến du hành sau ngày 45 là chỗ hợp để thử.
- Test bắt buộc làm **trước** khi thêm bố cục: 45 ngày × mọi lối × 6 cự thú, mọi điểm phải tới và về được. Hiện chưa có kiểm này cho ngày 15–45.

## P4. Một lần săn thú, dạy chơi, Endgame

**Một lần săn:** sáng thấy icon móng trên thẻ → xuống đất, mũi tên chỉ vết đầu → chạy qua 3 vết → con thú trong lồng, có bầy canh → hạ hết, lồng vỡ → thú chạy theo → tự lên lưng trước khi hết hoàng hôn là có.

- Chỉ làm **một kiểu "Cứu"** trước Alpha. Model thú đã đóng sẵn yên, nên "bị quái bắt" hợp lý hơn "thú hoang". Kiểu "Dụ" và "Đuổi" để sau.
- Về trễ hoặc gục (bị chim cõng về): thú ở lại, mai còn dấu. Không mất vĩnh viễn, không quay may rủi. Luật này **khác** cứu người hiện nay (về trễ vẫn tính là cứu được), nên code phải phân biệt hai đường lên lưng.
- Bắt được rồi tắt app trước sáng: mất lượt đó, dấu vẫn còn, giống mọi đồ khác trong ngày.
- **Chọn con để theo dấu:** tab Thú, chạm con chưa có. Không chọn thì theo con bậc thấp nhất. Đổi con có hiệu lực từ sáng hôm sau.
- Con chưa bắt vẫn còn dấu ở vùng sau và sau ngày 45.

**Dạy chơi.** Bạn đã chốt ngày 25/12/2026 là không hiện dải chữ hướng dẫn, nên đề xuất bật lại câu chữ của E bị loại. Kênh dạy: bàn tay kéo ở lần đầu, mũi tên, icon, huy hiệu ở cột nút, **lời thoại nhân vật** buổi sáng.

| Lúc | Dạy | Bằng |
|---|---|---|
| Ngày 1 | kéo, tự đánh, góp gỗ, chuông | bàn tay, mũi tên, tiếng chuông |
| Ngày 3 | chọn đường | hai thẻ, icon |
| Ngày 6 | cự thú mới, tiến hoá | thoại Bụp, huy hiệu |
| Ngày chọn đường đầu tiên sau khi có Chuồng 1 (bot: ngày 7–12) | dấu chân đầu tiên (Dê Núi hoặc Đà Điểu, bầy canh yếu) | một câu thoại, mũi tên, icon móng |
| Lần đầu đủ điều kiện | lò rèn, đổi cự thú, điểm kỹ năng | một câu thoại mỗi thứ, một lần |

Ẩn "Ưu đãi" và "Nạp" tới khi hạ trùm đầu.

**Endgame.** Khung: **Đất Xanh là nhà, hành trình thành những chuyến đi săn.**

| Đợt | Nội dung |
|---|---|
| **Trước Alpha (tối thiểu)** | Thoại "đã tới nơi, từ nay sống tự do"; đồ mọc ngày 46+ ngang vùng 5; thưởng đêm không tăng mãi; dấu chân các con còn thiếu vẫn hiện; chạy thử ngày 46–55 không lỗi. **Nên có:** Sổ bộ lạc một trang trong màn Bản đồ (thú x/21, vũ khí x/6, công trình x/14, cự thú x/6) |
| **Sau góp ý (B4.6)** | Đêm thử thách có luật riêng (chỉ một cổng, không rào…), mỗi thử thách hợp một cự thú khác để cả 6 con có việc; chuyến du hành về vùng cũ; đầu đàn hiếm; thưởng trang trí |
| **Sau B5** | Hành trình mới, Đêm vô tận. Kịch bản đã hứa nhưng **chưa có code nào** |

## P5. Interface, test cũ, bản lưu

Lead viết khung rỗng ở `.0`, chữ ký đầy đủ ở F §7.2. Các điểm đã chốt trong đề xuất này:

| Interface | Owner | Hợp đồng |
|---|---|---|
| `HuntMap.base(day, route)` | Map | Trả **bố cục gốc** (đường, cụm, mỏ, điểm neo) hoặc `{}` để dùng bố cục cũ. Luật đặt rương, lồng, chia quái, lật và thưởng theo loại (MD-28) **chạy sau** trên bố cục đó. Khác F §7.2, nơi hàm này bọc ngoài và chạy sau |
| `HuntPoi.plan(def, day, route)` | Gameplay | Trả `{}` hoặc một điểm; `route_screen` gọi để xem trước, phải ra đúng như khi xuống đất |
| `HuntPoi` tín hiệu `done(kind, id)` | Gameplay | `Tasks` và Sổ bộ lạc nghe tín hiệu này |
| `HuntPoi.on_board(carried)` | Gameplay | Chỉ nhận thú khi `carried` là false; về trễ và gục đều đi qua đường `carried` |
| `Tribe.mount_cond(id)` | Lead viết ở .0 | Đủ chuồng và cờ: con cốt truyện thì đến ngay, con dấu chân thì có dấu |
| `Tribe.mounts()` | Lead viết ở .0 | **Đổi nghĩa** thành "đang sở hữu". Đã rà nơi gọi: `progress.gd` (4 chỗ), `kit_screen.gd` (2), test (4) |
| `Progress.tame(id)`, `trail_set(id)`, `trail_next()` | Lead viết ở .0 | Nơi duy nhất ghi thú mới |

Dữ liệu mới nằm ở file riêng (`layouts.json`, `poi.json`), có **công tắc riêng cho từng loại**: `trail`, `vein`, `alpha`, `chest`, và từng bố cục.

- File tối thiểu là `{"version": 1}`; thiếu `version` thì game báo dữ liệu hỏng (FACT, `data_db.gd`).
- **Tắt `trail` thì 14 con phải tự mở theo `mount_cond` như trước.** Thiếu luật này thì tắt dấu chân là mất đường lấy 14 con. Phải có test cho trạng thái tắt.

**Test cũ phải đổi kỳ vọng.** Đây là đổi do thiết kế, không phải nới test. Mỗi chỗ ghi lý do trong báo cáo milestone.

| Milestone | Chỗ đã biết trong `test_rua.gd` |
|---|---|
| .1 | `:1051`, `:1052` (tự cưỡi bậc cao, "Mặc tốt nhất"), `:1077` (Dê Núi) |
| .3 | `:1046`–`:1058` (chuồng đủ cấp là có thú, đủ 21 con), `:824` (thẻ "Chuồng thú cấp 5") |
| .4 | `:533`–`:538` (sự kiện từ ngày 18); có thể `:1020` (≥28 mỏ) |
| .6 | `:347`–`:348` (bấm nút Ưu đãi, Nạp) |
| .4 (thêm ở R1) | `:234`–`:236`: tỉ lệ máu 1,35, đồ 1,5 và rương mỗi ngày của lối dữ |

**Bản lưu, chuyển đổi, rollback.**

1. **Không tăng `VERSION`.** FACT: bản cũ gặp version lạ thì coi như save hỏng, tạo save mới rồi ghi đè (`save_store.gd:92-95`). Hạ phiên bản sau khi tăng là mất save.
2. Khoá mới đặt trong `rua` (`tame_v`, `trail`), bản cũ giữ lại được. Mỗi khoá tự kiểm kiểu vì `validate` không kiểm khoá con.
3. Chuyển đổi một lần khi `tame_v` là 0: giữ mọi con đã có trong `s.mounts`, cộng con vừa đủ điều kiện mà chưa sang sáng, tính theo **bảng cấp chuồng cũ đóng băng**. Không dùng bảng chuồng mới, nếu không bản lưu có chuồng 3 sẽ được tặng thêm tới 8 con. **Không ai mất thú.**
4. Trước lần ghi đầu của bản mới, chép save gốc thành `save_rua.pre_b43.json`.
5. **Giới hạn khi quay về code cũ:** code cũ mở thú theo chuồng và cờ. Con chưa bắt sẽ tự hiện nếu đủ chuồng; con đã bắt ở chuồng 3 mà code cũ đòi chuồng 4–5 sẽ **bị ẩn** tới khi nâng chuồng, không bị xoá khỏi save.
6. Thêm ở R1: MD-37 và bảng khoá mới trong [kinh tế, rủi ro](b43/BPLUS_ECONOMY_AND_RISK.md) mục 3.

## P6. Lý do, chi phí của các quyết định không đổi

Đã bỏ các dòng được R1 thay: MD-01, MD-03, MD-04, MD-09, MD-13, MD-17, MD-25.

Chi phí: S dưới 1 giờ, M 1–3 giờ, L trên 3 giờ làm và test (ESTIMATE).

| ID | Lý do | Chi phí | Tác động | Rủi ro | Phụ thuộc |
|---|---|---|---|---|---|
| MD-02 | Dữ liệu đã chia sẵn 7/14; 28 ngày đủ cho 14 con, không đủ cho 20 | L | Thú thành mục tiêu. Chỉ số ban đêm không đổi, nhưng đi tìm thú là bỏ rương ngày đó | Người săn thú yếu đêm; chuyển đổi save | MD-15, 03, 25 |
| MD-05 | Kiểm được bằng test, không cần asset, giữ kinh tế | M–L | Giảm lặp từ 4,4 xuống 2,9 hoặc 2,2 lần | Vẫn là bãi phẳng cùng kích thước | Test 45 ngày |
| MD-06 | Hiện hai lối cùng tên, không biết khác gì | S–M | 26 tên mới | Tràn chữ trên thẻ | MD-05 |
| MD-07 | Tên nơi chỉ hiện sau khi xuống đất | S (banner), M (cảnh) | Thấy mình đang đi | Rò node nếu không gỡ cảnh cũ | – |
| MD-08 | Cần điểm nhấn khác cây và đá | – | Mở đường cho hang hơi, cổng | Dễ trượt thành trang trí | – |
| MD-10 | 17 ngày đầu không có sự kiện nào | S | 5,7 → 7,3 lần; thêm ít đồ | Dạy quá nhiều thứ ở ngày 10–11 | MD-04 |
| MD-11 | Chưa có số đêm sau B3.2 nên chưa kiểm được biến thể | S (a), M (a+) | Săn có đích, không đổi trần | Leader có thể thấy ít vũ khí | MD-16 |
| MD-12 | Đổi nghĩa màu làm rối người đang chơi | 0 | – | – | – |
| MD-14 | Các lỗi chọn sửa ngay làm mất chiến thắng, nhân tiền bán hoặc làm thú vô dụng; số còn lại chỉ tự hại nhịp chơi | S | Không đổi với người chơi trung thực | – | – |
| MD-15 | Tăng số là mất save khi quay lại bản cũ | S | Quay lại an toàn | Khoá con phải tự kiểm kiểu | – |
| MD-16 | Người chơi trả Lõi để yếu đi, leader sẽ gặp ở bậc 6 | S–M | Đụng `weapons.json` đang đóng băng | Lệch số B3.2 | Cho phép mở file |
| MD-18 | Chủ dự án đã chốt | M | – | Khó dạy tiến hoá; kiểm bằng người lạ | MD-02 |
| MD-19 | Alpha chỉ buộc 45 ngày, nhưng không được cụt | S–M | Leader thấy hướng đi tiếp | Endgame còn mỏng | MD-02 |
| MD-20 | Trái tinh thần "không bán sức mạnh" dù chưa ép ai mua | S | Doanh thu đổi cơ cấu | Cần thêm món trang trí | – |
| MD-21 | Godot có thể ghi `.import` vào kho symlink chung (HYPOTHESIS) | S thử | Quyết định có song song được không | Đĩa, thời gian import | – |
| MD-22 | Bot đo 111–146 giây; người chậm hơn | S (tài liệu) | Không kéo dài farm giả | – | – |
| MD-23 | Chưa có số hiệu năng nào được lưu; đêm nặng nhất tới 66 quái chưa từng đo | S nếu có máy | Biết còn bao nhiêu chỗ để thêm nội dung | Không có máy thì tiêu chí FPS không kiểm được | Chủ dự án (ứng viên máy tầm thấp: Redmi Note 8, chờ xác nhận) |
| MD-24 | Đụng kinh tế gỗ và nhiều file trung tâm | L | – | Trượt Alpha | MD-01 |
| MD-26 | Bấm là có Ngọc không giới hạn, trái luật Alpha | S | Leader chơi đúng luật; Ngọc chỉ từ chơi | Tắt cả quảng cáo thì mất lượt cứu, sửa nhà mà bản thật có | – |

## P7. Exploit và lỗi (MD-14)

| Đường lợi dụng hoặc lỗi | Nguồn | Mức | Khi nào sửa |
|---|---|---|---|
| Trùm cuối đã chết, lều sập trong vài giây sau → tính thua, làm lại ba đêm | F, `turtle_world.gd:693` | **P1** | .1 |
| Nhận quà Ngọc rồi mua trang trí giá cao hơn số Ngọc lúc sáng, tắt app: giữ món, nhận lại quà | F E12, `progress.gd:480` | **P1** | .1 |
| Dê Núi vô tác dụng; thú tự đổi sang con chậm hơn (MD-17) | D, `progress.gd:572`, `:582` | **P1** | .1 |
| Mua gói giả: bấm là nhận, không trừ tiền, gói Ngọc không giới hạn (MD-26) | Reviewer, `services.gd:20`, `shop.json` | **P1** | .1 |
| Mở rương rồi tắt app để đổi kết quả (mọi loại rương, lò rèn) | F E1 | P2, **P1 trước khi bán thật** | Trước khi nối thanh toán |
| Tắt app xoá phạt về trễ, gục, thua đêm; bỏ luật làm lại ba đêm | F E13, E14 | P2 | Chấp nhận ở Alpha |
| Ngày trùm: đánh đầu đàn, lên lưng, tắt app, lặp lại lấy Lõi | F E3 | P2 | B5 |
| Không lấy Đá Tim hoặc cố thua đêm vây để nhận thưởng đêm mãi | E, F E9, E10 | P2 | B5 (phần sau ngày 45 sửa ở .7) |
| Đánh lại trùm cộng dồn XP, Vỏ Sò | B4.1 | P3 | B5 |
| Đổi map, đổi sự kiện, nhận trùm hai lần | F | Không có đường | – |

Tất cả là đọc code, **chưa tái hiện** (riêng gói giả là chủ ý của bản thử, code ghi rõ). `.1` phải viết test tái hiện trước khi sửa.

Thêm ở R1: bản lưu hỏng hoặc version lạ bị ghi đè (MD-37, **P1**, .0); Cụ Rùa mất hẳn Tháp đồng (P2, .1); trừ Ngọc và thêm món không cùng lúc trong `settle` là nguyên nhân của dòng nhân Ngọc, sửa bằng cách không ghi riêng món khi ảnh chụp buổi sáng không đủ Ngọc.

## P8. Tồn đọng B3.2, asset, hiệu năng, phạm vi Alpha

B3.2 vẫn **PAUSED / DEFERRED**. Đánh giá ảnh hưởng tới Alpha:

| Vấn đề | Mức | Xử lý |
|---|---|---|
| Tụt sức mạnh 50→51 | P1, cần quyết | MD-16 |
| Tụt 70→71 (Ống thổi −15 đến −29%, Lao −14%); Nỏ bậc 7 | P2 | B5 |
| Lửa của công trình, cự thú yếu hơn vì không còn ăn lực hero | P1 **đo ngắn** | Vài đêm chọn trước ở `.8`, B4.5 |
| Chưa có số đêm nào sau B3.2 | P1 | Như trên. Mọi số đêm trong tài liệu cũ là **trước** B3.2 |
| Vùng 4 dễ kẹt: trong bộ số B4 (trước B3.2) có lượt bot thua hơn 20 đêm | P1 **đo ngắn** | Leader có thể mắc ở đây. `.8` ghi số lần thua, B4.5 chỉnh sơ bộ |
| Tương tác nguồn trạng thái | P3 | Hiệu ứng mới phải truyền đúng nguồn |

**Dùng lại:** 21 model và icon thú, `env_cage`, `env_chest`, `env_obsidian`, `env_quartz`, cụm quái theo vùng, `ev_*.png`, `paw.png`, `map_1..5.png`, shader suối, banner. Danh sách đầy đủ ở mục 10 của từng báo cáo. **Chưa ai xem hình** các model lâu không dùng; phải xem trước khi đặt vào game.

| Asset mới | Cần cho | Mức |
|---|---|---|
| 1 hình vết chân (hoặc dựng bằng mã) | .3 | Cần |
| 1 icon mạch quý, 1 icon sổ | .4, .7 | Nên có |
| Nhạc hoặc tiếng nền theo vùng (nay chỉ một bản ban ngày) | B4.4 | Nên có, ngoài phạm vi B4.3.2 |
| Icon huy hiệu thử thách, skin mới | Sau Alpha | Sau |

FACT: có công cụ đo (`tests/perf_rua.gd`) nhưng không có số nào được lưu, và cảnh đo dừng ở ngày 5. Vì vậy mọi nhận định về hiệu năng là HYPOTHESIS tới khi `.0` có mốc.

Chốt chặn khi thêm nội dung: dưới 700 node vùng săn (mục tiêu hiệu năng, không phải giới hạn kỹ thuật tuyệt đối; **nay đạt**: đỉnh ngày chơi thật 585, xem B432 mục 12); không quá 40 mỏ; không thêm cụm quái (điểm đáng tìm dùng cụm có sẵn); tối đa 1 thú động ngoài thú đang cưỡi; làm nóng model và shader mới trước khi xuống đất.

| Yêu cầu ALPHA 1 | Nay | Đóng ở |
|---|---|---|
| Ngày 1, save mới | Có | Kiểm gói khi build |
| Không đặc quyền, không cấp thêm tài nguyên | **Chưa:** gói nạp giả cho Ngọc miễn phí | .1 (MD-26) |
| Dạy chơi đầy đủ | Thiếu: hệ thống từ ngày 6 không được giới thiệu | .6 |
| Tự farm, săn đồ | Có farm, săn đồ chưa có đích | .3, .4 |
| Thuần hoá thú | **Chưa có** | .3 |
| Tự mở khoá các hệ | Có | – |
| Đủ 45 ngày | Có trong code; **chưa người nào chơi trọn** | .8, B4.5 |
| Không lỗi nặng | 1 lỗi mất chiến thắng cuối, 1 lỗi nhân Ngọc | .1 |
| Cân bằng sơ bộ | Chưa có số đêm sau B3.2 | .8, B4.5 |

**Kết luận:** Alpha khả thi với B+. Đường găng là `.0 → .1 → .3 → .4 → .5 → .8`.

## P9. Agent đã chạy

**Lượt R1 (bản này):**

| Agent | Model | Thời gian | Token | Lượt dùng công cụ |
|---|---|---|---|---|
| G Bản đồ, farm, chọn đường | Sonnet | 5 phút 20 giây | 263.186 | 35 |
| H Thú, cự thú, vật phẩm, làng | Sonnet | 5 phút 21 giây | 292.709 | 40 |
| I Kinh tế, kỹ thuật, phạm vi | Sonnet | 5 phút 20 giây | 310.117 | 33 |
| Phản biện B+ | Opus (`advanced-reviewer`) | 5 phút 37 giây | 367.997 | 64 |
| Tổng hợp, mô hình, viết | Opus (Lead) | không đo riêng | không đo riêng | |

G, H, I chạy song song thật, chỉ đọc một bản chụp. Lead kiểm lại dẫn chứng chính trong code và chạy thêm mô hình. `architect` không dùng. Không agent nào chạy Godot, commit hay push.

**Lượt B4.3.1 (bản B):** sáu agent A–F và một lượt review, số liệu ở commit `c2605b2` mục 13.

## P10. Giới hạn của bản này

- Không có người chơi thử. Mọi nhận định "vui", "nhàm" là phán đoán từ cấu trúc.
- Số từ bot không phải số từ người; mọi số đêm đo trước B3.2.
- Mô hình kinh tế có hệ số chỉnh theo chính log đem so, không phải kiểm độc lập.
- So sánh cự thú, thú là tính trên giấy.
- Lỗi bản lưu và nhân Ngọc mới lần theo code, chưa tái hiện.
- Sửa đổi sau lượt phản biện **chưa được review lại** (giới hạn một lượt Opus).
