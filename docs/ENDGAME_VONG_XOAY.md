# Vòng xoáy thua sau ngày 45: đo và so phương án (chỉ đo, chưa sửa source)

> **Lead kiểm lại số thô (30/12/2026), đọc trước khi dùng mục 3 và 5.** Tỷ lệ thắng, chuỗi thua tính lại từ `runs.csv` đều khớp. Nhưng P2nửa được chọn chạy thêm **vì** dẫn đầu ở seed 1–2 (91%), nên chỉ seed 3–4 mới là phép thử không thiên lệch: P2nửa 76%, P0 69%, p = 0,31 (hoán vị theo lượt, phân tầng theo bản lưu). **Khác biệt ở seed 1–2 không lặp lại rõ.** P3, P4b có p ≈ 0,01 khi so với P0 nhưng là 2 trong 8 phương án cùng thử, hiệu chỉnh cho 8 lần thử thì khoảng 0,08.
> **Kết luận dùng được:** cả tám phương án giảm gánh nặng đều thắng nhiều hơn P0, nên hướng này đáng làm. **Chưa đủ dữ liệu để chọn phương án nào.** Số: `do_can_bang/b432/endgame/kiem_lead.txt`.

Cách đo: 4 bản lưu sáng ngày 46 từ lượt 12 bot (A_23, B_7, C_23, D_7), chạy ngày 46–55, công tắc bật trong bộ nhớ.
Mỗi phương án 4 bản lưu x 2 seed = 8 lượt = 80 đêm; P0 và P2nửa 16 lượt = 160 đêm. Bot gốc (G0) 8 lượt đối chiếu.
Số thô: `do_can_bang/b432/endgame/tong_hop.txt`, `do_can_bang/b432/endgame/runs.csv`, `do_can_bang/b432/endgame/log/`, `do_can_bang/b432/endgame/luc_theo_cong_trinh.log`; patch đo: `do_can_bang/b432/endgame/do_endgame.patch`.

**Giới hạn đo (FACT):** bot không tất định: bot GỐC chạy hai lần cùng seed đã cho kết quả khác nhau (khác cả thắng/thua một đêm).
Nên không so được "y hệt từng byte" cho P0. Bằng chứng P0 không đổi hành vi: patch chỉ đọc khi pa=P0; G0 thua 29/80, P0 cùng seed thua 30/80.
Vì vậy "cùng seed" không phải so cặp; coi mỗi lượt là một mẫu độc lập.

## 1. Vì sao xoáy (FACT)
Giá sửa toàn bộ so với thu nhập (P0: thu 172 gỗ, 123 đá mỗi ngày):

| Bản | Sửa hết gỗ/đá | Số ngày thu nhập | Lực: lành -> hỏng hết | Máu làng | DPS làng |
|---|---|---|---|---|---|
| A_23 | 429/354 | 2,5–2,9 | 9.866 -> 5.965 | 4750 -> 850 | 284 -> 60 |
| B_7 | 280/220 | 1,6–1,8 | 14.979 -> 8.064 | 3100 -> 850 | 132 -> 30 |
| C_23 | 475/400 | 2,8–3,3 | 8.862 -> 4.734 | 4619 -> 719 | 277 -> 32 |
| D_7 | 329/251 | 1,9–2,0 | 10.213 -> 6.012 | 4750 -> 850 | 245 -> 60 |

Theo từng công trình (gỗ/đá để sửa; lực mất khi riêng nó hỏng):
- **Bàn chế tạo: 28/0 gỗ, mất 3.637–4.777 lực (37–43%)**. Rẻ nhất mà nặng nhất.
- Lò rèn (kiểu B): 30/45, mất 1.991 lực.
- Lều dân: 30–83 / 20–55, mất 148–285 lực.
- Hàng rào: 27–42 / 0, mất 2.250–3.900 máu làng. Chòi: 28/42, mất 68–102 DPS. Đài (spire): 30–83 / 45–124, mất 83–177 DPS.
- Kho, lán gỗ, mỏ đá, chuồng, bếp: 20–69 / 15–69 mỗi cái, KHÔNG thêm lực hay phòng thủ trong số đo này, nhưng chiếm khoảng một nửa hóa đơn.

**Con số lõi:** P0 thua 16/108 đêm khi làng lành (15%), thua 39/52 đêm khi còn nhà hỏng (75%).
(Tương quan, không chứng minh nhân quả một mình; các phương án bên dưới cho thấy giảm hỏng/giá thì giảm chuỗi thua.)
Mỗi lần thua nữa, `wreck()` xóa luôn phần đã góp sửa dở (`paid = {}`), và đêm sau khó hơn.

