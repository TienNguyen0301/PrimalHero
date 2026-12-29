# B+ — Kinh tế, rủi ro, kiểm thử

Ngày 29/12/2026. **PROPOSAL, chờ duyệt.** Mọi số là **ESTIMATE** từ [mô hình](mo_hinh_bplus/) trừ khi ghi khác. Không chạy Godot hay bot ở giai đoạn này.

## 1. Kinh tế: từ luật cũ sang B+

### 1.1. Vì sao phải đổi

| Ngày 45 | Gỗ đá | Vỏ Sò | Lõi | Cấp trang bị |
|---|---|---|---|---|
| Luật cũ, luôn lối dữ | 6.271 | 14.362 | 120 | 272 |
| Luật cũ, luôn an toàn | 4.136 | 13.289 | 93 | 224 |

Lối dữ thắng ở mọi cột. Phương án B đặt thú vào lối an toàn nhưng giữ luật này, nên hết dấu là lối an toàn lại vô nghĩa.

### 1.2. Dưới luật B+ (sau phản biện, gỗ và đá tách riêng)

| Kiểu | Ngày 25: gỗ+đá / Lõi / đồ | Ngày 40 | Ngày 45 | Thú |
|---|---|---|---|---|
| A thám hiểm | 2.176 / 51 / 147 | 4.041 / 88 / 248 | 4.574 / 95 / 284 | 10,8 |
| B thợ săn | 2.154 / 58 / 140 | 4.003 / 103 / 233 | 4.536 / 110 / 269 | 7,2 |
| C xây dựng | 2.228 / 54 / 130 | 4.126 / 94 / 224 | 4.658 / 101 / 260 | 0 |
| D thuần thú | 2.192 / 55 / 136 | 4.057 / 96 / 230 | 4.618 / 104 / 259 | 13,5 |

- Trần không tăng: gỗ đá, Vỏ Sò, Lõi dưới mức lối dữ cũ. Trang bị của A hơn trần cũ 4%, trong sai số.
- Người quen đi lối dữ mất **26–28% gỗ đá**. Đây là thứ phải nhìn kỹ nhất ở B4.5. Mức sàn vẫn trên con bot an toàn đã qua chiến dịch (4.136).
- **Nhạy:** thử hệ số thu 20 / 25 / 35% với mạch ×1,6 / ×1,8 / ×2,0. Một trong chín tổ hợp (20%, ×1,6) có kiểu trội. Bản nháp trước phản biện còn mong manh hơn: phải giả định ngày mạch thu dễ hơn ngày khác thì kiểu xây dựng mới không bị trội. Bản này bỏ giả định đó, đổi lại rương mất phần 12/12 và mạch lên ×2,0.

### 1.3. Giới hạn mô hình

- Hệ số thu 25% chỉnh từ chính log bot nên không phải kiểm độc lập.
- Gỗ và đá mọc sẵn được chia đôi; thực tế lệch theo vùng, và nhu cầu lệch hẳn về gỗ. FACT từ log 3 seed: kho sáng có 0–55 gỗ suốt chiến dịch, còn đá 329–609 ở ngày 36, 601–851 ở ngày 40. Bot không xây Lò rèn, Lò gạch, Tháp đồng nên đá dư hơn người chơi thật.
- Chưa tính trần bao (ngày 14 bao 120 món đầy sau khoảng 70 giây), quái theo tốp, thời gian lần vết, thua đêm, cửa hàng.

### 1.4. Bù cho người săn thú (MD-25)

Một ngày dấu chân dưới luật cũ thiệt khoảng 78 gỗ đá, 1 Lõi, 35 Vỏ Sò, 1 lượt đồ.

| Cách | Bù được | Nhận xét |
|---|---|---|
| Không bù | 0 | vẫn qua được theo log, nhưng cảm giác thiệt còn nguyên |
| Một món trang bị (B) | khoảng 13 Vỏ Sò | **rỗng** |
| Gỗ đá chia lại trong cùng lối | 0 | tổng không đổi nên không phải bù |
| **Thú chở 12/12 và Lõi mốc 4, 8, 12 (B+)** | 24 gỗ đá mỗi con, tổng 3 Lõi | bù đúng thứ khan; tối đa 336 gỗ đá, gần đúng giá Chuồng 3 (350) |

