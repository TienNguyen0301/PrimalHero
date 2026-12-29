# B4.3.1-R1 — Chiều sâu gameplay, phương án B+

Ngày 29/12/2026. Baseline review `c2605b2`, baseline gameplay `65bcf4a`. **Trạng thái: PROPOSAL, chờ duyệt. Chưa sửa game, dữ liệu, save hay asset.** Không chạy Godot.

Nhãn: **FACT** đọc thấy trong code, dữ liệu · **ESTIMATE** tính bằng mô hình ([script](mo_hinh_bplus/)) · **HYPOTHESIS** cần người chơi hoặc phép đo kiểm chứng · **PROPOSAL** đề xuất. Đường dẫn code tính từ `game/scripts/`, dữ liệu từ `game/data/`.

Đọc kèm: [bốn kiểu chơi](PLAYER_STRATEGY_PROFILES.md) · [kinh tế và rủi ro](BPLUS_ECONOMY_AND_RISK.md) · [biên bản phản biện](REVIEW_BPLUS_DESIGN.md) · [Master](../B43_MASTER_DESIGN_PROPOSAL.md).

## 0. B+ là gì

Phương án B thêm "một thứ đáng tìm mỗi lối". B+ giữ nguyên khối lượng nội dung đó và sửa để **lựa chọn là thật**:

1. **Ngày nối với đêm.** Buổi sáng thấy đêm nay và đêm mai thuộc kiểu gì; bảy đêm được làm rõ kiểu, mỗi kiểu hợp một nhóm công trình khác. **Có điều kiện:** phải qua đo ngắn mới làm (mục 2.4).
2. **Hai lối luôn khác loại thưởng.** Bỏ luật "lối dữ được nhiều hơn mọi thứ".
3. **Mỗi nguồn một vai:** dấu chân cho thú, đầu đàn cho Lõi Thú, rương cho trang bị, mạch cho thứ vật liệu kho đang thiếu.
4. **Người chơi giữ quyền chọn:** game không tự thay con thú đã chọn, không ép thứ tự xây, đổi thú không phải nuôi lại từ đầu.
5. **Nói thẳng chỗ nào không phải lựa chọn** và bỏ khỏi lời hứa (mục 11).

Không thêm tiền tệ, nút chiến đấu, màn hình mới ngoài Sổ bộ lạc, độ hiếm, dòng phụ hay model thú mới.

## 1. Mười sự thật buộc phải sửa phương án B

| # | Sự thật | Căn cứ | Hệ quả |
|---|---|---|---|
| 1 | Lối dữ hơn lối an toàn ở **mọi** tài nguyên, kể cả gỗ đá (≥1,5 lần, cộng rương). Cái giá chỉ là máu quái ≥1,35 lần | FACT `tribe.gd` `_harder`, `turtle.json` `risk` | Người "xây dựng" đi lối an toàn là thiệt mọi mặt |
| 2 | Lợn đầu đàn ra mỗi ngày từ ngày 2 (trừ ngày cứu người) ở cả hai lối và đã rơi Lõi, trang bị | FACT `turtle_world.gd:841-844` | "Đầu đàn" của B chỉ là lợn đổi tên |
| 3 | Lên lưng **sau** chuông là vào đêm ngay, không kịp góp vật liệu. Lên lưng **trước** chuông thì vẫn xây được rồi xuống lại | FACT `turtle_world.gd:520-565`, `:907` | Quyết định ngày–đêm đã có sẵn trong luật nhưng không ai chỉ ra |
| 4 | Đêm vùng 3–5 pha trộn: cổng đông nhất 33–48%. Ba cặp đêm 26=27, 31=32, 36=37 giống hệt | FACT `nights.json` | Báo trước "đêm nay có gì" là thông tin không dùng được, trừ khi đêm có kiểu rõ |
| 5 | Dơi leo lưng như mọi quái rồi **bay qua rào** tới lều; rào chỉ có ích với quái đi bộ | FACT `night_enemy.gd:17,28,43` | Tỉ lệ dơi quyết định rào đáng tiền hay không |
| 6 | Rương gỗ 30 Vỏ Sò cho trung bình 3,8 cấp trang bị, không giới hạn lượt | FACT `shop.json`; ESTIMATE 7,9 Vỏ Sò mỗi cấp | Từ khoảng ngày 10, săn trang bị mất nghĩa |
| 7 | Cấp thú tính riêng từng con: con cũ cấp 5 húc đau hơn con mới cao hơn 1–2 bậc, muốn đổi phải trả lại 450 Vỏ Sò | FACT `progress.gd:560-581`; ESTIMATE | 14 con săn được thành đồ trưng |
| 8 | Rào cả ba cổng dùng **chung một thanh máu**, vỡ là vỡ hết | FACT `turtle_world.gd:422-441` | Không có "gia cố cổng này". Đêm dồn một cổng không cần thứ gì khác |
| 9 | Gỗ luôn nghẽn: kho sáng 0–55 gỗ suốt chiến dịch; đá dư dần từ ngày 27, tới 600–850 ở ngày 40 | FACT log `b4_thuong` 3 seed; bot không xây Lò rèn, Lò gạch, Tháp đồng | Mạch xếp cứng theo lịch sẽ cho thứ đang thừa |
| 10 | Cửa hàng mỗi ngày bán 40 gỗ giá 18 và 40 đá giá 22 Vỏ Sò | FACT `shop.json` `deal`, `progress.gd` `deals` | Mua đều là thêm 3.600 vật liệu, gần 80% tổng thu cả chiến dịch; mọi lựa chọn về vật liệu mất nghĩa |

## 2. Liên kết ngày và đêm (trụ cột quan trọng nhất)

### 2.1. Quyết định gốc: xây cho đêm nay hay gom cho ngày mai

Nhờ sự thật 3, mỗi ngày có một câu hỏi không cần thêm luật:

| | Về sớm một chuyến để xây | Săn tới chuông |
|---|---|---|
| Được | Công trình dùng được **ngay đêm nay** | Nhiều đồ hơn, tới được điểm xa; vật liệu dùng từ **sáng mai** |
| Mất | Khoảng 30–40 giây đi về, xuống lại (ESTIMATE) | Đêm nay giữ nhà bằng thứ đang có; trễ thì mất 30% chuyến |
| Nên chọn khi | Đêm nay có tên, hoặc có công trình hỏng, hoặc chỉ thiếu ít là xong | Đêm nay bình thường, kho đã trống, còn điểm đáng tìm |

