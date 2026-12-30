# B4.5 — Kế hoạch: cân bằng sơ bộ, kiểm hoàn thành chiến dịch

Agent E (Planning), 30/12/2026. **Được phép chuẩn bị và đo song song với B4.4 từ ngày 30/12/2026, trong cây riêng.** Số chỉ được **chốt trên baseline B4.4 cuối**; chưa thông số mới nào được vào source chính. Kế hoạch đọc trên cây `w` (`a01ac32`). Nhãn: **FACT** · **ESTIMATE** · **HYPOTHESIS** · **TỰ THÊM**. Đường dẫn source tính từ `game/`. **Tài liệu này không chốt số cân bằng nào**: số ghi dưới đây là số đã đo hoặc số đã được đề xuất trước đó, chờ duyệt.

**Kết quả đo 30/12/2026** (source B4.4 cuối, chưa áp số nào): [báo cáo chung](B44_B45_BAO_CAO.md) · [kinh tế](B45_KINH_TE.md) · [chiến đấu](B45_CHIEN_DAU.md)

| Gói | Trạng thái |
|---|---|
| C0 | Đo xong. Bot 11/12, **cổng 12/12 chưa đạt** (C seed 23, trùm ngày 25). Đợt xác nhận 31/12: xem [báo cáo cuối](B45_BAO_CAO_CUOI.md) |
| C2 | Xong: không đêm thường nào đổi rõ, không sửa trước Alpha |
| C3, C4 | Đo xác nhận xong, **chưa phương án nào đạt**. Từ giữa trận P1b không giảm kẹt. Chơi từ ngày 1, kiểu C sập ở cả hai luật khi bàn chế tạo còn cấp 1–2 lúc vào vùng 4. Khuyến nghị giữ 0,25 và đo tiếp từ ngày 1. Gợi ý theo ngữ cảnh đã vào source |
| C7 (MD-27) | **Đóng**: không đạt, chủ dự án chốt chuyển B4.6 (30/12/2026) |
| C8 | Ba Sừng: chốt giữ 9%. Tiến hoá vũ khí: hoãn B5. Đầu đàn ×2: đã đo trong ngày chơi thật, [đủ bốn cửa](do_can_bang/b45/dau_dan/DAU_DAN_X2.md), chờ duyệt |
| C5 | Chưa làm, cần người chơi |

Bảng và số bên dưới là kế hoạch lập trước khi đo.

Mục tiêu (Alpha mục 3): chơi hết chiến dịch 45 ngày theo tiến trình tự nhiên, không rào cản bất hợp lý. Chưa cần cân bằng chuyên sâu (B5).

## 1. Đầu vào (FACT)

| Vấn đề | Số đã có | Dẫn chứng |
|---|---|---|
| Bot bốn kiểu × ba seed, ngày 1–55, bật đủ công tắc | lượt cuối (`f48829b`): **11/12** tới ngày 55, một lượt (C seed 11) thua 6 lần liền ở trùm ngày 40. Lượt trước (`5b4deab`): 12/12 | report 16.6, 15.8 |
| Vòng xoáy có cả **trước** ngày 45 | C seed 11 thua ngày 34–40, B seed 11 thua ngày 37–40 | report 16.6 |
| Vòng xoáy sau ngày 45 | 35/120 đêm thua, có lượt 6 ngày liền; đối chứng bật 20/40, tắt 24/40 | report 15.8 |
| Số đêm sau B3.2 | chưa có phép đo tổng hợp; 16 bản lưu mẫu dựng bằng code cũ | GAME_PROGRESSION mục 17, 11.1 |
| Vùng 4 kẹt | bot `lo` (ngày nào cũng trễ) có chuỗi thua 121, **trước** B3.2 và trước B4.3 | `b43/ECONOMY_AND_PROGRESSION_ANALYSIS.md:113`; `tests/bot_rua.gd:4` |
| Tụt sức 50→51 | Ná, Cung giảm 29–44% khi bị vây 50 con; ~10% nhóm 5 không bàn | `B3_WEAPON_BALANCE_IMPLEMENTATION.md:69` |
| Tụt 70→71 | Ống thổi −15 đến −29%, Lao −14% | cùng file `:70` |
| Đầu đàn lớn yếu | hero bất tử hạ trong 1–10 giây; `goal.A.hp` chưa ghi (= 1.0) | report 15.12; `turtle/hunt_poi.gd:174-178`, `data/poi.json` `goal.A` |
| Đêm có tên | **không đạt**: đêm 21 Dơi lệch 0, đêm 23 Phá Rào lệch 5,7 (cần 10) | report 1.4 (dòng 46-56); `do_can_bang/b432/dem_co_ten/` |
| Thời gian chạy | một lượt 55 ngày 12–20 phút máy, 12 lượt cộng khoảng 3 giờ máy | `do_can_bang/b432/thu_b4/bot_bang.md` |