### 1.5. Rương gỗ và hàng gỗ đá trong cửa hàng (MD-30, MD-40)

**Rương gỗ.** Kỳ vọng 0,7×3 + 0,25×5 + 0,05×9 = 3,8 cấp cho 30 Vỏ Sò. Thu vùng 4 khoảng 445 Vỏ Sò mỗi ngày, tương đương 14 rương. Một lối R cho khoảng 3,5 cấp.

- Đề xuất **mua tối đa 1 rương gỗ mỗi ngày trong game**, dùng chung với lượt quảng cáo nếu giữ. Bản nháp đề 3; reviewer chỉ ra 3 rương là 11,4 cấp mỗi ngày, R vẫn vô nghĩa.
- Rủi ro qua chiến dịch thấp: bot chưa bao giờ mua rương mà vẫn qua (FACT, log).

**Gỗ, đá.** FACT: mỗi ngày bán 40 gỗ giá 18 và 40 đá giá 22 Vỏ Sò. Mua đều 45 ngày là 3.600 vật liệu với 1.800 Vỏ Sò, so với tổng thu khoảng 4.600. Để nguyên thì mọi quyết định về vật liệu, kể cả ngày nối đêm, đều giải được bằng 40 Vỏ Sò.

- Đề xuất **10 món mỗi loại mỗi ngày**, giá 5 và 6. Cả chiến dịch tối đa 900 vật liệu. Chỉ đổi `shop.json`.

**Vỏ Sò sẽ dư.** Chỗ tiêu mất đi: thú từ 9.450 xuống 1.350 (tối đa), rương gỗ và gỗ đá có hạn. Còn lại: nâng vũ khí, nâng trang bị trực tiếp, đồ cự thú, ngoại hình. Trong log Vỏ Sò thường dưới 120 mỗi sáng tới ngày 36, rồi dư 1.000–2.000 ở ngày 40, nên HYPOTHESIS là chỉ dư ở cuối game. Theo dõi ở B4.5, chỉnh ở B5.

## 2. Chiến lược thống trị và lựa chọn giả

| Nghi vấn | Kết luận | Xử lý |
|---|---|---|
| Luôn lối dữ | **có thật** ở luật cũ | luật thưởng theo loại |
| Mua rương gỗ thay cho săn | **có thật** từ khoảng ngày 10 | mua 1 rương mỗi ngày |
| Mua gỗ đá thay cho đi săn | **có thật**, bản nháp bỏ sót | 10 món mỗi loại mỗi ngày |
| Giữ chuồng thấp để ngày dấu chân thành ngày đầu đàn | **có thật** ở bản nháp, tới 48 Lõi | D chỉ thành M hoặc R, không bao giờ thành A |
| Gỗ hay đá theo kiểu đêm | **giả**: gỗ luôn thiếu, đá dư | mạch cho thứ kho thiếu; kiểu đêm gắn với công trình |
| Gia cố một cổng | **không tồn tại**: rào chung một thanh máu | bỏ đêm Dồn cổng, thay bằng đêm Phá Rào |
| R khi đồ đang chờ tiến hoá | giả | R thành M |
| Ba Sừng mọi đêm | có thật trên giấy | đo ngắn, rồi mới đổi 9% → 5% |
| Kinh tế trước hết rồi mọi thứ | nền C1–2 bắt buộc; C4–5 là bẫy | nói thẳng, mũi tên không chỉ tới C4–5 |
| Dồn hết vào nhân vật | HYPOTHESIS, có thể trội | bot ba hướng ở B4.5 |
| Ghim để chọn lại phần thưởng | có, nếu tác động ngay | hiệu lực từ sáng hôm sau |
| A chỉ hơn R một thứ | có nếu A cho 1 Lõi | A cho 2 Lõi, R không cho Lõi |
| Báo trước mọi đêm | giả | chỉ 7 đêm có kiểu rõ, đo trước ở `.0` |
| Xa/gần; ghim ô trang bị; vai thú thành nhãn | giả hoặc trang trí | bỏ |
| Sau khi đủ thú, đủ nhà | hết quyết định | chấp nhận ở Alpha, B4.6 |

Hệ cũ mất giá: chuồng cấp 4–5 (thú hạ về cấp 3, còn quà mỗi sáng), chuồng tha đồ, lái buôn bán Lõi 55 Vỏ Sò (hiếm, khoảng 1–2 lần). Để B5.