Việc cần làm chỉ là cho người chơi **thấy** lý do: icon đêm nay, icon đêm mai, và thứ gì vừa làm lều đau.

### 2.2. "Đêm có tên"

Không đổi AI, không đổi toàn bộ đợt quái. Hai kiểu, phân biệt bằng **tỉ lệ dơi**, vì đó là thứ duy nhất trong luật hiện có làm giá trị của rào thay đổi:

| Kiểu | Nhận diện (dữ liệu) | Thứ hợp | Thứ kém hợp |
|---|---|---|---|
| **Đêm Dơi** | dơi ≥50% số con | chòi, đài pha lê, tháp đồng; lò gạch (thêm máu lều); hero đứng cạnh lều | rào: hơn nửa số quái bay qua |
| **Đêm Phá Rào** | không có dơi | rào, sửa rào; hero đứng trước rào | tiền đổ vào máu lều khi rào còn đứng |
| **Đêm Trùm** (đã có) | ngày 5, 13, 25, 40, 45 | rào, lều, Lao | – |

| Đêm | Kiểu | Dữ liệu | Còn gì để làm hôm đó (theo log, kho và cấp thật) |
|---|---|---|---|
| 7 | Dơi | **có sẵn** (53%) | chòi 2 → 3 |
| 17 | Phá Rào | bỏ 6 dơi | rào 3 → 4 (105 gỗ) |
| 21 | Dơi | dơi 16 → 27 | đài 2 → 3, chòi 4 → 5 |
| 23 | Phá Rào | bỏ 9 dơi | rào 4 → 5 (165 gỗ) |
| 30 | Dơi | dơi 18 → 24 | lò gạch 1–2, dùng đá đang dư |
| 37 | Dơi (nay trùng đêm 36) | dơi 22 → 33 | tháp đồng 1–2, lò gạch |
| 43 | Phá Rào | **có sẵn** (0% dơi) | sửa rào hỏng từ đêm trước |

- ESTIMATE ([script](mo_hinh_bplus/dem_co_ten.py)): cả năm đêm cần sửa đều làm được với tổng máu lệch dưới 2% và số con tăng không quá 8%.
- Đêm 27 và 32 (trùng 26 và 31) chỉ đổi thứ tự đợt cho khác, **không đặt tên**: rào đã cấp 5 từ khoảng ngày 24–27 nên không còn gì để chuẩn bị.
- Tổng cộng sửa 7 đêm, giữ nguyên 38.
- **Không gắn kiểu đêm với "cần gỗ" hay "cần đá".** Bản nháp từng làm vậy và sai: chòi, đài, lò gạch, tháp đều tốn cả hai, còn gỗ thì luôn thiếu.

### 2.3. Vòng nhân quả

```
Sáng ngày N                      Ban ngày                          Đêm N                Sáng N+1
icon đêm N và N+1 ──> chọn lối, xây món nào, cự thú nào ──> kiểu đêm thử đúng ──> một câu thoại:
                      về sớm xây, hay săn tới chuông         thứ vừa chuẩn bị      cái gì làm lều đau
```

- **Trước:** icon nhỏ trên màn chọn đường và HUD buổi sáng. Đêm thường **không hiện icon**. Lần đầu mỗi kiểu có một câu thoại.
- **Báo trước một ngày** là đủ: hôm trước gom, sáng hôm sau xây. Người không kịp thì hôm đó về sớm. Có icon đêm mai thì nhiều người sẽ không cần về sớm, và như vậy cũng tốt.
- **Sau:** đếm sát thương vào lều theo loại quái, sáng ra một câu thoại kèm icon, ví dụ "Dơi phá lều đêm qua!". Chỉ nói khi lều mất trên 25% máu. Móc ở `enemy.gd:251-266` và `turtle_world.gd:686` (`enemy_impact`, đường của khỉ ném đá).

### 2.4. Cửa kiểm: đo trước, làm sau

Phép đo chỉ cần sửa thử `nights.json` trên bản chép, nên đặt ở mốc **`.0`**, trước mọi việc khác:

- 2 đêm (21 Dơi, 23 Phá Rào) × 2 cách tiêu **cùng lượng vật liệu** (rào / chòi, đài) × 3 seed = 12 lượt `tests/do_dem.gd`, có giới hạn thời gian.
- Dùng `do=file` với bản lưu bot tới ngày đó. **Không dùng `do=chuan`:** nó đặt công trình khoảng cấp 5, cao hơn thực tế (rào 3–4, chòi 4, đài 2).
- **Đạt** khi cách hợp hơn cách kém ít nhất 10 điểm phần trăm máu lều thấp nhất ở **cả hai** đêm, tức thứ tự đảo chiều.
- **Không đạt:** chỉ sửa ba cặp đêm trùng và làm câu thoại buổi sáng. Không icon, không gọi là quyết định, không chỉnh số tới khi đạt. Bảng luân phiên không phụ thuộc kiểu đêm nên **không phải làm lại**.

## 3. Chọn nơi đến và mục tiêu

### 3.1. Bốn loại mục tiêu

| Mã | Loại | Được gì, ngoài quái và lợn đầu đàn thường | Đánh đổi | Hết giá trị khi |
|---|---|---|---|---|
| **D** | Dấu chân | 1 thú, thú chở về 12 gỗ 12 đá | không Lõi, không trang bị; bầy canh lồng | đủ 14 con |
| **R** | Rương, thẻ ghi trước ô | 2 lượt trang bị vào ô đó, 20 Vỏ Sò | nhiều quái hơn; **không còn 12/12** | bốn ô đều chờ tiến hoá |
| **A** | Đầu đàn lớn, ổ cố định | **+2 Lõi Thú**, thêm ngoài lợn thường | nhiều quái hơn; không trang bị | đủ Lõi cho mọi vũ khí đang dùng |
| **M** | Mạch gỗ **hoặc** mạch đá, là thứ kho đang ít hơn lúc sáng | loại đó ×2,0, loại kia ×0,8 | không thứ hiếm nào | mọi công trình chạm trần |

Mạch chọn theo kho để không bao giờ cho thứ đang thừa (sự thật 9). Theo log, từ vùng 4 nó gần như luôn là gỗ. Thẻ ghi rõ gỗ hay đá. Số trong bảng là điểm xuất phát, chỉnh ở B4.5 và B5.