## 2. Phạm vi

- **MUST:** C0 thước đo; C1 đủ 45 ngày không kẹt; C2 đêm sau B3.2 (gồm lửa công trình, cự thú yếu đi); C3 vùng 4; C4 Endgame vòng xoáy; C5 người thật chơi trọn 45 ngày (Alpha 5.5); C6 chốt các MD còn treo.
- **SHOULD (cần duyệt riêng):** MD-27, MD-16, đầu đàn, MD-35.
- **Không làm:** chiến dịch đo hàng nghìn lượt, cân giá toàn bộ (B5); biến thể, thử thách (B4.6); tăng máu trùm hoặc đầu đàn khi chưa duyệt; mở lại toàn bộ B3.2.

## 3. Từng vấn đề

### 3.1. MD-27: đêm có tên

**Vì sao lần trước không đạt (FACT + HYPOTHESIS).**
- FACT: chỉ thử phân bổ rào (270 vật liệu) so chòi (275), 3 seed, chỉ số lều thấp nhất. Đêm 21 hai nhánh cùng 74,3; đêm 23 rào 100, chòi 94,3. Đã hạ cấp rào và chòi so với bản bot để có chỗ cho hai nhánh.
- HYPOTHESIS: đêm Phá Rào quá dễ nên bão hoà ở 100; Dơi chiếm 50% nhưng chòi và hero vẫn xử lý được phần còn lại, nên rào "vô dụng với dơi" không biến thành máu lều; hero là nguồn sát thương chính che mất khác biệt công trình.

**Cơ chế khắc chế đang có thật trong code (FACT)** — nguyên liệu để làm khác biệt mà không chỉ tăng giảm máu:

| Đối tượng | Cơ chế | Dẫn chứng |
|---|---|---|
| Dơi (`fly`) | không va vật cản, bay qua rào, đánh thẳng lều | `turtle/night_enemy.gd:17,28,70`; `data/enemies.json` `cave_bat` |
| Giáp quái | sát thương × 100/(100+giáp); bọ bazan 70, bọ pha lê 45 | `combat/combat_math.gd:7-8`; `data/enemies.json` |
| Ma Mút | rùng mình khi ≥2 con đang leo: rơi, mất 22% | `turtle/beast_power.gd:36-41` |
| Tê Tê | đóng băng cổng đông nhất, 10% | `beast_power.gd:43-52` |
| Ba Sừng | bỏng liên tục quái đang leo, 9% mỗi 0,5 giây | `beast_power.gd:30,54-57` |
| Rồng | giật ba con đang leo, 45% | `beast_power.gd:59-65` |
| Hươu | vá rào, lều; dựng lại rào một lần | `beast_power.gd:67-75` |
| Trần sát thương % máu | 35% trong 10 giây | `beast_power.gd:11`; GAME_PROGRESSION 11.1 |
| Đồ cự thú | chân gai đâm khi leo tới, mạnh hơn 1,35 lần lên quái đang đóng băng; vỏ gai phản đòn; vỏ giáp làm chậm leo | `turtle/turtle_arms.gd` `climbed`, `_thorn`, `climb_k` |
| Vũ khí | loại đạn, bán kính, nguyên tố (lửa, dầu), choáng | `data/weapons.json` `fam` |