## 3. Bản lưu (MD-15, MD-37)

### 3.1. Lỗi có sẵn, phải sửa trước Alpha

FACT, đọc code, **chưa tái hiện**: khi file lưu hỏng hoặc có `schema_version` lớn hơn 3, `load_save` trả tiến trình mới (`save_store.gd:39-48`, `:92-95`); màn chơi mở lên rồi tự lưu ngay (`turtle_world.gd:504`); `save()` không đọc được file cũ nên **không chép bản dự phòng** và đổi tên đè lên (`save_store.gd:24-36`). Lần lưu sau đè nốt `.bak`. Người chơi thấy thông báo **sau** khi mất dữ liệu.

| Việc | Cách tối thiểu |
|---|---|
| File có mà không đọc được | chép sang `<tên>.bad-<giờ>` trước, không đè bản đã có, rồi mới dùng `.bak` hoặc tạo mới |
| `schema_version` cao hơn bản game | trạng thái `newer`: **không cho vào chơi**, chỉ hiện hộp thoại có sẵn. Khoá đặt ngay trong `SaveStore.save` để phủ mọi nơi ghi (`commit`, `claim_once`, `settle`, `buy_pack`, app xuống nền, chơi mới). Chỉ khoá ghi mà vẫn cho chơi thì người chơi mất cả buổi |
| Trước lần ghi đầu của B4.3 | chép `save_rua.pre_b43.json`, không đè nếu đã có |

### 3.2. Dữ liệu mới

| Khoá | Kiểu | Quy định |
|---|---|---|
| `rua.tame_v` | số, 0 = chưa chuyển | chuyển đổi chạy đúng một lần |
| `rua.trail` | id thú, hoặc rỗng | con đang theo; đổi có hiệu lực sáng hôm sau |
| `rua.tamed` | danh sách id | con bắt bằng dấu chân; mốc Lõi 4, 8, 12 đếm danh sách này. Con có từ bản lưu cũ **không** vào đây |
| `rua.today` | ngày, hai loại, gỗ hay đá, ô rương | ghi trước khi hiện thẻ |
| `rua.mount_pick` | đúng/sai | đặt trong `rua`: khoá lạ ở tầng ngoài bị `validate` xoá (`save_store.gd:99-107`) |
| `claimed["tame:4"]`… | cơ chế có sẵn | thưởng và mã nhận cùng nằm trong ảnh chụp, mất cùng mất, còn cùng còn |

- **Ô rương ghi trước:** `gear_pick` đang xáo ngẫu nhiên khi các ô bằng nhau (`progress.gd:293-298`). Cần bản chọn ô theo ngày, không gọi số ngẫu nhiên toàn cục. Tới lúc mở mà ô đó đã đầy (vì mua rương trong ngày) thì chọn lại ô còn chỗ; không còn ô nào thì đổi Vỏ Sò như luật cũ.
- Bản cũ gặp các khoá này thì giữ và bỏ qua.
- VERSION **giữ 3** với đủ điều kiện: chỉ thêm khoá, chuyển đổi chạy một lần, không giảm gì của người chơi, mỗi khoá con tự kiểm kiểu, công tắc dữ liệu tắt được từng phần.
- Con thú đã có vẫn còn, tính theo bảng chuồng **cũ đóng băng**. Cấp thú chung lấy cấp cao nhất, **không ghi đè** cấp riêng trong file, nên bỏ tính năng thì cấp cũ còn nguyên.
- Quay về code cũ: giới hạn như Master phụ lục P5.

### 3.3. Exploit

| Đường | Chặn |
|---|---|
| Tắt app đổi mục tiêu, ô rương | bảng là hàm thuần theo ngày; `rua.today` lưu trước khi hiện thẻ; không gọi số ngẫu nhiên toàn cục |
| Xem trước bằng đổi con theo dấu | hiệu lực hôm sau |
| Cày mốc Lõi | `claim_once`, cùng ảnh chụp với danh sách thú |
| Ngày chuẩn bị trùm lặp lại | không đặt mục tiêu ở lượt chuẩn bị |
| Mua ngoại hình bằng Ngọc vừa nhận rồi tắt app | nếu ảnh chụp buổi sáng không đủ Ngọc thì không ghi riêng món đó |
| Mở rương rồi tắt app | có sẵn, sửa trước khi bán thật |
| Không nâng chuồng để lấy thêm đầu đàn | D không bao giờ thành A |
| Góp vật liệu, xây rồi xuống lại nhiều lần | không phải exploit, là quyết định 2.1 |