### 3.2. Luật thưởng theo loại, thay `_harder`

| Lối | Máu quái | Gỗ đá |
|---|---|---|
| M | ×1,0 | loại chính ×2,0, loại kia ×0,8 |
| D | ×1,0, thêm bầy canh (lấy từ cụm có sẵn) | ×1,0 |
| R, A | ×1,35, bằng cách **thêm quái** như code hiện nay | mọc sẵn ×1,0; quái rơi nhiều hơn theo số quái |

- Chữ "An toàn / Nguy hiểm" đổi thành **một hoặc hai đầu lâu** theo máu quái thật.
- Không lối nào còn hơn ở mọi mặt. Kiểm bằng mô hình: [kinh tế, mục 1](BPLUS_ECONOMY_AND_RISK.md).
- Hệ quả phải biết: người trước đây luôn đi lối dữ sẽ có **ít gỗ đá hơn khoảng 26–28%** cả chiến dịch (ESTIMATE); người luôn đi lối an toàn có nhiều hơn khoảng 10–13%.

### 3.3. Luân phiên bằng dữ liệu

Chu kỳ 6 ngày chọn đường: `(D,R) (D,M) (R,A) (D,A) (D,M) (R,M)`. Con trỏ chỉ tiến ở ngày có hai lối, khoá theo ngày kịch bản nên thua trùm không làm lệch.

| Ngày | Lối 1 / 2 | Đêm | Ngày | Lối 1 / 2 | Đêm |
|---|---|---|---|---|---|
| 1, 2 | một lối | | 24 | D / M | |
| 3 | R / M | | 25 | trùm Gùm | Trùm |
| 4 | cứu Bụp | | 26 | vào Núi Lửa | |
| 5 | Đá Tim | Trùm | 27 | R / A | |
| 6 | vào Hang Pha Lê | | 28 | D / A | |
| 7 | D / R | **Dơi** | 29 | D / M | mai Dơi |
| 8 | D / M | | 30 | R / M | **Dơi** |
| 9 | cứu Mèo | | 31 | D / R | |
| 10 | R / A | | 32 | D / M | |
| 11 | D / A | | 33 | cứu Gầm | |
| 12 | D / M | | 34 | R / A | |
| 13 | trùm Thạch Vương | Trùm | 35 | D / A | |
| 14 | vào Đồng Tro | | 36 | D / M | mai Dơi |
| 15 | R / M | | 37 | R / M | **Dơi** |
| 16 | D / R | mai Phá Rào | 38 | D / R | |
| 17 | D / M | **Phá Rào** | 39 | D / M | |
| 18 | R / A | | 40 | trùm Hoả Gầm | Trùm |
| 19 | cứu Vèo | | 41 | D / R (mở mới) | |
| 20 | D / A | mai Dơi | 42 | D / R (mở mới) | mai Phá Rào |
| 21 | D / M | **Dơi** | 43 | đêm vây, một lối | **Phá Rào** |
| 22 | R / M | mai Phá Rào | 44, 45 | đêm vây, một lối | Trùm ở 45 |
| 23 | D / R | **Phá Rào** | 46+ | chu kỳ chạy tiếp | |

Kiểm bằng [script](mo_hinh_bplus/lich.py): D 20 ngày, M 14, R 16, A 8. Trong ngày 3–39 không loại nào quá hai ngày chọn đường liền. **Ngoại lệ cố ý:** 38, 39, 41, 42 đều có D, để người chơi có cơ hội cuối trước đêm vây.

**Dự phòng**, tính buổi sáng rồi lưu vào `rua.today`:

| Khi | Thành |
|---|---|
| Không có con nào để theo, vì bắt hết **hoặc** chưa đủ chuồng | M; nếu lối kia đã là M thì thành R |
| Bốn ô trang bị đều chờ tiến hoá | R thành M; nếu lối kia đã là M thì giữ R, hai lượt đổi thành Vỏ Sò như luật hiện có |

**D không bao giờ thành A.** Nếu cho phép, người cố ý không nâng chuồng sẽ có tới 24 ngày đầu đàn, 48 Lõi. Với luật này Lõi từ lối tối đa 16, cộng 3 Lõi mốc thú, thấp hơn mức lối dữ đang cho (27). Khi D bị thay vì thiếu chuồng, tab Thú hiện bóng con đó và cấp chuồng cần.

Bot cho thấy đồ hay đứng ở cấp 10 chờ tiến hoá, nên R có thể thường xuyên thành M. Tần suất phải đo ở B4.5.

### 3.4. Biết gì, giấu gì

| Trên thẻ, bằng icon và số | Giấu |
|---|---|
| Loại mục tiêu; tên nơi đến | vị trí trên bản đồ |
| D: bóng con đang theo; R: ô trang bị; A: "Lõi ×2" | cấp món đồ (+1, +2, +3) |
| Gỗ và đá thành **hai số riêng**, tính cả 24 mỏ nhỏ (nay đếm thiếu) | |
| Một hoặc hai đầu lâu | tổ hợp quái |
| Đầu màn: icon đêm nay, đêm mai nếu có tên; nét của cự thú đang chở | |

Không ghi "xa / gần": đo hình học cho thấy chênh vài giây, là thông tin giả (mục 4).

### 3.5. Khi đã đủ thú, ở vùng 5 và sau ngày 45

- **Đủ 14 con:** D thành M hoặc R. Vẫn còn hai lối khác loại.
- **Vùng 5:** nay cả năm ngày đều một lối. B+ mở chọn đường ở ngày **41 và 42**, không kèm sự kiện (đổi MD-09). Ngày 43–45 giữ một lối; quyết định nằm ở buổi sáng (cự thú, xây gì, về sớm hay không). Không gọi đó là chọn đường.
- **Sau 45:** chu kỳ chạy tiếp cho tới khi đủ thú và xong nhà. Khi cả hai đã xong thì **lựa chọn đường hết nghĩa**; chỉ thử thách ở B4.6 giải được. Nói trước để không hứa quá.

## 4. Farm có chiến thuật

FACT, ESTIMATE từ báo cáo G: ngày 100–125 giây; từ góc xa nhất về đuôi 14–18 giây đi bộ, 10–13 giây khi cưỡi. Đi hết mọi mỏ và bầy mất 157–217 giây đi bộ, 111–142 giây với thú nhanh nhất. Vậy một ngày chỉ đủ **hai việc ngày, một điểm chính và vét thêm**.