Chưa thấy khắc chế riêng **vũ khí ↔ loại quái** (ví dụ thưởng sát thương lên quái bay). Thêm cơ chế đó là đụng combat: cần duyệt riêng.

**Cửa đo đạt/không đạt** (đề xuất, giữ thước cũ; thay đổi cửa phải duyệt trước khi đo):
1. Trên bản chép, mỗi đêm có tên 2 cách chuẩn bị cùng lượng vật liệu (±2%), 3 seed (nên 5: **TỰ THÊM**).
2. Đạt khi lệch trung bình **≥10 điểm % lều thấp nhất** theo đúng chiều dự đoán, ở cả đêm Dơi và Phá Rào, và ≥2/3 seed cùng chiều.
3. Không bão hoà: nhánh kém không được cùng 100% với nhánh tốt.
4. Không biến thành rào cản: nhánh kém vẫn giữ lều (>0%) với bản lưu chuẩn.
5. Không đạt sau **một** vòng thì chuyển B4.6 (đã quyết, report mục 5).

### 3.2. Endgame sau ngày 45: vòng xoáy thua

Nguyên nhân đọc từ nhật ký (report 15.8): thua → làng hỏng → tiền sửa ăn hết gỗ đá → lực tụt (vd 15.040 → 8.336) → thua tiếp. Ngày 46+ đêm dựng từ `nights.after`, số quái tăng tối đa 10 ngày (`turtle/tribe.gd:258`).

**Số đo và so phương án: [ENDGAME_VONG_XOAY](ENDGAME_VONG_XOAY.md)** (Agent C đo, Lead kiểm lại số thô). FACT:
- Sửa hết làng tốn 1,6–3,3 ngày thu nhập gỗ đá. P0 thua 15% số đêm khi làng lành, 75% khi còn nhà hỏng (tương quan).
- Riêng bàn chế tạo sửa chỉ 28 gỗ, nhưng khi hỏng làm mất 37–43% lực.
- P0 thắng 66% (16 lượt), chuỗi thua dài nhất 8. Cả tám phương án giảm gánh nặng thắng 71–84%.
- **Chưa chọn được phương án:** P2nửa (hỏng một nửa) dẫn đầu ở seed 1–2 nhưng không lặp lại rõ ở seed 3–4 (76% so với 69%, p = 0,31).

Gói C4 vì vậy có hai bước: đo xác nhận P0, P2nửa, P3, P4b với seed mới, ít nhất 20 lượt mỗi phương án, tiêu chí chốt trước; rồi mới sửa source khi chủ dự án chọn. Ràng buộc: không tăng máu đầu đàn lớn, không đổi lịch đêm hay combat.

### 3.3. Vùng 4 dễ kẹt, người chơi yếu

Đo lại trên source hiện tại bằng `bot_rua` `who=lo` và `who=nhat` ngày 26–40, công tắc bật và tắt, 3 seed. Đạt: không quá 5 lần thua liền tại một đêm (ngưỡng Master 11.2). Nếu kẹt: đề xuất chỉ cách gỡ trước (thoại, mũi tên), rồi mới tới số (`data/nights.json` `hard.land."4"`, hiện `[1.4, 1.35]`).

**Bổ sung từ lượt bot 30/12/2026 (FACT):** kiểu xây dựng (C) kẹt ở trùm vùng 4. Kho chỉ cấp 1 nên bao nhỏ, đá gần như bằng 0 suốt vùng 4, còn hơn 4.000 Vỏ Sò không tiêu được, trang bị dừng ở tổng cấp 40. Thua ngày 34 rồi không sửa kịp làng tới ngày 40. Khi đo C3 phải có cả kiểu này, không chỉ `lo` và `nhat`. HYPOTHESIS: giảm gánh nặng sửa chữa (3.2) gỡ được phần lớn; đo chung với C4.