## 4. Quảng cáo và mua gói trong Alpha (MD-26, MD-38)

| Chỗ | Quyền lợi | Loại | Đề xuất Alpha |
|---|---|---|---|
| Mọi gói mua | Ngọc, gói tân thủ | tạo tài nguyên | **tắt** |
| `lost` | trả đồ rơi khi trễ | hoàn | giữ |
| `mend` | sửa nhà sau đêm thua | hoàn, giá trị lớn | giữ |
| `wait` | hoàng hôn thêm 20 giây | thời gian | giữ, một lần mỗi ngày |
| `chest` | rương gỗ miễn phí | **tạo** khoảng 171 cấp đồ cả chiến dịch | **tắt** tới khi chốt luật phát hành |
| `double` | nhân đôi đồ dân gom | **tạo** khoảng 1.000–2.500 gỗ đá | **tắt** tới khi chốt |

`double` một mình đã lớn hơn chênh lệch giữa bốn kiểu chơi. FACT: "một lần mỗi ngày" đang là **ngày trong game** (`tribe.gd` `ad_ok`), tức cứ 2–3 phút một lần. Chủ dự án cần chọn ngày trong game hay ngày thật. Không bao giờ phát Lõi, Ngọc, vũ khí qua quảng cáo. Test chiến dịch luôn chạy **không quảng cáo**.

## 5. Hiệu năng và kỹ thuật

- Thêm tối đa 1 thú động, 3 vết chân, 1 lồng, vài icon. Đêm Dơi tăng số con không quá 10%: đo FPS đêm 30, 37 (tới 66 con), 39, 44. HYPOTHESIS: không đáng kể.
- Model thú trong lồng nạp trước lúc màn hình tối (`Warm.models`) để không khựng.
- Đếm sát thương vào lều theo loại: một bảng đếm, xoá mỗi đêm, không lưu.
- **Worktree (MD-21):** chép hẳn asset (khoảng 190 MB mỗi bản) lên SSD, **không symlink**. Đạt khi manifest sha256 của kho gốc không đổi sau hai lượt import song song, mỗi worktree có `.godot`, thư mục lưu, log riêng, và kết quả test giống khi chạy một mình. Trượt một điều là làm tuần tự. **Mặc định làm tuần tự.** `.2` và `.3` không chung file trên giấy, nhưng cùng chờ Lead chèn móc vào `turtle_world.gd` và `.3` cần hàm dựng ở `zones.gd` do `.2` giữ; chỉ song song (tối đa 2) khi mọi móc đã có từ `.0` và cách ly asset đạt.

## 6. Sổ rủi ro

| # | Rủi ro | Mức | Dấu hiệu | Cách đỡ |
|---|---|---|---|---|
| 1 | Đêm có tên không khác thấy được | Cao | cửa kiểm ở `.0` trượt | bỏ icon, giữ câu thoại; bảng luân phiên không bị ảnh hưởng |
| 2 | Bớt 26–28% gỗ đá so với lối dữ cũ làm chiến dịch khó hơn | Cao | bot kẹt vùng 4, 5 | một số duy nhất trong `poi.json`; báo chủ dự án |
| 3 | Trượt giờ | Cao | quá đầu cao của mốc 30% | thứ tự cắt ở mục 7 |
| 4 | Bản lưu cũ mất thú, cấp | Rất cao nếu xảy ra | test 16 bản mẫu | chép gốc, công tắc, không giảm gì |
| 5 | R, A không đủ nguy hiểm | Vừa | hero không bao giờ gục | để B4.5, chỉ một tỉ số máu |
| 6 | Người mới quá tải icon | Vừa | người lạ không hiểu thẻ | đêm thường không icon; mỗi thứ một câu thoại |
| 7 | Bốn kiểu quá giống nhau | Vừa | góp ý "đi đường nào cũng vậy" | nới bảng thưởng ở B5 |
| 8 | B+ phình thành C | Vừa | mục 8 vi phạm | dừng và báo |
| 9 | Mọi số đêm có trước B3.2 | Vừa | đêm khó, dễ bất ngờ | đo ngắn ở `.0`, `.8`, B4.5 |
| 10 | Dồn Chuồng 3 sớm rồi thua Thạch Vương | Vừa | bot ngày 6–13 ở `.3` | báo chủ dự án; mũi tên không chỉ Chuồng 3 trước ngày 13 |
| 11 | Vỏ Sò dư cuối game | Vừa | ví trên 2.000 trước ngày 40 | B5 |