| Yếu tố | Kết luận | Làm gì |
|---|---|---|
| Khoảng cách | Xa/gần **không** tạo quyết định, vì bản đồ nhỏ | Không quảng cáo là lựa chọn. Đặt M, A ở 30–45 m; D, R ở 65–75 m để nhịp khác nhau |
| Tham hay về | Về đúng lúc chuông gần như không bao giờ trễ | **Mẻ cuối chuông** (dưới đây) |
| Giá trị đi xa | Vết dấu chân rải từ 35 tới 70 m | Có sẵn trong D |
| Ưu tiên tài nguyên | Gỗ và đá nay gộp một số trên thẻ | Hai số riêng; mạch là thứ kho đang thiếu |
| Tốc độ thú | Thú nhanh gom thêm khoảng 1,2–1,4 lần | Mẻ cuối là chỗ đầu tiên tốc độ đổi được quyết định |
| Khác biệt vùng | Trước Alpha: khung đường, bầy canh, sự kiện, kiểu đêm | Luật farm riêng từng vùng: sau góp ý Alpha |

**Mẻ cuối chuông (SHOULD).** Khi chuông reo, một đống quặng hiện phía sau đuôi. Lượng này **trừ từ 24 mỏ nhỏ**, tổng ngày không đổi.

| Tốc độ (so với đi bộ) | ×1,0 | ×1,18 | ×1,34 | ×1,48 |
|---|---|---|---|---|
| Đi, đập, về (hoàng hôn 15 giây) | 20,9 giây, không kịp | 15,2, sát nút | 12,6 | 11,1 |

Được khoảng 20–30 món, liều mất 30% cả chuyến. Bao ít thì nên thử, bao đầy thì nên về, nên tự cân theo kho. HYPOTHESIS: người chơi thấy căng chứ không bực; cần người chơi thử.

**Hành trình khác nhau.** Nay 5 bố cục chỉ có 2 hình đường. Tối thiểu **4 hình đường** (thêm vòng cung, bãi giữa), lật thành 8 biến thể. Mỗi khung có điểm neo riêng cho từng loại mục tiêu. Luật kiểm được: hai lối cùng ngày khác (khung, lật); hai ngày liền không trùng; mỗi vùng dùng ít nhất 3 khung và thay ít nhất 1 so với vùng trước. Hai khung mới ưu tiên cho vùng 4.

## 5. Thuần hoá

### 5.1. Đủ 21 con

Vai: **KP** khám phá · **SQ** săn quái · **ST** sinh tồn · **KT** khai thác. Thú chỉ dùng ban ngày. "Chuồng 4→3" là hạ yêu cầu theo MD-03, bản R1: bậc 1 cần chuồng 1, bậc 2–3 cần chuồng 2, từ bậc 4 cần chuồng 3. Cột chi phí tính ngoài phần dấu chân chung; mọi con **đã có model, icon**.

| Con (bậc) | Nhóm, mở bằng | Vai | Lợi thế | Hạn chế | Dùng khi | Khi đã có bậc cao | Code / data / asset | Lúc |
|---|---|---|---|---|---|---|---|---|
| Lợn Gai (1) | truyện, chuồng 1 | SQ | húc khá sớm | không lợi thế riêng | những ngày đầu | hết, chỉ còn sưu tầm | 0/0/0 | Alpha |
| Dê Núi (1) | dấu, chuồng 2→1 | **KT** | mỗi mỏ đập xong khi cưỡi +1 món (vá mới) | chậm, húc yếu | ngày M | **còn** | S/S/0 | Alpha (SHOULD) |
| Đà Điểu Lá (1) | dấu, chuồng 2→1 | KP | tốc 1,28 sớm | Thằn Lằn Gió hơn hẳn | ngày 7–12 | hết | 0/0/0 | Alpha |
| Thằn Lằn Gió (2) | dấu, chuồng 3→2 | KP | 1,42 ngay bậc 2 | húc yếu | điểm xa, mẻ cuối | **còn lâu** | 0/0/0 | Alpha |
| Linh Cẩu Xương (2) | dấu, trùm 1, chuồng 3→2 | SQ | cú húc đầu ×2 | chỉ cú đầu | bầy máu thấp | yếu dần | 0/0/0 | Alpha |
| Chim Mỏ Sọ (2) | dấu, trùm 1, chuồng 4→2 | KT | tự mổ khi đứng, đi chậm | 1,24 | chặt cạnh quái | còn | 0/S/0 | Alpha |
| Gấu Băng (3) | truyện, Mèo | ST | húc làm chậm, giáp | 1,22 | R, A vùng 2 | yếu dần | 0/0/0 | Alpha |
| Kỳ Nhông Pha Lê (3) | dấu, Mèo, chuồng 3→2 | ST | hồi máu liên tục | húc yếu | chuỗi ngày khó | còn, tới Hươu Con | 0/0/0 | Alpha |
| Tê Giác Con (4) | truyện, trùm 2 | ST | giáp 25 | **chậm nhất, 1,18** | đầu đàn lớn | yếu, Giáp Long hơn | 0/0/0 | Alpha |
| Linh Dương Sấm (4) | dấu, trùm 2, chuồng 3 | SQ | sét lan 2 con | đứng yên thì không có | bầy đông | còn | 0/0/0 | Alpha |
| Ngựa Vằn Sét (4) | dấu, trùm 2, chuồng 4→3 | KP | chạy thẳng lâu thì nhanh, húc +50% | đường ngoằn ngoèo mất đà | khung đường thẳng, D xa | còn | 0/S/0 | Alpha |
| Cáo Than (5) | truyện, Vèo | KP/SQ | 1,38, vệt lửa | giáp 0 | vừa chạy vừa đốt | còn | 0/0/0 | Alpha |
| Phượng Đất (5) | dấu, Vèo, chuồng 4→3 | KP | 1,46, đốt | giáp 0 | mẻ cuối, vét | **rất lâu** | 0/S/0 | Alpha |
| Trâu Nham Thạch (6) | truyện, trùm 3 | SQ | húc một vệt dài | 1,22 | dọn hàng quái | Ba Sừng Con hơn | 0/0/0 | Alpha |
| Giáp Long Lửa (6) | dấu, trùm 3, chuồng 4→3 | ST/KT | giáp 35, quật đuôi | 1,20 | đứng chặt, R, A | còn | 0/S/0 | Alpha |
| Nghê Ngọc (7) | truyện, Gầm | ST | đỡ một đòn mỗi 10 giây | húc thường | đầu đàn lớn | còn | 0/0/0 | Alpha |
| Báo Đốm Ngọc (7) | dấu, Gầm, chuồng 4→3 | SQ/KP | phóng tới quái, 1,42 | dễ lao vào giữa bầy | đầu đàn ở xa | còn | 0/S/0 | Alpha |
| Công Cổ (7) | dấu, Gầm, chuồng 5→3 | SQ | ngọc tự bay | giáp mỏng | đánh từ xa | còn | 0/S/0 | Alpha |
| Ma Mút Con (8) | truyện, trùm 4 | SQ | giậm vòng 3,4 m | chỉ dùng từ ngày 41 | bị vây | đỉnh | 0/0/0 | Alpha |
| Hươu Thần Con (8) | dấu, trùm 4, chuồng 4→3 | KP/ST | 1,48, hồi máu | tới muộn | mọi việc | đỉnh | 0/S/0 | Alpha |
| Ba Sừng Con (8) | dấu, trùm 4, chuồng 5→3 | SQ | húc 120, giáp 40 | tới muộn | phá bầy | đỉnh | 0/S/0 | Alpha |

