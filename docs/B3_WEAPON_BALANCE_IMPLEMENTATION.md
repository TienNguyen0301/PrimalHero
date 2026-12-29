# B3.2: chỉnh 6 vũ khí

**Trạng thái: PAUSED / DEFERRED, không phải COMPLETED.** Ngày 29/12/2026 chủ dự án dừng phép đo tổng hợp để chuyển sang hoàn thiện gameplay. Năm sửa đổi D1, D2, D3, D4, D8 đã có trong code và qua regression. **Phần kiểm chứng cân bằng kết hợp chưa làm xong**, chuyển vào backlog B5 (mục 6).

Baseline: B3.1 `789d5e1`. Phân tích gốc: [B3_WEAPON_BALANCE_ANALYSIS.md](B3_WEAPON_BALANCE_ANALYSIS.md).

## 1. Đã sửa

| Mục | Commit | Nội dung | Test B3.2 trước → sau |
|---|---|---|---|
| D2 | `abce476` | Chỉ phát ném gốc tăng bộ đếm; hồn thú và choáng không kích hoạt ở lần nảy; viên ngọc yếu dần ×0,65 theo lần nảy | hỏng 19/44 → 0 |
| D3, D4 | `b94c88f` | Bậc 7 giữ bán kính nổ của bậc 6 (cả 6 loại); Ná, Cung bậc 5 giữ giật lan 2 con. Sửa cả `tools/vu_khi.py` và `weapons.json` | hỏng 16/32 → 0 |
| D1 | `524ce5a` | Cháy, độc nhận đúng hệ số sát thương của vũ khí gây ra; mỗi nguồn giữ lực riêng | hỏng 22/44 → 0 |
| D8 | `094f660` | Mô tả bàn chế tạo cấp 2–5 ghi Ná, Cung, Nỏ nảy thêm 1–4 con | hỏng 4/17 → 0 |
| – | `829e8fe` | Kết quả regression; đặt bia thưa ra trong test nảy của Nỏ | |

File gameplay đổi: `scripts/combat/` `projectile.gd`, `status_set.gd`, `health.gd`, `cloud.gd`, `skill_fx.gd`; `scripts/turtle/` `turtle_world.gd`, `mount_perk.gd`; `data/weapons.json`, `data/buildings.json` (chỉ chữ mô tả). Không đổi sát thương gốc, tốc độ đánh, giá, boss, sức công trình, tỉ lệ rơi.

### D1: cách làm

`StatusSet` trước đây dùng chung một biến `power` cho mọi trạng thái và mọi nguồn. Nay mỗi trạng thái nhớ lực và thời gian còn lại của từng nguồn; mỗi nhịp lấy nguồn mạnh nhất còn hiệu lực, **không cộng dồn**. Nguồn mạnh hết thì trở về nguồn yếu.

| Nguồn | Lực ngấm |
|---|---|
| Đòn vũ khí, đám cháy bậc 6, độc lây của Ống thổi | hệ số sát thương của vũ khí đó |
| Kỹ năng và khói của kỹ năng | như đòn thường của vũ khí đó, không nhân cấp kỹ năng (tự chọn) |
| Thú cưỡi | theo thú |
| Tháp đồng, chòi canh, cự thú | 1 |

**Lỗi cũ lộ ra và đã hết:** tháp đồng, đạn lửa chòi canh, cự thú từng ăn theo lực vũ khí của hero (cháy 44 thay vì 5 mỗi nhịp khi hero cầm Lao bậc 8). Hệ quả: lửa của các nguồn này nay yếu hơn trước khi hero mạnh. **Chưa đo tác động lên đêm.**

## 2. Regression

46 phần, **2.141 test, 0 hỏng** (B1, B2, B4, B4.1, B4.2, B3.2, thế giới, cự thú, 16 save mẫu); B3.1 là 2.004. `tools/test_sinh.py` 26/26. Không sửa test cũ. Lượt đầy đủ hỏng 1 test mới của B3.2 (bia đứng sát nên Nỏ bậc 7 nổ trúng hết, không còn con để nảy); sửa chỗ đặt bia, giữ kỳ vọng, chạy lại riêng phần đó. Kết quả: `docs/do_can_bang/b32/regression/ket_qua.txt`; log đỏ, xanh: `docs/do_can_bang/b32/test/`.

## 3. Số đo đã có

Sân đo, 1 seed, 20 giây. DPS.

**D3, D4 đúng lúc tiến hoá** (`cap_d34.txt`, "trước" đã có D2, chưa có D1), không bàn, nhóm 20:

| | cấp 40 | 41 trước → sau | cấp 60 | 61 trước → sau |
|---|---|---|---|---|
| Ná | 319 | 142 → 325 | 740 | 317 → 718 |
| Lao | 1.361 | 1.485 | 3.543 | 2.403 → 3.303 |
| Cung | 339 | 211 → 370 | 782 | 396 → 756 |
| Boomerang | 842 | 938 | 2.268 | 1.536 → 2.127 |
| Ống thổi | 755 | 721 | 2.231 | 1.169 → 2.148 |
| Nỏ | 665 | 592 | 1.727 | 994 → 1.671 |

Một mục tiêu và boss: D3/D4 làm lệch không quá 2%.

**D1** (trước = đủ D2, D3, D4), bàn cấp 5:

| | 1 mục tiêu | boss giáp 60 | nhóm 20 |
|---|---|---|---|
| Ống thổi cấp 45 | 176 → 255 | 134 → 214 | 1.208 → 1.767 |
| Ống thổi cấp 75 | 455 → 597 | 351 → 494 | 3.958 → 4.956 |
| Ná cấp 45 | 329 → 350 | 215 → 236 | 1.940 → 2.250 |

Không có buff thì D1 không đổi số nào. Boss, bàn 5, cấp 75: Ống thổi 494, các loại khác 534–653, tức không vượt trội.

**D2**, bậc 8, bàn 5, nhóm 20 (B3.1 → có D2, D3, D4): Ná 20.695 → 5.433, Cung 16.913 → 5.706, Nỏ 20.224 → 9.151; Lao 10.443. Không còn nhân hồn thú.

**Ba món cùng trang bị**, bậc 5, B3.1 → đủ B3.2 (3 seed, `ba_mon.jsonl`): một mục tiêu lệch 0–3%. Nhóm 20: bộ Ná + Lao + Cung +20–22%, Cung + Nỏ + Lao +10%, Nỏ + Ná + Lao +7–8%, ba bộ còn lại 0–3%.

## 4. Tác dụng phụ đã thấy, chưa xử lý

1. **Bậc thang mới 50→51:** Ná, Cung giảm 29–44% khi vây 50 con, khoảng 10% ở nhóm 5 không bàn (bậc 6 không có giật lan).
2. **Bậc thang mới 70→71:** Ống thổi giảm 15–29% khi đông quái, Lao giảm 14% khi vây 50 (bậc 8 về bán kính gốc).
3. **Có từ trước, chưa thuộc phạm vi:** Nỏ 40→41 giảm 11–23% ở vài bài đông quái.
4. **Nỏ bậc 7, bàn 5, nhóm 5: giảm khoảng 7%.** Nổ rộng hơn trúng hết nên không còn con để nảy.
5. Nỏ cấp 35, bàn 5, vây 50 bằng 1,53 lần Lao, sát mốc 1,5 (mốc B3.1 đặt cho nhóm 20). Không do B3.2.

## 5. Chưa đo

- **Đêm sau B3.2: chưa có số nào.** Tỉ lệ thắng, máu lều, giây hạ boss trước/sau đều chưa biết. Không được dùng B3.2 để kết luận đêm dễ hơn hay khó hơn.
- Sân đo đầy đủ 3 seed với cả D1–D8; kỹ năng cấp 1 và 5 sau D1.
- Bậc 6, 7 với bàn 5, 3 seed: chỉ còn phần dở của Ống thổi và Nỏ (31 lượt, `ban67_sau_do_dang.jsonl`); bốn loại kia đã chạy nhưng mất khi dừng vì script chỉ ghi file ở cuối.
- Đo bù đêm khó để tách nhiễu.

**Hạn chế chung:** bản lưu là bản dựng; đêm mô phỏng có nhiễu dù cùng seed; bot chưa phản ánh việc đổi vũ khí; ngân sách Vỏ Sò chưa chứng minh đủ Lõi Thú; chưa thử trên điện thoại. **Regression đạt không có nghĩa game đã cân bằng.**

## 6. Backlog chuyển sang B5

1. Đo tổng hợp: `san`, `dem` (990 đêm), bậc 6–7 với bàn 5, đêm bù seed 4–6. Khoảng 2,5 giờ với 2 Godot. Script sẵn: `tools/do_vu_khi.py`, `docs/do_can_bang/b32/script/` (`dem_them.py`, `so_sanh.py`). Nên ghi kết quả từng phần, đừng đợi cuối.
2. Quyết định các bậc thang ở mục 4.
3. Tác động của việc lửa tháp, chòi, cự thú không còn ăn theo hero.
4. Mục chưa duyệt từ B3.1: D5 (Boomerang), D6 (công thức lực chiến), D7 (ưu tiên ô chính), D9 (hero hợp Ống thổi). D3 làm lực chiến và "Mặc tốt nhất" ở bậc 7 tăng nhẹ vì công thức có tính bán kính.
5. Mô tả bậc 5 và bậc 7 trong game chưa nói phần giữ lại (chưa được duyệt đổi chữ).