### 3.4. MD-16 tụt sức mạnh

Ảnh hưởng người chơi trả Lõi để yếu đi ở bậc 6 (50→51). Cần mở `data/weapons.json` (đang đóng băng). Phương án: (a) sửa hẹp để bậc mới không mất hiệu ứng diện của bậc trước; (b) chỉ ghi rõ trên thẻ tiến hoá; (c) để B5. Sửa qua `tools/vu_khi.py`, không sửa tay json.

### 3.5. Đầu đàn lớn

Đề xuất đã có: `goal.A.hp: 2.0` (một khoá dữ liệu, code đã đọc). Đề bài batch hiện tại cấm tăng máu đầu đàn: **chưa áp dụng**. Ở B4.5 nếu duyệt thì đo thời gian hạ bằng hero chuẩn và kiểm lại trần quái, Lõi.

### 3.6. MD còn treo

| MD | Nội dung | Trạng thái trong Master | Thực tế source | Xử lý ở B4.5 |
|---|---|---|---|---|
| 33 | Mẻ cuối chuông | không làm trong B4.3.2 | chưa có | hỏi lại sau Alpha; khuyến nghị B4.6 |
| 35 | Ba Sừng bỏng 9→5% | không làm trong B4.3.2 | vẫn 9% (`beast_power.gd:56`) | đo ngắn đêm vùng 4, rồi quyết |
| 10, 36 | sự kiện từ ngày 10; lái buôn một lối | chưa làm | giữ nguyên | khuyến nghị B4.6 (không ảnh hưởng hoàn thành) |
| 27 | đêm có tên | hoãn B4.5 | lịch đêm nguyên | 3.1 |
| 16 | tụt sức | PENDING | chưa sửa | 3.4 |
| 24 | vai thú, nét cự thú | PENDING | một phần | sau góp ý |
| 20 | gói +9 cấp | PENDING | gói tắt | trước khi bán thật |
| 17, 26, 30, 31, 38, 40, 37 | luật thú, cửa hàng, quảng cáo, bản lưu | **ĐÃ DUYỆT 30/12/2026** | **đã có trong code** (`progress.gd:589,638`; `shop.json` `sell`, `day_max`, `cost.mount`, `ads`, `deal`; `turtle_boot.gd:9`) | xong; số kinh tế là thông số thử nghiệm Alpha |
| 09 | mở chọn đường 41–42 | **ĐÃ DUYỆT 30/12/2026** | đã bật (`data/layouts.json` `on.open5`, `tribe.gd:68`) | xong |

## 4. Gói việc

Tối đa hai luồng sửa source. **L1** (Lead) giữ `save_store.gd`, `turtle_world.gd`, `progress.gd`, `tribe.gd`, `test_rua.gd`. **L2** (Balance) giữ `data/nights.json`, `data/poi.json`, `beast_power.gd`, `turtle_arms.gd`, `data/turtle.json`; `weapons.json` chỉ qua `tools/vu_khi.py` khi D4 được duyệt.