- **7 cốt truyện, 14 săn** (MD-02). Người chỉ có 7 con vẫn đủ vai để qua chiến dịch; đủ bộ không bao giờ là điều kiện.
- **Chỉ một con cần vá** là Dê Núi. Bản vá của B ("giảm sát thương tro, dung nham") bị bỏ: con bậc 1 chậm, không ai cưỡi sang vùng 3–4 để né 9–12 sát thương.
- Đà Điểu và Lợn hết giá trị sớm là bình thường. Vai không hiện thành nhãn mới; thẻ thú đã có câu mô tả lợi thế.
- Hươu Con và Ba Sừng Con chỉ săn được từ ngày 41, đa số người chơi gặp sau chiến dịch.

### 5.2. Bao nhiêu con là vừa

Phải tính cả chuồng. FACT: trong ba lượt bot, chuồng cấp 1 có ở ngày 7–12, cấp 2 ở ngày 10–14, cấp 3 ở ngày 24–27. Với yêu cầu hiện nay, trước ngày 24 chỉ săn được Dê và Đà Điểu. Vì vậy MD-03 phải hạ cả các con bậc thấp (bảng trên), không chỉ 8 con cấp 4–5.

ESTIMATE, số con săn được ở ngày 45, yêu cầu chuồng mới, [script](mo_hinh_bplus/so_thu.py):

| Chọn D | Lên chuồng như bot, thành công 90% / 70% | Dồn chuồng sớm, 90% / 70% |
|---|---|---|
| Luôn luôn | 13,7 / 12,1 | 13,8 / 12,9 |
| 3/4 | 11,7 / 9,4 | 12,6 / 10,4 |
| 1/2 | 8,0 / 6,3 | 9,0 / 7,0 |
| 1/4 | 4,0 / 3,2 | 4,5 / 3,5 |

Đa số người chơi sẽ **không** đủ 14 con trước ngày 45; phần thiếu là mục tiêu sau chiến dịch. Dấu chân đầu tiên hiện vào ngày săn đầu tiên sau khi có chuồng, không hứa chắc là ngày 7.

### 5.3. Quyền chọn thú

- **Game không thay con người chơi đã chọn.** Thêm một cờ "đã chọn tay" (`mount_pick`). Chỉ tự cưỡi khi người chơi chưa từng chọn; khi đó theo luật tốc độ của MD-17. "Mặc tốt nhất" là lệnh tay nên được đổi. Con mới có huy hiệu "mới".
- **Cấp thú dùng chung** cho cả đàn (như một bộ yên): lấy cấp cao nhất đang có trong bản lưu, không ai mất gì. Nhờ vậy đổi con theo việc là miễn phí và con vừa săn được dùng ngay. Cái giá: chỗ tiêu Vỏ Sò tối đa cho thú giảm từ 9.450 xuống 450. Đề xuất nâng giá chung gấp ba (tổng 1.350), chỉnh ở B5. Cấp mới ghi vào con đang cưỡi, cấp chung luôn là cấp cao nhất trong đàn.
- **Theo dấu con nào:** chạm con đó ở tab Thú, **có hiệu lực từ sáng hôm sau**. Đổi ngay sẽ thành cách xem trước và chọn lại phần thưởng.

## 6. Vật phẩm có mục tiêu

| Nguồn | Cho | Vì sao tới đó |
|---|---|---|
| Dấu chân | thú | không mua được ở đâu |
| Đầu đàn lớn | 2 Lõi Thú | nguồn Lõi **lớn nhất tự đi lấy được**. Lõi còn mua được: cửa hàng 80 Vỏ Sò một nửa số ngày, lái buôn 55, lò rèn mỗi ba lượt |
| Rương lối | 2 lượt trang bị vào ô **ghi trước** | biết trước, dồn đúng ô yếu nhất |
| Lợn đầu đàn thường | như nay | thưởng nền, mọi lối |
| Mạch | gỗ hoặc đá, thứ đang thiếu | công trình, tiến hoá trang bị |
| Trùm, cứu người, chuồng, lái buôn | như nay | – |

- **Săn món còn thiếu:** thú thì người chơi tự chọn con; trang bị thì game đã tự nhắm ô yếu nhất nên **không thêm ghim** (ghim ở đây là lựa chọn giả); vũ khí mở theo mốc như nay.
- **Mua rương hay nâng trực tiếp:** từ bậc 4 rương gỗ luôn lợi hơn 2–3 lần. Giữ nguyên giá, nhưng **giới hạn mua 1 rương gỗ mỗi ngày trong game**. Một rương gỗ cho 3,8 cấp, một lối R khoảng 3,5 cấp; nếu cho mua 3 rương thì R vẫn vô nghĩa. Với hạn 1, đi R gần như nhân đôi số cấp hôm đó.
- **Cửa hàng bán gỗ, đá:** giảm từ 40 xuống **10 mỗi loại mỗi ngày**, giá theo tỉ lệ (chỉ đổi `shop.json`). Vẫn đủ để mua nốt phần thiếu cuối cùng, không đủ để thay đi săn.
- **Lõi Thú:** cổng tiến hoá chỉ cho đủ một vũ khí. Đi A là chọn nuôi thêm vũ khí; đi R là chọn thân hero khoẻ hơn.
- **Đặc trưng theo vùng:** dùng thứ đã có là con thú của vùng và đầu đàn mang hình quái vùng. Đặc sản mới theo trùm: sau góp ý Alpha.
- **Biến thể vũ khí vẫn ở B4.6.** Không độ hiếm, dòng phụ, bộ trang bị.