**Phần do luật game:** thua đêm thường hỏng mọi công trình; giá sửa 0,25 x giá cấp hiện tại; xóa phần đã góp; độ khó đêm vẫn tăng theo ngày.
**Phần do bot:** sửa theo thứ tự rào, chòi, đài, tháp đồng, bàn, rồi kho/lều/lán/mỏ/chuồng/bếp/lò rèn (lò rèn cuối cùng);
không đi gom thêm; không xem quảng cáo "Sửa hết công trình" (màn thua có nút này, `night_screen.gd:27`).
Mũi tên chỉ dẫn của game (vùng >= 2) chỉ nhà hỏng GẦN NHẤT đủ đồ, người chơi tự chọn được.
ESTIMATE (chưa đo): người biết sửa bàn chế tạo trước, hoặc dùng nút sửa hết, sẽ bị nhẹ hơn bot.

## 2. Phương án
- P0 hiện tại. P1a/P1b: hệ số sửa 0,25 -> 0,15 / 0,10.
- P2thủ: thua chỉ hỏng rào, chòi, đài, tháp đồng, lều. P2vk: chỉ giữ bàn + lò rèn. P2nửa: hỏng ngẫu nhiên một nửa số nhà đang lành.
- P3: trần tổng giá sửa 150 gỗ / 110 đá (khoảng 1 ngày thu nhập). P4a: thua đêm thứ 2 liền trở đi giảm 50%. P4b: mỗi sáng dân tự sửa 2 nhà (bàn, lò rèn, chòi, rào... trước).
Giá giảm được giả lập bằng cách góp sẵn một phần, không sửa luật. Không đụng combat, lịch đêm, máu quái.

## 3. Kết quả ngày 46–55 (FACT)

| PA | Lượt | Thắng % (khoảng giữa lượt) | Chuỗi thua TB / max | Đêm còn nhà hỏng | Giá sửa sau thua g/đ | Lực tụt đêm thua đầu đợt | Lực TB | Ngày gỗ hoặc đá = 0 | Thu g/đ | Tiêu g/đ | Tồn g/đ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| P0 | 16 | 66 (20–100) | 3,0 / 8 | 32% | 421/346 | 41% | 10.405 | 29% | 172/123 | 184/134 | 64/60 |
| P1a | 8 | 74 (30–100) | 2,4 / 7 | 24% | 249/206 | 41% | 11.188 | 21% | 177/131 | 183/139 | 73/66 |
| P1b | 8 | 79 (60–100) | 1,1 / 2 | 21% | 169/139 | 42% | 11.375 | 6% | 190/145 | 195/145 | 72/86 |
| P2thủ | 8 | 78 (50–100) | 1,8 / 5 | 22% | 152/131 | 2% | 11.828 | 6% | 191/141 | 196/146 | 73/71 |
| P2vk | 8 | 71 (50–100) | 2,2 / 4 | 30% | 392/338 | 2% | 11.590 | 28% | 173/121 | 180/131 | 74/52 |
| **P2nửa** | 16 | **84 (40–100)** | 1,3 / 5 | 16% | 237/192 | 24% | 11.509 | 11% | 191/138 | 198/143 | 76/73 |
| P3 | 8 | 83 (60–100) | 1,1 / 2 | 19% | 155/114 | 40% | 11.574 | 1% | 192/145 | 198/144 | 76/93 |
| P4a | 8 | 71 (30–100) | 2,4 / 7 | 32% | 341/280 | 42% | 11.106 | 30% | 168/125 | 179/133 | 81/59 |
| P4b | 8 | 81 (40–100) | 1,4 / 3 | 25% | 407/336 | 42% | 11.871 | 19% | 178/134 | 186/143 | 64/53 |

Phục hồi sau đêm thua đầu đợt (chỉ tính đợt còn >= 3 đêm phía sau, trong ngoặc là số đợt; "chưa" = tới ngày 55 vẫn chưa):

| PA | Hết nhà hỏng <= 3 đêm | chưa | Lực >= 90% <= 3 đêm | chưa |
|---|---|---|---|---|
| P0 | 23% (13) | 17/20 | 46% (13) | 11/20 |
| P1a / P1b | 40% (5) / 60% (5) | 6/9 / 7/14 | 60% (5) / 60% (5) | 4/9 / 5/14 |
| P2thủ / P2vk | 57% (7) / 14% (7) | 6/10 / 10/12 | 100% / 100% (7) | 0/10 / 1/12 |
| P2nửa | 60% (10) | 7/15 | 80% (10) | 2/15 |
| P3 / P4a / P4b | 57% (7) / 37% (8) / 0% (5) | 6/12 / 7/11 / 6/7 | 85% / 75% / 100% | 3/12 / 2/11 / 0/7 |

Trung vị số ngày (hết nhà hỏng / lực >= 90%), đợt chưa hồi tính vô hạn: P0 >cửa sổ / >cửa sổ; P1a >cửa sổ / 1; P1b nửa số đợt chưa hồi / 1; P2thu >cửa sổ / 1; P2vk >cửa sổ / 1; P2nua 2 / 1; P3 nửa số đợt chưa hồi / 1; P4a >cửa sổ / 1; P4b >cửa sổ / 1. Mẫu đợt ít, đọc như xu hướng.