| Mã | Mục tiêu | File sở hữu | Luồng | Phụ thuộc | Giờ (ESTIMATE) | Rủi ro |
|---|---|---|---|---|---|---|
| C0 | Đóng băng baseline, đo lại 4×3 ngày 1–55 và đêm mẫu; dựng lại bản lưu mẫu bằng code mới | `tests/` (bot, `do_dem.gd`, `luu_mau`), `tools/do_can_bang.py`, tài liệu | đo | chuẩn bị ngay; **chốt số** thì cần baseline B4.4 cuối | 2–3 + ~3 giờ máy | đổi source giữa chừng làm số vô hiệu |
| C2 | Đêm sau B3.2: ngày 5, 12, 13, 24, 25, 39, 40, 45, cả 6 cự thú ở đêm đại diện | `tests/do_dem.gd` | đo | C0 | 2–4 | nhiều tổ hợp, phải giới hạn |
| C3 | Vùng 4 (3.3) | `data/nights.json` (chỉ khi duyệt) | L2 | C0 | 2–5 | làm dễ cả người chơi mạnh |
| C4 | Endgame (3.2) | theo phương án: `turtle_world.gd`/`tribe.gd` (L1) | L1 | C0, D1 | 3–6 + 4–6 giờ máy | đụng kinh tế gỗ đá |
| C7 | MD-27 (3.1) | `nights.json`, `beast_power.gd`, UI icon sau cùng | L2 | C2, D3 | 4–10 | không đạt lần hai |
| C8 | MD-16, đầu đàn, MD-35 | `tools/vu_khi.py`, `poi.json`, `beast_power.gd` | L2 | C2, D4–D6 | 2–5 | lệch số B3.2 |
| C5 | Người thật chơi trọn 45 ngày từ save mới | không sửa source; biên bản | người chơi | C3, C4 | 2,5–3,5 giờ chơi | chưa ai từng làm |
| C9 | Tích hợp, regression, reviewer, tài liệu | `tests/`, `docs/` | L1 | tất cả | 3–5 | |

Tổng **ESTIMATE, tin thấp: 18–38 giờ** làm việc, chưa gồm giờ máy đo, giờ người chơi, chờ duyệt.

## 5. Phụ thuộc và song song

```
C0 -> C2 -> C3 ---------\
  \        \-> C7, C8 ---> C0 chạy lại -> C5 -> C9
   \-> D1 (ENDGAME_VONG_XOAY đã có) -> C4 -/
```

- Song song được: C2 (đo) với C4 (L1). C3 và C7 cùng giữ `nights.json` nên **tuần tự**. Đo FPS không chạy cùng bot.
- Tối đa 3 Godot cùng lúc; đo thời gian thì chạy riêng (`MULTI_AGENT_WORKFLOW.md` mục 6, 8).

## 6. Đo đủ 45 ngày và tiêu chí nghiệm thu

**Cách đo:** `tests/bot_b4.gd` (`who=A|B|C|D seed= from= to= ck= on=`) qua `do_can_bang/b432/thu_b4/chay_12.sh`, gộp bằng `tong_hop.py`; thêm `tests/bot_rua.gd` `who=thuong|lo|nhat` cho người chơi yếu; `tests/do_dem.gd` cho từng đêm (`ngay= do=chuan|max|yeu cach=choi|dung|vang seed=`). Source bản đo phải đối chiếu mã băm với commit.

| Tiêu chí | Đạt khi |
|---|---|
| Hoàn thành | 12/12 lượt bốn kiểu tới ngày 55; bot `thuong` thắng trùm cuối ở ≥2/3 seed (**TỰ THÊM**) |
| Không kẹt | thua liền tại một đêm ≤5 (Master 11.2), kể cả `lo`; vượt thì báo, không tự chỉnh |
| Chuỗi ngày thua | báo cáo số dài nhất; ngưỡng do D2 quyết |
| Đêm trùm, AFK | so ngưỡng GAME_PROGRESSION mục 9 — ngưỡng đó đặt **trước** B3.2 và chưa duyệt làm cổng Alpha (D2) |
| Kiểm người | 1 người chơi trọn 45 ngày, ghi ngày thua, chỗ kẹt, giờ |
| Regression | 0 hỏng, 0 `SCRIPT ERROR` |
| Bản lưu | không mất, không hạ cấp, không nhân đôi thưởng |

Bot chứng minh **qua được**, không chứng minh **vui** hay **cân bằng** (Master mục 11).

## 7. Test bắt buộc