## 7. Bộ lạc theo chiến lược

### 7.1. Nền chung rồi mới rẽ

Phải nói thẳng: **Bàn chế tạo 2–3, Lều 1–2, Lán gỗ 1 gần như bắt buộc.** Đây là nền, không phải lựa chọn. Sau nền (khoảng ngày 9–12) có ba hướng:

| | Kinh tế | Phòng thủ | Nhân vật và săn |
|---|---|---|---|
| Dồn vào | Lều 3, Lán 3, Mỏ đá 3, Kho 4 | Rào, Chòi, Đài, Lò gạch, Tháp đồng | Bàn 5, Chuồng 3, Bếp, Lò rèn |
| Được | hoàn vốn 7–14 ngày, nhiều vật liệu nhất từ ngày 25 | đêm Dơi, Phá Rào đỡ hơn; hero gục vẫn còn hàng thủ | dọn nhanh ban ngày, dám đi R, A; hero là nguồn sát thương chính ban đêm |
| Mất | ngày 6–20 đêm yếu nhất | hero yếu, đi R, A chậm | lều mỏng, dơi phạt nặng |
| Hợp mục tiêu | M | M hôm trước đêm có tên | R, A, D |
| Dừng ở đâu | **cấp 3**; cấp 4–5 không kịp hoàn vốn trong 45 ngày | Rào 5 rẻ; Chòi quá cấp 4 lời ít | Bếp chỉ hồi ban ngày, làm sau cùng |

ESTIMATE, vật liệu còn lại cho việc khác, cộng dồn:

| Kinh tế tới | Ngày 25 | Ngày 40 | Ngày 45 |
|---|---|---|---|
| Không xây | 1.620 | 3.120 | 3.620 |
| Lều 2, Lán 1 | **1.902** | 3.808 | 4.442 |
| Cả ba cấp 2 | 1.804 | 3.844 | 4.524 |
| Cả ba cấp 3 | 1.602 | **4.114** | 4.952 |
| Cả ba cấp 4 | 864 | 3.984 | 5.024 |
| Cả ba cấp 5 | 0 | 3.156 | 4.444 |

### 7.2. Trả lời bảy câu

| Câu | Trả lời |
|---|---|
| Có lựa chọn nào? | Sau nền: ba hướng trên, trộn tự do |
| Vì sao chọn? | Theo lối hay đi và kiểu đêm sắp tới |
| Lợi ích | Bảng 7.1 |
| Đánh đổi | Toàn bộ công trình tốn 19.750; bot chỉ có khoảng 4.200 tới ngày 41, nên phải bỏ khoảng ba phần tư |
| Ảnh hưởng hệ khác | Kinh tế → M; phòng thủ → chọn cự thú; nhân vật → đi R, A |
| Khi nào hết giá trị | Kinh tế sau ngày 30; phòng thủ khi rào, đài chạm trần vùng; nhân vật khi vũ khí kịch bậc đang mở |
| Đổi được không | Được, không khoá, không phá. Mất phần vật liệu đã đổ vào, khoảng 3–5 ngày để sang hướng mới (ESTIMATE) |

HYPOTHESIS cần đo ở B4.5: hướng nhân vật có thể trội hướng phòng thủ, vì log cũ cho thấy hero đứng yên thì thua, hero đánh thì giữ được.

### 7.3. Game thôi ép thứ tự

FACT `turtle_guide.gd:32-38`: từ vùng 2, mũi tên vàng ép Lều, Lán, Mỏ trước, rồi chỉ ô đầu tiên đủ tiền theo danh sách cứng; Lò rèn, Lò gạch, Tháp đồng, Tượng Tim **không bao giờ** được chỉ. PROPOSAL (MUST, MD-34): từ vùng 2 mũi tên chỉ tới (1) ô đang góp dở, (2) ô vừa mở chưa xây, kể cả bốn ô bị bỏ quên (đây là chỗ dùng cho đá đang dư), (3) Bàn khi dưới cấp 3. Còn lại chỉ xuống đất. Vùng 1 giữ nguyên để dạy.

## 8. Sáu cự thú

| Con | Vai | Lợi thế ngày | Đêm | Hạn chế | Lý do dùng lại khi có con mới | Đổi nhỏ nhất |
|---|---|---|---|---|---|---|
| Cụ Rùa | khởi đầu, kỷ niệm | – | không có nét | 10 ô; **mất hẳn Tháp đồng** | không có, nói thẳng | sửa lỗi Tháp đồng (MUST) |
| Ma Mút | câu giờ | đuôi gần | quái leo lâu hơn 40%, rung lưng | 8 ô | nhà mạnh về chòi, đài: thêm giờ bắn | giữ |
| Tê Tê | chặn cổng | – | đóng băng cổng đông nhất | cổng tây sát lều | đêm có một cổng rất đông | giữ |
| Ba Sừng Lửa | **ngày dài** | săn thêm 20 giây | bỏng mọi con đang leo | hoàng hôn ngắn 3 giây, khó mẻ cuối | ngày muốn vét, đêm thường | bỏng 9% → 5% mỗi nhịp (đo trước) |
| Rồng Sấm | sét đêm vây | – | sét 3 con mỗi 4 giây | nghẽn khi đông | có đủ ô, kể cả Tượng Tim, cho ba đêm vây | giữ, xem lại ở B5 |
| Hươu Thần | thưởng kết | – | vá lều, rào | chỉ có sau trùm cuối | sau ngày 45: kiểu giữ nhà bền | giữ là phần thưởng kết |

ESTIMATE tĩnh: Ba Sừng gây khoảng 27–35% máu mỗi quái leo, Rồng 13%, Ma Mút 4%, và Ba Sừng còn thêm 20 giây săn. Nó **trội hơn cả con mở sau**. Giảm bỏng của Ba Sừng là SHOULD, chỉ làm sau đo ngắn đêm vùng 4; đo không rõ thì giữ nguyên và chuyển B5. Ý "Rồng chống dơi" đã bỏ: Rồng mở sau ngày 40, khi đó không còn đêm Dơi nào.