## 7. Giờ làm và thứ tự cắt

ESTIMATE, **độ tin thấp**. Cơ sở: B4.1 mất 73 phút, B4.2 27 phút, bốn sửa B3.2 kèm test khoảng 50 phút; B4 (nhiều hệ, có mô phỏng) khoảng 3 giờ 15. Không gồm chờ duyệt, người chơi thử, B4.4, B4.5.

| | Giờ |
|---|---|
| MUST (gồm test, tích hợp) | **18,5–31** |
| SHOULD | 4–9 |
| Cả hai | **22,5–40** |
| Nếu trượt thêm 30% | tới khoảng 52 |

**Trần đề nghị: 40 giờ.** Chạm trần thì cắt theo thứ tự, không xin thêm: cảnh quanh lưng → khung đường thứ 5 → sự kiện cố định ngày → Ba Sừng → Dê Núi → mẻ cuối chuông → Sổ bộ lạc. **Không cắt:** bảo vệ bản lưu, lỗi P1, thuần hoá, luân phiên và luật thưởng, hạn rương gỗ và hàng gỗ đá, mũi tên thôi ép, test chơi trọn.

## 8. Ranh giới B+ không thành C, kiểm được

1. Không thêm khoá ví, `schema_version` vẫn 3.
2. `git diff` rỗng ở `combat/`, `weapons.json`, `gear.json` (trừ MD-16 nếu duyệt).
3. Không model mới ngoài vết chân; không màn mới ngoài Sổ bộ lạc; không nút chiến đấu.
4. Mỗi lối mỗi ngày tối đa một mục tiêu.
5. Buổi sáng tối đa hai quyết định bắt buộc xem (lối, đêm); còn lại là tuỳ ý.
6. `nights.json` chỉ đổi 7 đêm (17, 21, 23, 27, 30, 32, 37), tổng máu lệch không quá 3%.
7. Không kho đồ, độ hiếm, dòng phụ, bộ trang bị, seed riêng mỗi bản lưu.

## 9. Kế hoạch test

| Test | Kiểm |
|---|---|
| `test_b43_save` | 16 bản mẫu; file hỏng cả hai; version 4 thì không vào chơi được; khởi động rồi lưu hai lần mà file gốc còn; khoá sai kiểu |
| `test_b43_rot` | bảng 45 ngày đúng mục 3.3; ngày 3–39 không lặp quá 2; ngày cấm; dự phòng khi đủ thú, thiếu chuồng, đủ ô, **không ca nào D thành A**; mạch đúng loại kho thiếu; tải lại không đổi |
| `test_b43_map` | mọi điểm neo × lối × 6 cự thú tới và về được; hai lối khác hình |
| `test_b43_tame` | cứu, về trễ, gục, tắt app; bù 12/12 và mốc Lõi đúng một lần; chọn tay không bị thay; cấp chung |
| `test_b43_reward` | tổng gỗ, đá, Lõi, đồ từng loại lối đúng bảng; không lối nào hơn mọi mặt |
| `test_b43_night` | 7 đêm có tên đúng luật nhận diện; đúng 7 đêm bị sửa, 38 đêm nguyên; không cặp đêm nào trùng hệt; đếm sát thương theo loại, gồm khỉ ném đá |
| `test_b43_exploit` | nhân Ngọc; thắng khi lều sập sau trùm; gói bị tắt; hạn rương gỗ, gỗ đá cửa hàng |
| `test_b43_campaign` | bốn kiểu bot từ ngày 1 tới 55, không quảng cáo, không cửa hàng |
| Lượt bot ngắn ở `.3` | ngày 6–13, dồn Chuồng 3 trước, 3 seed |
| Cũ phải sửa kỳ vọng | `test_rua.gd:234-236` (tỉ lệ lối dữ, rương mọi ngày) và danh sách ở Master phụ lục P5, ghi lý do từng chỗ |