- **Có sẵn:** toàn bộ `tools/ph_test.sh`; trọng tâm `b1`, `b32`, `b4`, `rules`, `rua`, `b43_cuoi`, `b43_rot`, `b43_reward`, `b43_luat`, `b43_khoa`, `b43_quay_lui`, `b43_gateb_lui`.
- **Mới, đỏ trước** (tên **TỰ THÊM**): `test_b45_end` (kịch bản thua một đêm sau ngày 45 còn đủ vật liệu theo phương án được chọn); `test_b45_dem` (nếu làm MD-27: đúng đêm được đổi, các đêm khác nguyên, không cặp trùng); `test_b45_bac` (nếu làm MD-16: qua cổng bậc không giảm sát thương).

## 8. Quay lui và bản lưu

- Mỗi thay đổi số một commit riêng, ưu tiên khoá dữ liệu để trả về được. `VERSION` 3, không thêm điểm ghi giữa ngày.
- Đổi `nights.json` không đụng bản lưu. Đổi `weapons.json` làm đổi sức người đang chơi: ghi trong thông báo cập nhật.
- Phương án Endgame nếu cần khoá mới thì đặt trong `rua`, tự kiểm kiểu, kiểm quay lui `.1`, `.3`.

## 9. Quyết định cần duyệt

**Đã chốt ngày 30/12/2026:** D1 duyệt **hướng** giảm gánh nặng sửa chữa, nghiên cứu cả trước và sau ngày 45, chưa chọn thông số · D3 đo bằng cơ chế hiện có, theo tiêu chí Master · D5 chưa tăng máu đầu đàn · D7 duyệt bù đủ. **Cổng bắt buộc của B4.5:** bot 12/12 và không quá 5 lần thua tại cùng một đêm.

| # | Câu hỏi | Lựa chọn | Khuyến nghị | Nếu chưa quyết |
|---|---|---|---|---|
| D1 | Vòng xoáy thua: thua đêm nên đau ở đâu, và áp từ ngày 1 hay chỉ sau ngày 45 (đã thấy xoáy từ ngày 34) | giữ / hỏng một nửa (P2nửa) / trần giá sửa (P3) / dân tự sửa hai nhà mỗi sáng (P4b) | duyệt hướng "giảm gánh nặng sửa chữa", đo xác nhận ở C4 rồi mới chọn | giữ nguyên; leader chơi quá ngày 45 có thể thấy kẹt |
| D2 | Cổng cân bằng Alpha | (a) chỉ "qua được, không kẹt"; (b) thêm ngưỡng mục 9 GAME_PROGRESSION | **(a)**; (b) để B5 | không có tiêu chí dừng cho B4.5 |
| D3 | MD-27 làm ở B4.5? cửa đo? được thêm cơ chế vào combat/`nights.json`? | làm với cơ chế có sẵn / cho thêm cơ chế / bỏ sang B4.6 | thử **một** vòng bằng cơ chế sẵn có và thành phần đêm; không đạt thì B4.6 | C7 không bắt đầu, không chặn Alpha |
| D4 | MD-16: cho mở `weapons.json`? | sửa hẹp / chỉ ghi trên thẻ / B5 | sửa hẹp 50→51 | người chơi tiến hoá bậc 6 thấy yếu đi |
| D5 | Đầu đàn `goal.A.hp` | 1.0 / 2.0 / đo rồi chọn | đo rồi chọn | giữ 1.0, đầu đàn chết nhanh |
| D6 | MD-35 Ba Sừng | đo rồi quyết / B5 | đo cùng C2 | giữ 9% |
| D7 | Duyệt bù MD-09, 17, 26, 30, 31, 37, 38, 40 đã có trong code | duyệt / gỡ từng mục | duyệt bù | Master tiếp tục lệch source |
| D8 | Ai chơi trọn 45 ngày, khi nào | chủ dự án / người khác | người chưa làm dự án | Alpha 5.5 không đạt |