Ô đất: công trình xây ở con khác vẫn tác dụng, chỉ không nâng, sửa được khi con đang dùng thiếu ô. Đổi con miễn phí mỗi sáng.

**Không thêm "nét ban ngày" cho cả sáu con trước Alpha:** Ba Sừng cho thấy một nét ngày đủ lớn sẽ quyết định luôn lựa chọn. Để sau góp ý (MD-24).

## 9. Tình huống cụ thể từng vùng

Kho là ví dụ. Giá công trình theo `buildings.json`.

### Vùng 1, ngày 1–5

| Ngày | Tình huống | Lựa chọn | Cái giá | Hôm sau |
|---|---|---|---|---|
| 2 | 20 gỗ, 10 đá; 12 quái **toàn cổng đông** | Chòi / Rào | Chòi giết nhanh nhưng lều hở; Rào chặn nhưng không giết | món kia xây sau một ngày |
| 3 | 30 gỗ, 5 đá, lần đầu chọn đường | R (rương đầu tiên) / M (gỗ) | R đông quái, vẫn thiếu gỗ; M không có đồ | R: hero khoẻ hơn khi cứu Bụp; M: nâng rào hoặc chòi |
| 4 | Bụp trong lồng, ba cổng tối nay | cứu trước / gom trước | cứu trước thì bao ít; gom trước thì gấp giờ | có Bụp, mai lấy Đá Tim |
| 5 | đủ gỗ nâng rào nếu về sớm | về sớm xây / lấy thêm đồ | rào mới đỡ Vua Sừng Đá ngay tối nay | qua vùng 2 |

### Vùng 2, ngày 6–13

| Ngày | Tình huống | Lựa chọn | Cái giá | Hôm sau |
|---|---|---|---|---|
| 7 | đêm **Dơi**, rào 2–3, chòi 2, chuồng vừa xong hoặc chưa | D (Dê, Đà Điểu) nếu đã có chuồng, không thì M / R (mũ); vật liệu vào chòi hay rào? | rào thêm cấp gần như không đỡ dơi | biết rào không cản dơi |
| 8 | gần đủ vật liệu cho Lều 2 hoặc chuồng 2 | D / M | D: lều dân chậm vài ngày; M: Dê, Đà Điểu lùi | M: dân làm sớm hơn; D: có thú đi săn nhanh |
| 10 | 90 gỗ, 60 đá, Cung gần đủ Lõi | R (giáp) / A | A: +2 Lõi, không đồ; R: khoẻ hơn, Cung chậm bậc | A: Cung lên bậc; R: đỡ đêm 11 (46 con) |
| 12 | mai là Thạch Vương, Lều 2 và Chòi 3 cùng dở | D / M | D vào trùm với nhà cũ | M: xong một trong hai trước trùm |

### Vùng 3, ngày 14–25

| Ngày | Tình huống | Lựa chọn | Cái giá | Hôm sau |
|---|---|---|---|---|
| 16 | mai là đêm **Phá Rào**, lên rào cấp 4 cần 105 gỗ | D (Kỳ Nhông, hồi máu) / R (giày) | cả hai lối đều không nhiều gỗ: phải để dành từ kho hoặc mai đi M rồi về sớm | rào kịp hay không |
| 18 | Kho 4, 43 quái tối nay | R / A | A thêm Lõi cho Ống thổi, giáp chưa lên | vũ khí thứ hai lên bậc |
| 21 | đêm **Dơi**, đài 2, chòi 4 | D / M; xây đài hay chòi? Ma Mút hay Tê Tê? | D: lều chịu dơi bằng đồ cũ; M rồi về sớm: kịp một cấp tối nay | 23 lại là đêm Phá Rào, tiền đã tiêu vào đài |
| 24 | mai là Gùm | D / M | D: thêm một thú trước vùng 4; M: thêm một cấp nhà cho trùm | qua trùm dễ hoặc khó hơn |

### Vùng 4, ngày 26–40

Đoạn dễ nhàm nhất: sau ngày 34 không mở gì mới, cùng loại việc, ba cặp đêm trùng. B+ sửa bằng luân phiên, bốn đêm được chỉnh (27, 30, 32, 37), hai khung đường mới, sự kiện đặt ngày cố định.

| Ngày | Tình huống | Lựa chọn | Cái giá | Hôm sau |
|---|---|---|---|---|
| 27 | gỗ gần cạn, đá bắt đầu dư, vừa mở Lò rèn và Lò gạch | gỗ ít ỏi vào Lò rèn (vũ khí) hay Lò gạch (máu lều, rào); R / A | món kia chậm khoảng hai, ba ngày | 30 là đêm Dơi: Lò gạch giúp, Lò rèn giúp mọi đêm |
| 29–30 | mai đêm **Dơi** | 29: D (Giáp Long) / M; 30: R / M | theo thú hôm 29 thì 30 phải bỏ rương để kịp Lò gạch, hoặc chấp nhận lều đau | hai ngày liền một kế hoạch |
| 32 | đang theo Phượng, thiếu gỗ cho tiến hoá giáp | D / M (gỗ) | D: giáp đứng cấp thêm vài ngày; M: Phượng lùi | gỗ là thứ chia cho nhà, đồ và rèn |
| 34 | vừa cứu Gầm, mở Tháp đồng và bậc 7 | R / A | A: bậc 7 sớm; R: trang bị theo kịp | 35 là D / A, tự chọn nhịp |
| 36–37 | mai đêm **Dơi**, dấu Báo Đốm vừa hiện, đá dư nhiều | 36: D / M; 37: R / M | có gỗ thì đá dư thành Tháp đồng kịp tối 37; lấy Báo thì chưa | Tháp đồng dùng tiếp đêm 38–39 (62–66 quái) |
| 39 | mai là Hoả Gầm, 66 quái tối nay | D / M; về sớm sửa nhà? | D: vào trùm với nhà cũ | nhà hỏng tối nay phải sửa bằng đồ của sáng mai |

### Vùng 5, ngày 41–45