Đêm thua theo bản lưu (P0 / P2nửa, mỗi bên 40 đêm): A_23 14/6, B_7 28/10, C_23 10/10, D_7 3/0.

**Độ dao động:** P2nửa thắng 91% ở seed 1–2 nhưng 76% ở seed 3–4; P0 62% và 69%.
- So với P0: P2nửa hơn rõ ở seed 1–2, không rõ ở seed 3–4; P3, P4b nhiều khả năng hơn, P1b sát ngưỡng (mỗi phương án chỉ 8 lượt). Xem ghi chú của Lead ở đầu file.
- KHÔNG phân biệt được với nhau: P2nửa, P3, P4b, P1b, P2thủ (77–84%).
- KHÔNG phân biệt chắc với P0: P1a, P2vk, P4a.

## 4. Mặt trái: thua có còn đau không
- P2nửa: còn trả khoảng 56% giá P0 (1,4–1,6 ngày thu nhập), lực tụt trung bình 24% (tùy bàn có trúng không). Thua vẫn có giá.
- P3 / P1b: còn khoảng 1 ngày thu nhập, lực vẫn tụt 40% cho tới khi sửa bàn.
- P2thủ: lực hero gần như không đổi, mất phòng thủ + 152/131.
- P4b: hóa đơn gần như P0, nhưng phần quan trọng được trả hộ; 2 nhà/sáng.
- Ngày 1–45, ESTIMATE (không chạy lại): 12 lượt cũ chỉ thua 22/483 đêm (4,6%), nên ảnh hưởng tổng nhỏ. Giá sửa hết trung bình ngày 16: 108/66; ngày 31: 254/176; ngày 46: 348/276.
  P2nửa làm mỗi lần thua sớm nhẹ đi khoảng một nửa (kể cả lần thua ở màn đầu); P1 giảm tuyến tính; P3 trần 150/110 chỉ chạm từ khoảng ngày 20.

## 5. Khuyến nghị (chờ duyệt)

**Của Lead:** chưa chốt phương án từ số này. Ở B4.5 (gói C4) đo lại P0, P2nửa, P3, P4b với seed mới, ít nhất 20 lượt mỗi phương án, chọn trước tiêu chí rồi mới xem số; kèm người chơi thật qua ngày 45. Việc rẻ nên cân nhắc trước vì không đụng kinh tế: cho mũi tên chỉ sửa **bàn chế tạo** đầu tiên (28 gỗ, giữ khoảng 40% lực); chưa đo riêng.

**Của Agent C** (viết trước khi Lead kiểm lại; "thắng cao nhất đo được" là đúng theo số gộp, chưa phải đã chứng minh hơn):
**P2nửa**: thắng cao nhất đo được, không đổi số kinh tế, không đổi schema, không thêm trường lưu, thua vẫn có giá.
Sửa `game/scripts/turtle/tribe.gd` hàm `wreck()` (dòng 347) thành:

```gdscript
static func wreck() -> void:  # thua đêm: hỏng một nửa công trình đang lành, hỏng hết thì làng khó gượng dậy
	var moi: Array = []
	for id: String in Data.buildings.items:
		if broken(id): st(id).paid = {}
		elif lv(id) > 0: moi.append(id)
	var r := RandomNumberGenerator.new(); r.seed = hash([day()])
	for i in ceili(moi.size() / 2.0):
		var id: String = moi.pop_at(r.randi_range(0, moi.size() - 1)); st(id).broken = true; st(id).paid = {}
	Progress.weapons_changed.emit()
```
Đoạn này CHƯA chạy trong source (bot giả lập cùng luật, khác cách xáo ngẫu nhiên). Kèm theo nếu duyệt:
- `night_screen.gd:16` chữ "Các công trình bị hỏng" -> "Một nửa công trình bị hỏng".
- Kiểm lại `test_rua.gd:60`, `test_rua.gd:361`, `test_b4.gd:20` (đang giả định thua là hỏng hết); có thể cần đổi test theo luật mới.

Nếu muốn luật đoán trước được (không ngẫu nhiên): **P2thủ**, một dòng: `if lv(id) > 0 and id in ["fence", "tower", "spire", "bronze", "home"]:` (78%, không phân biệt được với P2nửa).

## 6. Câu hỏi cho chủ dự án
1. Thua đêm nên đau ở đâu: mất phòng thủ (P2thủ), mất một phần ngẫu nhiên (P2nửa), hay vẫn mất hết nhưng rẻ hơn (P1b/P3)?
2. Áp cho cả ngày 1–45 hay chỉ từ vùng cuối? (Đo ở đây chỉ ngày 46–55.)
3. Bàn chế tạo (28 gỗ, giữ ~40% lực) có nên được mũi tên chỉ sửa trước? Đây là sửa chỉ dẫn, không đụng cân bằng, chưa đo riêng.
4. Có muốn người chơi thử thật P0 một đoạn sau ngày 45 trước khi đổi luật? Bot sửa theo thứ tự cứng và không dùng quảng cáo.