| Ngày | Tình huống | Lựa chọn | Cái giá | Hôm sau |
|---|---|---|---|---|
| 41 | đêm nhẹ, vừa mở Tượng Tim | D (Hươu Con) / R; góp Tượng Tim hay nâng đài | mỗi thứ chỉ còn 4 đêm để dùng | Tượng Tim sớm lợi cho cả ba đêm vây |
| 42 | cơ hội cuối trước đêm vây | D (Ba Sừng Con) / R | thú chỉ giúp ban ngày; đồ giúp cả ba đêm | sau 45 vẫn săn được con bỏ lại |
| 43 | một lối; 58 quái, đêm **Phá Rào**, rào vừa hỏng | Rồng / Ba Sừng / Tê Tê; về sớm sửa rào? | đổi con là đổi ô nâng, sửa được | nhà hỏng mang sang đêm 44 |
| 44 | mai là trận cuối | tiêu hết vật liệu vào rào hay đài; săn thêm hay về | không còn lý do để dành | quyết định đêm 45 |

## 10. Bảy câu hỏi cho mỗi lựa chọn chính

| Lựa chọn | Vì sao chọn | Lợi | Đánh đổi | Chạm hệ nào | Hết giá trị | Đổi được? |
|---|---|---|---|---|---|---|
| D/R/A/M mỗi ngày | thiếu gì nhất, đêm nào tới | đúng thứ thiếu | bỏ loại kia ngày đó | mọi hệ | xem 3.1 | mỗi ngày |
| Về sớm hay săn tới chuông (HYPOTHESIS) | đêm nay có tên, nhà hỏng | công trình kịp đêm | bớt đồ | công trình, đêm | khi bao đã đầy, lúc đó ai cũng về | mỗi ngày |
| Vật liệu vào món nào | kiểu đêm mai, thứ đang mở | một công trình | món kia chậm 2–3 ngày | đêm, vũ khí, đồ | chạm trần | mỗi ngày |
| Mẻ cuối | bao ít, thú nhanh | 20–30 món | 30% chuyến | thú, kho | khi dư vật liệu | mỗi ngày |
| Cưỡi con nào | việc hôm nay | tốc, giáp, húc, gom | mỗi con mạnh một mặt | farm, mục tiêu | con bậc 1 thường | mỗi sáng, miễn phí |
| Theo dấu con nào | vai đang thiếu | con đó | con khác lùi | chuồng, bản đồ | đủ 14 | từ sáng hôm sau |
| Cự thú nào | kiểu đêm, ngày dài | nét đêm | ô nâng, sửa | đêm, làng | Cụ Rùa | mỗi sáng, miễn phí |
| Hướng xây | lối hay đi | 7.1 | ba phần tư còn lại | vật liệu, đêm | chạm trần | 3–5 ngày |
| Vũ khí thứ hai | bầy hay trùm | linh hoạt | Lõi, Vỏ Sò | A, bàn chế tạo | kịch bậc | đổi tay miễn phí |

## 11. Phân loại từng tính năng

| Tính năng | Xếp loại | Vì sao |
|---|---|---|
| Bảo vệ bản lưu hỏng hoặc version lạ | **MUST BEFORE ALPHA** | có thể mất cả chiến dịch |
| Lỗi P1 (mất thắng, nhân Ngọc, tắt gói giả, Tháp đồng Cụ Rùa) | **MUST** | luật Alpha |
| Dấu chân 14 thú; cờ chọn tay; cấp thú chung; thú chở 12/12 và Lõi mốc | **MUST** | thuần hoá là yêu cầu Alpha |
| Luân phiên D/R/A/M, luật thưởng theo loại, thẻ mới | **MUST** | xoá lối trội tuyệt đối |
| Hạn 1 rương gỗ mỗi ngày; cửa hàng bớt gỗ, đá | **MUST** | không có thì R và M vô nghĩa |
| 4 hình đường; tên nơi đến | **MUST** | hành trình khác nhau |
| Đo ngắn đêm có tên; sửa ba cặp đêm trùng; câu thoại buổi sáng | **MUST** | trụ cột ngày–đêm phải có câu trả lời trước khi viết code |
| Đêm có tên và icon | **MUST nếu đạt cửa 2.4**, không đạt thì bỏ | chưa chứng minh |
| Dạy chơi không chữ; Endgame tối thiểu; test 45 ngày | **MUST** | như phương án B |
| Mở chọn đường 41–42 | **MUST** | vùng 5 không có lựa chọn nào |
| Mẻ cuối chuông | SHOULD | cần người chơi thử |
| Mũi tên không ép thứ tự, chỉ cả bốn ô bị bỏ quên | **MUST** | không có thì đá dư không có chỗ dùng |
| Dê Núi khai thác | SHOULD | rẻ, tăng quyền chọn |
| Bỏng của Ba Sừng | SHOULD | chỉ sau đo ngắn |
| Sự kiện chỉ đắp một lối, ngày cố định ở vùng 4; Sổ bộ lạc; khung đường thứ 5; cảnh quanh lưng | SHOULD | nhịp, cắt được |
| Vai thú thành nhãn, nét ngày cự thú, luật farm từng vùng, biến thể vũ khí, đặc sản trùm, thử thách, mỗi bản lưu một hành trình, dấu thú cộng cấp | AFTER ALPHA FEEDBACK | chưa chứng minh giá trị |
| Số thưởng, giá rương, giá nâng thú chung, chuồng cấp 4–5, sét của Rồng, sức kéo của dân, cân lại đêm | B5 BALANCE | cần đo |
| Ghim ô trang bị; "xa/gần" trên thẻ; icon cổng ở đêm thường; điểm khám phá riêng; Dê giảm sát thương tro | OPTIONAL / DROP | lựa chọn giả hoặc trùng |

## 12. Chưa biết, phải kiểm

1. Đêm có tên có khác thấy được không (cửa 2.4).
2. Người chơi thật chọn lối nào; có ai về sớm để xây không.
3. Quái ban ngày cuối game có còn là cái giá của R, A không: log bot đi lối dữ gục 0 lần. Nếu không thì R, A chỉ còn giá "bỏ loại kia".
4. Ba hướng làng có qua chiến dịch ngang nhau không.
5. Mọi số đêm đều từ trước B3.2.
6. R có thường bị đổi thành M vì đồ chờ tiến hoá không.
7. Với gỗ là thứ nghẽn, người chơi có thấy đá dư là lãng phí không; Lò gạch, Tháp đồng, Lò rèn có hút hết không.
