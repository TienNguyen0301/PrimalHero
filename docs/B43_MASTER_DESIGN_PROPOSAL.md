# B4.3.1 — Beastback: đề xuất thiết kế tổng thể

Ngày 29/12/2026. Baseline: `65bcf4a60535d7fd66f05ba711243eef577dba67`. **Trạng thái: PROPOSAL, chờ duyệt. Chưa sửa gameplay, dữ liệu, save hay asset nào.**

Tổng hợp từ sáu báo cáo trong [docs/b43/](b43/): [A bản đồ](b43/WORLD_MAP_ANALYSIS.md), [B farm](b43/FARMING_AND_GAMEPLAY_ANALYSIS.md), [C vật phẩm](b43/ITEMIZATION_ANALYSIS.md), [D thú](b43/MOUNT_AND_BEAST_ANALYSIS.md), [E kinh tế](b43/ECONOMY_AND_PROGRESSION_ANALYSIS.md), [F rủi ro](b43/QA_AND_RISK_ANALYSIS.md).

Nhãn: **FACT** đã đọc thấy trong code hoặc dữ liệu · **ESTIMATE** ước tính · **HYPOTHESIS** cần kiểm chứng · **PROPOSAL** đề xuất chưa duyệt. Giai đoạn này **không chạy Godot**; exploit chỉ lần theo code, chưa tái hiện; số thời lượng lấy từ log bot cũ, không phải người chơi.

## 0. Tóm tắt cho người duyệt

1. **Đề xuất phương án B:** mỗi ngày săn có đúng một thứ đáng tìm, và mỗi lần chọn đường là một câu hỏi thật: **"hôm nay lấy rương hay tìm thú?"**
2. **Thuần hoá:** 7 con vẫn đến theo cốt truyện, **14 con phải lần theo dấu chân, giải cứu và dắt về**. Không may rủi, lỡ hôm nay thì mai còn.
3. **Chống lặp bản đồ bằng dữ liệu**, không sinh ngẫu nhiên sâu: thêm khung đường, mỗi ngày có tên nơi đến.
4. **Trước Alpha không thêm** độ hiếm, dòng phụ, bộ trang bị, biến thể vũ khí, loại tiền mới. Biến thể vũ khí là ứng viên đầu tiên sau khi leader góp ý.
5. **Năm việc phải sửa trước Alpha:** mất chiến thắng cuối game khi lều sập sau lúc trùm chết; lỗ nhân Ngọc; thú tự đổi sang con chậm hơn; lợi thế Dê Núi không có tác dụng; **gói nạp đang cho Ngọc miễn phí không giới hạn** (cổng thanh toán giả luôn báo thành công).
6. **Endgame có trong Alpha ở mức tối thiểu:** không ngõ cụt sau ngày 45, có Sổ bộ lạc để đếm thứ còn thiếu.
7. Có **26 quyết định** ở mục 8. Chín quyết định phải chốt trước khi viết code: MD-01, 02, 04, 05, 14, 15, 17, 21, 26.
8. Bản này đã qua một lượt review Opus: 13 nhận xét, xử lý đủ ([biên bản](b43/REVIEW_MASTER_DESIGN.md)).

## 1. Các nhận định ban đầu: đúng tới đâu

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

## 2. Product Vision

### 2.1. Bản sắc

**Beastback: bộ lạc sống trên lưng một con thú khổng lồ đang đi.** Ban ngày nhảy xuống săn, tối trèo lên giữ nhà. Ba thứ làm game khác game sinh tồn hay game thủ thành thông thường:

| Trụ | Nghĩa trong game |
|---|---|
| **Nhà biết đi** | Làng nằm trên lưng cự thú; đổi vùng là đổi cự thú, làng đi theo nguyên vẹn |
| **Chuông về** | Mỗi buổi săn có hạn; đi thêm một chút hay về ngay là căng thẳng chính của ban ngày |
| **Thú là bạn đồng hành** | Cự thú chở làng, thú cưỡi theo mình đi săn; cả hai được cứu và thuần hoá, không mua |

### 2.2. Người chơi và trải nghiệm mục tiêu

- Chơi một tay, màn dọc, phiên 10–20 phút (4–8 ngày trong game). Tự đánh, chỉ kéo để chạy.
- Cảm giác cần có: *"hôm nay mình đi tìm cái này"*, rồi *"đêm nay nhà mình đứng vững"*.
- Một ngày 2–3 phút. Chiến dịch lượt đầu 2,5–3,5 giờ (HYPOTHESIS; bot chơi thuần khoảng 100 phút).

### 2.3. Core loop (một ngày)

```
Sáng trên lưng ──> Chọn nơi xuống ──> Săn, gom ──> Tìm điểm đáng tìm ──> Chuông: về hay tham?
 (xây, nâng cấp,     (rương hay          (đầy bao,      (dấu chân, rương,         │
  chọn thú theo dấu)  thú?)               đủ việc)       mạch quý, đầu đàn)        v
       ^                                                              Đêm giữ nhà trên lưng
       └────────────── cự thú đi tiếp sang nơi mới có tên <───────────────┘
```

### 2.4. Meta loop

| Vòng | Dài | Mục tiêu | Phần thưởng thay đổi cách chơi |
|---|---|---|---|
| Một ngày | 2–3 phút | Một điểm đáng tìm | Một con thú, một món đồ biết trước, hoặc nhiều gỗ đá |
| Một vùng | 5–15 ngày | Cứu một người, bắt thú của vùng, hạ trùm | Cự thú mới, vũ khí mới, công trình mới |
| Chiến dịch | 45 ngày | Đưa bộ lạc tới Đất Xanh | Hươu Thần, làng hoàn chỉnh |
| Sau chiến dịch | mở | Điền đầy Sổ bộ lạc, rồi thử thách | Trang trí, danh hiệu; **không tăng trần sức mạnh** |

### 2.5. Động lực chơi lâu

1. **Còn thiếu gì** thấy được: Sổ bộ lạc đếm thú, vũ khí, công trình, cự thú.
2. **Tự chọn mục tiêu:** chạm con thú chưa có để theo dấu nó.
3. **Nơi mới mỗi ngày:** tên, hình đường và điểm đáng tìm thay đổi.
4. **Đêm là bài kiểm tra** của những gì vừa gom.

Không dùng: thanh năng lượng, chuỗi đăng nhập bị phạt khi đứt, may rủi để qua cốt truyện, bán sức mạnh để qua màn.

## 3. Các hệ thống liên kết với nhau

| Hệ thống | Lý do tồn tại | Nhận từ | Đưa cho |
|---|---|---|---|
| **Di cư** | Lý do mỗi ngày là một nơi khác | Trùm vùng bị hạ | Vùng, cự thú, nhóm thú mới |
| **Map** | Sân khấu cho lựa chọn ban ngày | Vùng, ngày, lối | Vị trí điểm đáng tìm, tỉ lệ gỗ đá, cụm quái |
| **Farm** | Đổi thời gian lấy vật liệu | Map, thú (tốc độ) | Gỗ đá cho công trình, Vỏ Sò cho nâng cấp |
| **Quái** | Cái giá của mỗi điểm đáng tìm | Vùng | Đồ rơi, Lõi Thú (từ đầu đàn) |
| **Vũ khí** | Cách đánh | Mốc cốt truyện, bàn chế tạo, rương lối dữ | Tốc độ dọn quái ban ngày, sức giữ đêm |
| **Trang bị** | Sức chịu của hero | Rương (biết trước ô nào), đầu đàn | Dám đi lối dữ, sống qua đêm trùm |
| **Thú cưỡi** | Công cụ **ban ngày**: nhanh, húc, giáp | Cốt truyện (7), dấu chân (14) | Đi xa hơn trước chuông → gom nhiều hơn |
| **Cự thú** | Công cụ **ban đêm** và là nhà | Trùm vùng | Kỹ năng giữ đêm, chỗ xây |
| **Dân làng** | Mặt người của bộ lạc | Cứu ở ngày giữa vùng | Gom đồ, hero phụ, mở công trình |
| **Công trình** | Biến vật liệu thành sức giữ đêm | Gỗ đá | Phòng thủ; chuồng (điều kiện dấu chân) |
| **Kinh tế** | Buộc phải chọn thứ tự | Farm, đêm | Gỗ đá thiếu có chủ ý; Vỏ Sò dư cuối game cần chỗ tiêu (B5) |
| **Đêm** | Kiểm tra sự chuẩn bị | Công trình, vũ khí, cự thú | Thưởng đêm, quyền đi tiếp |
| **Tiến trình** | Mở từng thứ một | Ngày và cờ cốt truyện | Nhịp học |
| **Endgame** | Lý do ở lại | Sổ còn trống | Mục tiêu tự chọn |

**Hai đường nối đang đứt và cách nối (PROPOSAL):**

- *Thú không gắn với săn.* Nay chuồng lên cấp là thú tự đến. Đổi thành: chuồng lên cấp → **có dấu vết** → phải đi tìm. Công trình, map, quái và thú thành một chuỗi.
- *Lối dữ chỉ là "khó hơn, nhiều hơn".* Đổi thành hai loại phần thưởng khác nhau (mục 4.2).

## 4. Thiết kế thống nhất (phương án B)

### 4.1. Luật chung: một điểm đáng tìm mỗi lối, mỗi ngày

A, B, C, D cùng muốn đặt thêm một thứ vào mỗi ngày săn. Cộng cả bốn thì vỡ kinh tế và rối màn hình. Vì vậy dùng **một ô duy nhất**, tên trong code là `HuntPoi`:

| Loại | Người chơi làm gì | Được gì | Nguồn đồ |
|---|---|---|---|
| **Dấu chân** | Nhặt 3 vết, hạ bầy canh, dắt thú về | Một thú cưỡi và một món trang bị | Không cộng gỗ đá, không Lõi; bầy canh là cụm quái có sẵn |
| **Rương** (đang có ở lối dữ) | Tới mở | Vũ khí hoặc Lõi Thú, trang bị | Giữ nguyên như nay |
| **Mạch quý** | Đập một mỏ lớn, đứng lâu hơn | Gỗ đá tập trung | **Lấy bớt từ 24 mỏ nhỏ**, tổng ngày không đổi |
| **Đầu đàn** | Hạ con đầu đàn có địa chỉ | Như lợn đầu đàn nay | **Thay** lợn đầu đàn giữa ngày, không thêm con thứ hai |

Luật đặt:

- Không có điểm mới vào ngày trùm, ngày cứu người, lượt chuẩn bị thêm, ba đêm cuối.
- Ngày có lái buôn hoặc làng hoang: sự kiện **chiếm** ô này, dấu chân lùi sang hôm sau.
- Điểm có mũi tên và icon mép màn như Đá Tim hiện nay. Không thêm nút, không thêm chữ, không thêm màn.
- Bỏ qua không bị phạt.
- **Từ ngày 46** lối an toàn hiện cũng có rương. Ngày nào có dấu chân thì bỏ rương ở lối đó, để vẫn là một điểm mỗi lối.

### 4.2. Chọn đường: rương hay thú?

| | Lối an toàn | Lối dữ |
|---|---|---|
| Hiện nay | Ít quái, ít đồ, không có gì để tìm | ≥1,35 lần máu quái, ≥1,5 lần gỗ đá, có rương (FACT) |
| **Đề xuất** | **Dấu chân** (ngày có dấu); nếu không thì mạch quý hoặc đầu đàn | Giữ nguyên, rương **ghi trước ô trang bị bên trong** |

Đây là điểm Lead chọn khác báo cáo D và E (cả hai đặt dấu chân ở lối dữ). Lý do: lối dữ đã có rương và nhiều đồ hơn; thêm thú vào đó thì lối an toàn vô nghĩa. Tách ra thì ngày nào cũng có cái phải bỏ. **HYPOTHESIS:** người chơi sẽ chia đều hai lối; cần người chơi thử ở B4.5. Nếu quá lệch, vị trí dấu chân đổi được bằng dữ liệu.

**Cái giá phải nói rõ:** rương lối dữ cho vũ khí hoặc 1 Lõi Thú, trang bị, 12 gỗ, 12 đá và Vỏ Sò; lối dữ còn có gỗ đá gấp ≥1,5 lần. Thú lại không dùng ban đêm. Vậy người mải săn thú sẽ **yếu hơn vào ban đêm**. Đây là rủi ro sản phẩm lớn nhất của phương án B. Đề xuất bù: cứu được thú thì nhận thêm **một món trang bị ngang rương**, nhưng không có Lõi và không thêm gỗ đá (MD-25). Tổng thu một ngày vẫn không vượt ngày đi lối dữ, nên không tạo trần kinh tế mới. Mốc `.7` phải so ba kiểu chơi: luôn an toàn, luôn dữ, xen kẽ.

**Rương ghi trước ô (Lead tự thêm):** mỗi sáng, sau quà chuồng và trước khi lưu, game gọi luật chọn ô hiện có một lần rồi ghi lại; thẻ chọn đường hiện icon mũ, giáp, giày hoặc bùa. Giữ nguyên ưu tiên "ô thiếu trước, ô thấp cấp sau", không thêm nguồn; tải lại vẫn ra ô đó. Nếu tới lúc mở mà ô ấy đã đầy cấp thì chọn lại, để đồ không biến thành Vỏ Sò.

### 4.3. Bản đồ và di cư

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

### 4.4. Thuần hoá thú

**Chia 7 và 14.** Dữ liệu hiện tại đã chia sẵn: 7 con chỉ cần chuồng cấp 1 hoặc cờ cốt truyện, 14 con cần chuồng cấp 2 trở lên (FACT, `mounts.json`).

| Nhóm | Con | Cách có |
|---|---|---|
| **Cốt truyện (7)** | Lợn Gai, Gấu Băng, Tê Giác Con, Cáo Than, Trâu Nham Thạch, Nghê Ngọc, Ma Mút Con | Như nay: đến cùng người được cứu hoặc sau trùm. Người chơi luôn có thú để đi tiếp |
| **Dấu chân (14)** | Dê Núi, Đà Điểu Lá, Thằn Lằn Gió, Linh Cẩu Xương, Chim Mỏ Sọ, Kỳ Nhông Pha Lê, Linh Dương Sấm, Ngựa Vằn Sét, Phượng Đất, Giáp Long Lửa, Báo Đốm Ngọc, Công Cổ, Hươu Thần Con, Ba Sừng Con | Đủ chuồng và cờ → **có dấu vết** → tìm, cứu, dắt về |

Vì sao đáng tìm: ở 6 trong 7 bậc có cả hai nhóm, con nhanh nhất là con phải tìm (ví dụ bậc 4: Linh Dương 1,34 so với Tê Giác 1,18), và phần lớn có lợi thế riêng. Không cần tăng chỉ số để tạo động lực.

**Một lần săn:** sáng thấy icon móng trên thẻ lối an toàn → xuống đất, mũi tên chỉ vết đầu → chạy qua 3 vết → con thú trong lồng, có bầy canh → hạ hết, lồng vỡ → thú chạy theo → tự lên lưng trước khi hết hoàng hôn là có.

- Chỉ làm **một kiểu "Cứu"** trước Alpha. Model thú đã đóng sẵn yên, nên "bị quái bắt" hợp lý hơn "thú hoang". Kiểu "Dụ" và "Đuổi" để sau.
- Về trễ hoặc gục (bị chim cõng về): thú ở lại, mai còn dấu. Không mất vĩnh viễn, không quay may rủi. Luật này **khác** cứu người hiện nay (về trễ vẫn tính là cứu được), nên code phải phân biệt hai đường lên lưng.
- Bắt được rồi tắt app trước sáng: mất lượt đó, dấu vẫn còn, giống mọi đồ khác trong ngày.
- **Chọn con để theo dấu:** tab Thú, chạm con chưa có. Không chọn thì theo con bậc thấp nhất.
- Con chưa bắt vẫn còn dấu ở vùng sau và sau ngày 45.

**Nhịp có đủ không?** Có 28 ngày đặt được dấu (26 ngày chọn đường từ ngày 7, cộng ngày 41–42) cho 14 con. Kết quả phụ thuộc người chơi chọn lối nào. ESTIMATE bằng phép thử ngẫu nhiên trên lịch, giả định đủ cấp chuồng, đã trừ ngày lái buôn và làng hoang:

| Khi có dấu, người chơi đi tìm thú | Bắt được 90% số lần | Bắt được 70% số lần |
|---|---|---|
| Luôn luôn | 13,8 con | 13,3 con |
| 3 trên 4 lần | 13,7 | 12,3 |
| Một nửa | 11,6 | **9,2** |
| 1 trên 4 lần | 6,8 | 5,3 |

Tức là **nhiều người chơi có thể chưa đủ 21 con ở ngày 45**; phần thiếu trở thành mục tiêu sau chiến dịch. Đủ bộ cần khoảng 13–17 lượt lối an toàn. Săn cả 20 con như báo cáo D đề nghị thì quá chật (F đã phản đối).

**Kèm theo:**

- Hạ yêu cầu chuồng cấp 4–5 của 8 con xuống 3. Bot chưa bao giờ xây quá cấp 3 trong bộ số B4.
- **Tự cưỡi** và nút "Mặc tốt nhất" dùng **chung một luật so**: con nào nhanh hơn rõ (tốc độ thật, tính cả cấp, chênh trên 0,02) thì hơn; ngang nhau thì con bậc cao hơn. Con không được tự cưỡi thì hiện huy hiệu "mới". Hệ quả: có Cáo Than rồi thì Trâu, Nghê, Ma Mút không tự thay vào; ai thích húc mạnh, giáp dày thì tự chọn.
- Dê Núi: đổi lợi thế thành giảm sát thương vệt tro, dung nham (lợi thế hiện tại không có gì để chống).

### 4.5. Vũ khí, trang bị

| Trước Alpha | Sau góp ý Alpha (B4.6) | Không làm |
|---|---|---|
| Giữ 6 loại × 8 bậc, 4 ô × 8 bậc, viền màu = bậc | **Biến thể vũ khí:** đổi hình và một nội tại, dùng chung cấp, không mạnh hơn hẳn; mở bằng mốc săn, không may rủi | Độ hiếm, dòng phụ ngẫu nhiên, bộ 2/4 món |
| Rương lối dữ ghi trước ô | Đặc sản theo trùm, vùng | Ghép đồ (trái quyết định cũ) |
| | Linh vật trang bị nếu biến thể được thích | Bậc 9, tiền tệ mới |

Vì sao hoãn biến thể dù bạn từng muốn nhiều vũ khí hơn: phần chiến đấu sau B3.2 **chưa có số đo đêm nào**, nên chưa thể kiểm "không mạnh hơn hẳn". Đây là lựa chọn về thứ tự, không phải bỏ. Có sẵn model đời cũ kèm tư thế cầm để làm vỏ biến thể (chưa xem lại hình).

### 4.6. Sự kiện, mục tiêu, nhịp mở

- **Sự kiện mở từ ngày 10** thay vì 18, vẫn chỉ rơi vào ngày chọn đường nên luôn báo trước. Số lần kỳ vọng tăng từ 5,7 lên 7,3 (ESTIMATE).
- **Việc ngày thứ ba** gắn với điểm đáng tìm ("mở rương", "tìm dấu chân"). Không tăng số việc, không tăng thưởng.
- **Không dời mốc mở khoá** ở ngày 6, 14, 26; chỉ dời **lời giới thiệu** thứ phụ sang một, hai ngày sau. Dời mốc thật đụng nhiều test, để B5.

### 4.7. Dạy chơi không dùng chữ

Bạn đã chốt ngày 25/12/2026 là không hiện dải chữ hướng dẫn, nên đề xuất bật lại câu chữ của E bị loại. Kênh dạy: bàn tay kéo ở lần đầu, mũi tên, icon, huy hiệu ở cột nút, **lời thoại nhân vật** buổi sáng.

| Lúc | Dạy | Bằng |
|---|---|---|
| Ngày 1 | kéo, tự đánh, góp gỗ, chuông | bàn tay, mũi tên, tiếng chuông |
| Ngày 3 | chọn đường | hai thẻ, icon |
| Ngày 6 | cự thú mới, tiến hoá | thoại Bụp, huy hiệu |
| Ngày 7–8 | dấu chân đầu tiên (**chắc chắn là Dê Núi hoặc Đà Điểu**, bầy canh yếu) | một câu thoại, mũi tên, icon móng |
| Lần đầu đủ điều kiện | lò rèn, đổi cự thú, điểm kỹ năng | một câu thoại mỗi thứ, một lần |

Ẩn "Ưu đãi" và "Nạp" tới khi hạ trùm đầu.

### 4.8. Endgame

Khung: **Đất Xanh là nhà, hành trình thành những chuyến đi săn.**

| Đợt | Nội dung |
|---|---|
| **Trước Alpha (tối thiểu)** | Thoại "đã tới nơi, từ nay sống tự do"; đồ mọc ngày 46+ ngang vùng 5; thưởng đêm không tăng mãi; dấu chân các con còn thiếu vẫn hiện; chạy thử ngày 46–55 không lỗi. **Nên có:** Sổ bộ lạc một trang trong màn Bản đồ (thú x/21, vũ khí x/6, công trình x/14, cự thú x/6) |
| **Sau góp ý (B4.6)** | Đêm thử thách có luật riêng (chỉ một cổng, không rào…), mỗi thử thách hợp một cự thú khác để cả 6 con có việc; chuyến du hành về vùng cũ; đầu đàn hiếm; thưởng trang trí |
| **Sau B5** | Hành trình mới, Đêm vô tận. Kịch bản đã hứa nhưng **chưa có code nào** |

### 4.9. Thương mại

Không cổng trả tiền, không năng lượng, không may rủi để qua cốt truyện, không món độc quyền trả tiền có chỉ số. Nguồn thu chính là trang trí. Hiện cửa hàng **đang bán** sức mạnh tuỳ chọn (gói tân thủ +9 cấp, Ngọc đổi Vỏ Sò, rương pha lê): cần chủ dự án quyết ở MD-20.

**Riêng bản Alpha (bắt buộc):** cổng mua hàng là bản giả, bấm là nhận, không trừ tiền; ba gói Ngọc mua lại không giới hạn và Ngọc đổi ra Vỏ Sò được. Để nguyên thì leader có tài nguyên vô hạn, trái luật "không cấp thêm tài nguyên". Chỉ ẩn tới trùm đầu là **chưa đủ**: phải tắt mua gói trong bản Alpha (MD-26).

## 5. Ba phương án tổng thể

- **A. Tối thiểu:** sửa lỗi, tắt mua gói giả, 2 khung đường, tên nơi, dạy chơi, Endgame không ngõ cụt. Không có thuần hoá.
- **B. Vừa (đề xuất):** A cộng khung điểm đáng tìm, thuần hoá 14 con, chọn đường "rương hay thú", sự kiện sớm, Sổ bộ lạc.
- **C. Sâu:** B cộng biến thể vũ khí, độ hiếm, dòng phụ, vai thú, luật farm riêng từng vùng, nét ngày cự thú, đêm thử thách, du hành, sinh map sâu.

| Tiêu chí | A | **B** | C |
|---|---|---|---|
| Độ thú vị | Đỡ lặp, vẫn chạy quanh nhặt | Mỗi ngày có đích và có cái phải bỏ | Cao nhất nếu làm trọn |
| Chiều sâu | Thấp | Vừa | Cao |
| Khác biệt | Như nay | Thuần hoá gắn với làng biết đi | Cao, nhưng độ hiếm và dòng phụ giống nhiều game khác |
| Giữ chân | Yếu sau ngày 45 | Vừa: sưu tầm, mục tiêu tự chọn | Tốt nhất |
| Chi phí phát triển | Nhỏ | Vừa | Rất lớn |
| Chi phí asset | 0 | 1 hình vết chân, 1–2 icon | Nhiều icon, UI, có thể thêm model |
| Độ phức tạp UI | Không đổi | Thêm icon trên thẻ, một trang sổ | Kho đồ, so sánh, phân giải |
| Hiệu năng mobile | Như nay | Thêm tối đa 1 thú động | Rủi ro, chưa có số nền |
| Rủi ro kỹ thuật | Thấp | Vừa (chuyển đổi save cho thú) | Cao (đổi mô hình kho đồ) |
| Khối lượng cân bằng | Rất ít | Ít đến vừa: giữ tổng đồ và trần sức mạnh, nhưng phải kiểm sức đêm của người săn thú | Đo lại gần như toàn bộ B1–B4 |
| Đạt yêu cầu ALPHA 1? | **Không:** thiếu thuần hoá | **Có** | Có |
| Thời gian dự kiến tới Alpha (phần làm B4.3.2) | 5–8 giờ | 12–20 giờ | Chưa ước được |

Giờ làm là **ESTIMATE, độ tin thấp**: thời gian Lead và agent viết code, chạy test trên máy hiện tại; không gồm chờ duyệt, chơi thử, B4.4, B4.5. Cơ sở: khoảng cách giữa các mốc commit trước đây (B4.1 khoảng 73 phút, B4.2 khoảng 27 phút, bốn sửa đổi B3.2 kèm test khoảng 50 phút).

**Đề xuất B.** A không đủ cho Alpha. C làm mất giá trị toàn bộ số đã đo và đoán trước điều leader chưa góp ý. B dùng gần hết code có sẵn (lồng cứu người, vật phẩm đặc biệt, mũi tên, cụm quái) và mở đường cho phần đáng giá nhất của C sau Alpha.

## 6. Mô phỏng trải nghiệm (thiết kế, chưa phải kết quả đo)

| Mốc | Có gì | Làm gì | Đang hướng tới | Vì sao chơi tiếp |
|---|---|---|---|---|
| **5 phút đầu** | Ná, lều, bàn chế tạo trên lưng Cụ Rùa | Xuống bìa rừng, chặt cây, nghe chuông chạy về, giữ đêm đầu, xây được thứ đầu tiên | "Nhà mình đứng vững" | Thấy làng mọc lên trên lưng thú; sáng mai là nơi khác |
| **Ngày 1** | Đêm đầu chỉ có thằn lằn đá | Học kéo, gom, về đúng giờ | Đủ gỗ dựng bàn, chòi | Ngày mai có Lao |
| **Ngày 3** | Lao, chòi, rào; hai lối mở ra | Chọn đường lần đầu; đồ cự thú đầu tiên | Cứu Bụp ngày 4 | Lựa chọn đầu tiên có hậu quả |
| **Ngày 5** | Bụp, trang bị đủ ô | Vào Vực Đá Tim, lấy tim, đánh Vua Sừng Đá | Qua trùm đầu | Thắng trùm, Ma Mút tới |
| **Ngày 10** | Ma Mút, Cung, Lợn Gai; Gấu Băng vừa tới cùng Mèo; có thể đã bắt được Dê Núi hoặc Đà Điểu | "Rương ghi giáp ở Rừng pha lê, hay dấu Thằn Lằn Gió ở Hồ pha lê?" Sự kiện đầu có thể tới | Thạch Vương ngày 13; con thú nhanh nhất vùng | Mục tiêu tự chọn, thấy còn bao nhiêu con |
| **Ngày 20** | Tê Tê, Ống thổi, Vèo, Cáo Than | Săn Phượng Đất, nâng Bếp và Đài; tro rơi | Gùm ngày 25 | Nhiều cách đánh; làng đông người |
| **Ngày 30** | Ba Sừng, Nỏ, Lò rèn | Giữa vùng dài nhất: tên nơi, khung đường, sự kiện đổi luân phiên để không nhàm | Cứu Gầm ngày 33, Tháp đồng | **Đoạn dễ nhàm nhất (27–39)**; nếu còn sức, ưu tiên nội dung vào đây |
| **Ngày 40** | Vũ khí bậc 7, đồng minh, Báo Đốm hoặc Công | Đánh Hoả Gầm ở Tim Núi Lửa | Sang Đất Xanh | Trùm lớn nhất, cảnh đổi từ đỏ sang xanh |
| **Ngày 45** | Rồng, Tượng Tim, bậc 8 | Đêm thứ ba trong ba đêm vây | Giữ được Đất Xanh | Kết truyện; Hươu Thần tới |
| **Sau 45** | Làng gần xong, Sổ bộ lạc còn ô trống | Bắt thú còn thiếu, xây nốt | Đầy sổ; sau Alpha: đêm thử thách | Biết rõ còn thiếu gì, không bị đuổi theo số |

## 7. Roadmap B4.3.2

### 7.1. Thứ tự và phụ thuộc

```
.0 Nền ──> .1 Sửa lỗi ──┬──> .2 Bản đồ ────────────┐
                        └──> .3 Thuần hoá ──> .4 Điểm luân phiên ──┬──> .5 Dạy chơi ──┐
                                                                   └──> .6 Endgame ───┴──> .7 Tích hợp ──> B4.4
```

`.2` và `.3` chỉ song song được **sau khi `.0` đã đưa phần chung vào**: luật sở hữu thú trong `tribe.gd`, `progress.gd` và điểm neo mẫu trên bố cục hiện có. Còn lại tuần tự. Nếu cách ly asset không thành (MD-21), tất cả làm tuần tự.

### 7.2. Milestone

| | **.0 Nền** | **.1 Sửa lỗi** |
|---|---|---|
| Mục tiêu | Mọi việc sau có chỗ gắn, có mốc so | Alpha không mất thắng, không nhân Ngọc |
| Phạm vi | Khung và chữ ký hàm (7.3); **luật sở hữu thú** (`mount_cond`, `mounts`, `tame`, `trail_*`) và chuyển đổi save; điểm neo mẫu trên 5 bố cục cũ; `XDG_DATA_HOME` riêng cho mỗi agent; thử cách ly asset; **test 45 ngày trên bản đồ hiện tại**; đo hiệu năng làm mốc | Lều sập sau khi trùm cuối chết; nhân Ngọc; luật so thú; Dê Núi; công tắc tắt mua gói cho Alpha. Sửa số gỗ đá hiển thị trên thẻ |
| Agent | Lead (Opus) | 1 agent Sonnet |
| File sở hữu | `save_store.gd`, `data_db.gd`, `ph_test.sh`, `hunt_map.gd`, `hunt_poi.gd` (khung), **tạm giữ `tribe.gd`, `progress.gd`** | `progress.gd`, `mount_perk.gd`, `mounts.json`, `hazard.gd`, `route_screen.gd`, `services.gd`, `shop_screen.gd`, `offer_screen.gd`; móc trong `turtle_world.gd` do Lead chèn |
| Phụ thuộc | Duyệt MD-01, 02, 04, 05, 14, 15, 17, 21, 26 | .0 |
| Test | `test_b43_save`, `test_b43_map` (bản nền) | `test_b43_exploit` |
| Nghiệm thu | 16 bản lưu mẫu nạp không mất gì; `schema_version` vẫn 3; có số FPS, draw call ngày 5, 25, 40, 45 | Kịch bản nhân Ngọc không còn lời; trùm chết trước thì thắng; bản Alpha không nhận được gói nào; regression xanh |
| Khối lượng | M (1,5–2,5 giờ) | S (0,5–1 giờ) |
| Rủi ro | Test 45 ngày có thể lộ lỗi bản đồ có sẵn | Phải đổi kỳ vọng test, xem 7.3b |
| Rollback | Gỡ commit; khoá mới bị bản cũ bỏ qua an toàn | Gỡ từng commit, mỗi lỗi một commit |

| | **.2 Bản đồ** | **.3 Thuần hoá** |
|---|---|---|
| Mục tiêu | Mỗi ngày một nơi khác | Thú là thứ mình tìm được |
| Phạm vi | 2 khung bắt buộc, 2 khung nên có; trọng tâm đồ; tên hai lối; banner buổi sáng; cảnh quanh lưng (nên có) | Dấu chân → cứu → dắt về cho 14 con; chọn con để theo; chuồng ≤3; thẻ và icon |
| Agent | Map (Sonnet) | Gameplay (Sonnet) |
| File sở hữu | `hunt_map.gd`, `layouts.json` (bố cục và tên mới), `zones.gd`, `tribe.gd` | `hunt_poi.gd`, `poi.json`, `turtle_guide.gd`, `progress.gd`, `mounts.json`, `kit_screen.gd`, `route_screen.gd`, `bot_rua.gd` (dạy bot lần dấu) |
| Phụ thuộc | .0, .1 | .0, .1; duyệt MD-03, 25; dùng điểm neo mẫu của .0, nhận điểm neo mới khi .2 xong |
| Test | `test_b43_map` đủ | `test_b43_tame` (có cả ca tắt dấu chân, về trễ, gục), bản lưu cũ, tràn chữ thẻ chọn đường với tên mới |
| Nghiệm thu | Mọi điểm tới và về được với 6 cự thú; ≥28 mỏ, <700 node; tổng gỗ đá mỗi ngày lệch ≤5%; hai ngày liền không cùng (khung, lật) | Bản lưu cũ không mất con nào; đủ điều kiện thì có dấu chứ chưa có thú; trễ thì mai còn; bắt được thì đúng một con kể cả tải lại |
| Khối lượng | M–L (2–3 giờ) | L (2,5–4,5 giờ, gồm dạy bot) |
| Rủi ro | Kẹt đường; số nền kinh tế đổi vì quãng chạy khác | Chuyển đổi save; đường thú đi theo; trùng ngày cứu người |
| Rollback | Tắt bố cục mới bằng dữ liệu; tên cũ vẫn nằm trong `turtle.json` | Tắt `trail` thì 14 con tự mở như cũ (7.3); về code cũ thì xem giới hạn ở 7.4 |

| | **.4 Điểm luân phiên** | **.5 Dạy chơi** |
|---|---|---|
| Mục tiêu | Ngày nào cũng có thứ đáng tìm | Người lạ chơi được, không cần ai chỉ |
| Phạm vi | Mạch quý; đầu đàn có địa chỉ theo vùng; rương ghi trước ô; việc ngày gắn điểm; sự kiện từ ngày 10 | Bảng 4.7; giãn lời giới thiệu ngày 6, 14, 26; ẩn Ưu đãi, Nạp tới sau trùm đầu |
| Agent | Gameplay (Sonnet) | UI (Sonnet) |
| File sở hữu | `hunt_poi.gd`, `poi.json`, `tasks.gd`, `progress.gd` (`gear_pick`), `route_screen.gd`, `zones.gd` (24 mỏ nhỏ), `unlocks.json`, `shop.json` (việc ngày); lợn đầu đàn trong `turtle_world.gd` do Lead sửa | `turtle_coach.gd`, `turtle_hud.gd`, `shop_screen.gd`, `offer_screen.gd`, lời thoại trong `turtle.json` |
| Phụ thuộc | .3 (cùng khung), .2 (điểm neo); duyệt MD-10, 11 | .3, .4 |
| Test | `test_b43_poi`, kinh tế ngày | Tràn chữ 540×960; mỗi lời chỉ hiện một lần |
| Nghiệm thu | Tối đa một điểm mỗi lối; không ở ngày cấm; không thêm Lõi; tổng gỗ đá lệch ≤5% | **Một người chưa biết game qua vùng 1 không cần giúp** |
| Khối lượng | M (1,5–2,5 giờ) | M (1–2 giờ, chưa gồm người chơi thử) |
| Rủi ro | Đầu đàn loại mạnh hiện rơi 2 cấp thay vì 1: phải giữ mức rơi của lợn đầu đàn | Không chữ thì khó dạy tiến hoá |
| Rollback | Tắt riêng từng loại điểm, không ảnh hưởng dấu chân | Gỡ commit |

| | **.6 Endgame tối thiểu** | **.7 Tích hợp** |
|---|---|---|
| Mục tiêu | Sau ngày 45 không ngõ cụt | Bản đủ điều kiện sang B4.4 |
| Phạm vi | Mục 4.8 phần trước Alpha; Sổ bộ lạc (nên có) | Regression; bot từ ngày 1 tới 55 theo ba kiểu chọn lối (luôn an toàn, luôn dữ, xen kẽ); vài đêm trùm sau B3.2; đo máy thật |
| Agent | UI hoặc Economy (Sonnet) | Lead; `advanced-reviewer` nếu đụng save |
| File sở hữu | `journey_screen.gd`, `turtle.json` (`free`), `tribe.gd` (`free_def`), `progress.gd` (`night_pay`) | `tests/`, tài liệu |
| Phụ thuộc | .3 | Tất cả |
| Test | `test_b43_campaign` ngày 46–55 | 46 phần cũ và các test `b43` |
| Nghiệm thu | 10 ngày sau 45 không lỗi; đồ mọc ngang vùng 5; thưởng đêm có trần | Không lỗi script; ghi số lần thua từng trùm theo ba kiểu chơi, thua quá 5 lần liền thì **báo chủ dự án, không tự chỉnh**; máy tầm thấp ≥30 FPS; draw call không tăng quá 10% so với mốc .0 |
| Khối lượng | S–M (1–1,5 giờ) | M (2–3 giờ, chủ yếu máy chạy) |
| Rủi ro | Thưởng có trần phải không phạt người kẹt trùm | Có thể lộ độ khó đêm sai sau B3.2 |
| Rollback | Dữ liệu cũ của `free` | Không phát hành; quay về mốc gần nhất |

**Không** chạy lại các batch cân bằng dài ở `.7`: chỉ vài đêm chọn trước, có giới hạn thời gian, ghi kết quả từng phần.

### 7.3. Interface dùng chung

Lead viết khung rỗng ở `.0`, chữ ký đầy đủ ở F §7.2. Các điểm đã chốt trong đề xuất này:

| Interface | Owner | Hợp đồng |
|---|---|---|
| `HuntMap.base(day, route)` | Map | Trả **bố cục gốc** (đường, cụm, mỏ, điểm neo) hoặc `{}` để dùng bố cục cũ. Luật hiện có (đặt rương, lồng, chia quái, lật, `_harder`) **chạy sau** trên bố cục đó, nên tỉ lệ 1,35 và 1,5 vẫn được bảo đảm. Khác F §7.2, nơi hàm này bọc ngoài và chạy sau |
| `HuntPoi.plan(def, day, route)` | Gameplay | Trả `{}` hoặc một điểm; `route_screen` gọi để xem trước, phải ra đúng như khi xuống đất |
| `HuntPoi` tín hiệu `done(kind, id)` | Gameplay | `Tasks` và Sổ bộ lạc nghe tín hiệu này |
| `HuntPoi.on_board(carried)` | Gameplay | Chỉ nhận thú khi `carried` là false; về trễ và gục đều đi qua đường `carried` |
| `Tribe.mount_cond(id)` | Lead viết ở .0 | Đủ chuồng và cờ: con cốt truyện thì đến ngay, con dấu chân thì có dấu |
| `Tribe.mounts()` | Lead viết ở .0 | **Đổi nghĩa** thành "đang sở hữu". Đã rà nơi gọi: `progress.gd` (4 chỗ), `kit_screen.gd` (2), test (4) |
| `Progress.tame(id)`, `trail_set(id)`, `trail_next()` | Lead viết ở .0 | Nơi duy nhất ghi thú mới |

Dữ liệu mới nằm ở file riêng (`layouts.json`, `poi.json`), có **công tắc riêng cho từng loại**: `trail`, `vein`, `alpha`, `chest`, và từng bố cục.

- File tối thiểu là `{"version": 1}`; thiếu `version` thì game báo dữ liệu hỏng (FACT, `data_db.gd`).
- **Tắt `trail` thì 14 con phải tự mở theo `mount_cond` như trước.** Thiếu luật này thì tắt dấu chân là mất đường lấy 14 con. Phải có test cho trạng thái tắt.

### 7.3b. Test cũ phải đổi kỳ vọng

Đây là đổi do thiết kế, không phải nới test. Mỗi chỗ ghi lý do trong báo cáo milestone.

| Milestone | Chỗ đã biết trong `test_rua.gd` |
|---|---|
| .1 | `:1051`, `:1052` (tự cưỡi bậc cao, "Mặc tốt nhất"), `:1077` (Dê Núi) |
| .3 | `:1046`–`:1058` (chuồng đủ cấp là có thú, đủ 21 con), `:824` (thẻ "Chuồng thú cấp 5") |
| .4 | `:533`–`:538` (sự kiện từ ngày 18); có thể `:1020` (≥28 mỏ) |
| .5 | `:347`–`:348` (bấm nút Ưu đãi, Nạp) |

### 7.4. Save, chuyển đổi, rollback

1. **Không tăng `VERSION`.** FACT: bản cũ gặp version lạ thì coi như save hỏng, tạo save mới rồi ghi đè (`save_store.gd:92-95`). Hạ phiên bản sau khi tăng là mất save.
2. Khoá mới đặt trong `rua` (`tame_v`, `trail`), bản cũ giữ lại được. Mỗi khoá tự kiểm kiểu vì `validate` không kiểm khoá con.
3. Chuyển đổi một lần khi `tame_v` là 0: giữ mọi con đã có trong `s.mounts`, cộng con vừa đủ điều kiện mà chưa sang sáng, tính theo **bảng cấp chuồng cũ đóng băng**. Không dùng bảng chuồng mới, nếu không bản lưu có chuồng 3 sẽ được tặng thêm tới 8 con. **Không ai mất thú.**
4. Trước lần ghi đầu của bản mới, chép save gốc thành `save_rua.pre_b43.json`.
5. **Giới hạn khi quay về code cũ:** code cũ mở thú theo chuồng và cờ. Con chưa bắt sẽ tự hiện nếu đủ chuồng; con đã bắt ở chuồng 3 mà code cũ đòi chuồng 4–5 sẽ **bị ẩn** tới khi nâng chuồng, không bị xoá khỏi save.

### 7.5. Ownership file trung tâm

| File | Owner | Người khác |
|---|---|---|
| `turtle/turtle_world.gd`, `save/save_store.gd`, `services/data_db.gd`, `tools/ph_test.sh`, `tests/test_rua.gd` | **Lead**, suốt B4.3.2 | Xin móc một dòng |
| `progression/progress.gd` | .0: Lead → .1: agent sửa lỗi → .3, .4: Gameplay → .6: Economy | Gửi yêu cầu hàm |
| `turtle/tribe.gd` | .0: Lead → .2: Map → .6: Economy | Qua interface; .3 không sửa file này |
| `turtle/zones.gd` | .2: Map → .4: Gameplay | |
| `data/turtle.json` | .5: UI (lời thoại) → .6: Economy (`free`) | .2 không sửa, dùng `layouts.json` |
| `route_screen.gd`, `kit_screen.gd` | .1: agent sửa lỗi (số trên thẻ) → .3, .4: Gameplay | Map gửi tên và icon qua dữ liệu |
| `shop_screen.gd`, `offer_screen.gd` | .1: agent sửa lỗi → .5: UI | |
| `tests/bot_rua.gd` | .3: Gameplay → .7: Lead | |
| `combat/`, `weapons.json`, `gear.json` | **Đóng băng** | Chỉ mở nếu duyệt MD-16 |

Rủi ro merge lớn nhất không phải số dòng mà là **nhiều lệnh trên một dòng** (77 dòng dài hơn 200 ký tự trong `turtle_world.gd`): hai người sửa hai việc vẫn có thể đụng cùng dòng. Vì vậy mỗi file trung tâm chỉ một owner mỗi đợt.

### 7.6. Năm nhóm ưu tiên

| Nhóm | Hạng mục |
|---|---|
| **Bắt buộc trước Alpha** | .0; .1 (gồm tắt mua gói giả); 2 khung đường, tên nơi; thuần hoá 14 con; rương ghi ô; dạy chơi không chữ, ẩn Nạp; Endgame không lỗi; bot chơi trọn và so ba kiểu chọn lối; đo máy thật; một người lạ chơi thử |
| **Nên có trước Alpha** | Khung đường 3 và 4; tên riêng cho lối hai; mạch quý, đầu đàn theo vùng; sự kiện từ ngày 10; cảnh quanh lưng theo ngày; Sổ bộ lạc; giãn lời giới thiệu |
| **Sau khi leader góp ý (B4.6)** | Biến thể vũ khí; kiểu Dụ, Đuổi; vai thú; nét ngày cự thú; luật farm riêng vùng 2 và 4; đêm thử thách, du hành; seed riêng mỗi bản lưu |
| **Hoãn đến B5** | Toàn bộ phần đo B3.2 còn lại; giá rương gỗ; Lõi Thú; cày ngày trùm và đêm vây; gỗ, Vỏ Sò; máu quái ngày; chuồng tha đồ; dời mốc mở khoá. **Sau B5:** Hành trình mới, Đêm vô tận |
| **Bỏ được nếu quá đắt** (bỏ từ trên xuống) | Giãn lời giới thiệu → cảnh quanh lưng → đầu đàn theo vùng → mạch quý → khung thứ 4, thứ 3 → Sổ bộ lạc |

**Không cắt:** .0, .1, thuần hoá, kiểm chơi trọn.

## 8. Quyết định cần duyệt

Trạng thái của **mọi** dòng: **PENDING APPROVAL**. ⛔ là phải chốt trước khi bắt đầu B4.3.2. Các quyết định còn lại chốt trước milestone dùng tới nó (cột phụ thuộc ở 7.2).

### 8.1. Vấn đề, lựa chọn, đề xuất

| ID | Vấn đề | Lựa chọn | Lead đề xuất | Trạng thái |
|---|---|---|---|---|
| **MD-01** ⛔ | Phương án tổng thể | A / B / C (mục 5) | **B** | PENDING APPROVAL |
| **MD-02** ⛔ | Phạm vi thuần hoá | (a) 20 con phải săn; (b) 7 cốt truyện, 14 săn; (c) vài con; (d) không | **(b)** | PENDING APPROVAL |
| **MD-03** | 8 con đòi chuồng cấp 4–5 (chốt trước .3) | giữ / hạ còn 3 | **Hạ còn 3** | PENDING APPROVAL |
| **MD-04** ⛔ | Thứ đáng tìm mỗi ngày | (a) một điểm mỗi lối, thú ở lối an toàn, rương ở lối dữ; (b) dồn cả vào lối dữ; (c) 2–3 điểm mỗi ngày | **(a)** | PENDING APPROVAL |
| **MD-05** ⛔ | Chống lặp bản đồ | (a) cố định, thêm biến thể; (b) bán ngẫu nhiên từ mảnh làm sẵn; (c) procedural sâu | **(b)**, 2 khung bắt buộc, 2 khung nên có | PENDING APPROVAL |
| **MD-06** | Hai lối vùng 2–4 | cùng nơi như nay / hai nơi khác tên | **Hai nơi** | PENDING APPROVAL |
| **MD-07** | Cảm giác di cư mỗi ngày | giữ / banner tên nơi và cảnh quanh lưng / thêm màn chuyển ngày | **Banner và cảnh**, không thêm màn | PENDING APPROVAL |
| **MD-08** | Vật không khai thác được trong vùng săn (giếng hơi, cổng, khe lửa) có trái luật "không trang trí"? | cấm hẳn / cho phép nếu có việc để làm | **Cho phép nếu có việc**; khe lửa sau Alpha | PENDING APPROVAL |
| **MD-09** | Chọn đường và sự kiện ở ngày 41–42 | mở / giữ một lối | **Giữ một lối**, đặt dấu chân ở đó | PENDING APPROVAL |
| **MD-10** | Ngày mở sự kiện | 18 / 10 / 8; gắn hoặc tách khỏi chọn đường | **Ngày 10, vẫn gắn** | PENDING APPROVAL |
| **MD-11** | Độ sâu vật phẩm | (a) giữ, rương ghi trước ô; (a+) thêm biến thể; (b) độ hiếm, dòng phụ; (c) bộ trang bị | **(a) trước Alpha, (a+) ở B4.6**, không (b), (c) | PENDING APPROVAL |
| **MD-12** | Ý nghĩa viền màu | bậc như nay / độ hiếm | **Giữ là bậc** | PENDING APPROVAL |
| **MD-13** | Rương gỗ mua không giới hạn, rẻ hơn nâng trực tiếp 2–3 lần từ bậc 4 | giữ / giới hạn / đổi giá | **Giữ ở Alpha, chỉnh giá ở B5** | PENDING APPROVAL |
| **MD-14** ⛔ | Xử lý lỗi và exploit | xem 8.3 | **Trước Alpha: mất chiến thắng cuối, nhân Ngọc, Dê Núi. Rương: trước khi bán thật. Còn lại: B5** | PENDING APPROVAL |
| **MD-15** ⛔ | Cách đổi save | tăng `VERSION` / giữ `VERSION` 3, thêm khoá trong `rua` | **Giữ 3**, chuyển đổi một lần, chép bản gốc | PENDING APPROVAL |
| **MD-16** | Tụt sức mạnh khi tiến hoá 50→51 (Ná, Cung −29 đến −44% khi bị vây 50 con) | (a) sửa hẹp ở B4.5; (b) để B5; (c) để B5 và ghi chú cho leader | **(a)**, đo ngắn trên sân đo, không mở lại batch B3.2 | PENDING APPROVAL |
| **MD-17** ⛔ | Tự cưỡi thú mới và "Mặc tốt nhất" | giữ theo bậc / không tự đổi / so tốc độ trước, bậc sau | **So tốc độ trước, bậc sau** | PENDING APPROVAL |
| **MD-18** | Dạy chơi | bật lại câu chữ / thoại, mũi tên, icon, huy hiệu | **Không chữ**, theo quyết định 25/12; ẩn Nạp tới sau trùm đầu | PENDING APPROVAL |
| **MD-19** | Endgame | không / tối thiểu trong Alpha / đầy đủ | **Tối thiểu trong Alpha**; thử thách và du hành ở B4.6; Hành trình mới sau B5 | PENDING APPROVAL |
| **MD-20** | Sức mạnh đang bán (gói +9 cấp, Ngọc đổi Vỏ Sò, rương pha lê) | giữ / đặt trần / Ngọc chủ yếu cho trang trí | **Bỏ +9 cấp, Ngọc thiên về trang trí**; chốt trước khi bán thật | PENDING APPROVAL |
| **MD-21** ⛔ | Chạy nhiều agent viết code | chép asset cho mỗi worktree / symlink kho chung / tuần tự | **Thử chép trước** (khoảng 190 MB mỗi bản), không được thì tuần tự | PENDING APPROVAL |
| **MD-22** | Thời lượng một ngày | 4 phút theo kịch bản / 2–3 phút theo thực tế | **2–3 phút**, sửa kịch bản cho khớp | PENDING APPROVAL |
| **MD-23** | Máy thật để đo | cần 1 máy yếu và 1 máy tầm trung | **Chủ dự án cung cấp hoặc chỉ định máy** | PENDING APPROVAL |
| **MD-24** | Vai thú, nét ngày cự thú, luật farm từng vùng | trước Alpha / sau góp ý / bỏ | **Sau góp ý** | PENDING APPROVAL |
| **MD-25** | Bù cho người săn thú (chốt trước .3) | (a) không bù; (b) cứu thú được thêm một trang bị, không Lõi; (c) đủ phần của một rương | **(b)** | PENDING APPROVAL |
| **MD-26** ⛔ | Mua gói và quảng cáo trong bản Alpha | để như nay / tắt mua gói / tắt cả hai | **Tắt mua gói**; giữ quảng cáo giả lập 3 giây nhưng bỏ chữ "Test Ads" | PENDING APPROVAL |

### 8.2. Lý do, chi phí, tác động, rủi ro, phụ thuộc

Chi phí: S dưới 1 giờ, M 1–3 giờ, L trên 3 giờ làm và test (ESTIMATE).

| ID | Lý do | Chi phí | Tác động | Rủi ro | Phụ thuộc |
|---|---|---|---|---|---|
| MD-01 | A thiếu thuần hoá nên không đạt ALPHA 1; C phải đo lại gần hết | 12–20 giờ | Định hình mọi việc sau | Trượt phạm vi | – |
| MD-02 | Dữ liệu đã chia sẵn 7/14; 28 ngày đủ cho 14 con, không đủ cho 20 | L | Thú thành mục tiêu. Chỉ số ban đêm không đổi, nhưng đi tìm thú là bỏ rương ngày đó | Người săn thú yếu đêm; chuyển đổi save | MD-15, 03, 25 |
| MD-03 | Bot chưa bao giờ vượt chuồng 3; độ khó đã chuyển sang việc săn | S | Nhiều người thấy đủ 21 con hơn | Chuồng cấp 4–5 giảm giá trị (vẫn tăng quà mỗi sáng) | MD-02 |
| MD-04 | Tạo lựa chọn thật mà không thêm nguồn đồ | M | Đổi cách chọn đường | Người chơi có thể dồn một lối | MD-02, 05 |
| MD-05 | Kiểm được bằng test, không cần asset, giữ kinh tế | M–L | Giảm lặp từ 4,4 xuống 2,9 hoặc 2,2 lần | Vẫn là bãi phẳng cùng kích thước | Test 45 ngày |
| MD-06 | Hiện hai lối cùng tên, không biết khác gì | S–M | 26 tên mới | Tràn chữ trên thẻ | MD-05 |
| MD-07 | Tên nơi chỉ hiện sau khi xuống đất | S (banner), M (cảnh) | Thấy mình đang đi | Rò node nếu không gỡ cảnh cũ | – |
| MD-08 | Cần điểm nhấn khác cây và đá | – | Mở đường cho hang hơi, cổng | Dễ trượt thành trang trí | – |
| MD-09 | `needs_route` kéo theo cả sự kiện; mở ra có thể rơi tro xuống Đất Xanh | S | Giữ cao trào ba đêm cuối | Ngày 41–42 ít lựa chọn | MD-02 |
| MD-10 | 17 ngày đầu không có sự kiện nào | S | 5,7 → 7,3 lần; thêm ít đồ | Dạy quá nhiều thứ ở ngày 10–11 | MD-04 |
| MD-11 | Chưa có số đêm sau B3.2 nên chưa kiểm được biến thể | S (a), M (a+) | Săn có đích, không đổi trần | Leader có thể thấy ít vũ khí | MD-16 |
| MD-12 | Đổi nghĩa màu làm rối người đang chơi | 0 | – | – | – |
| MD-13 | Kinh tế để B5 theo roadmap | 0 | Người mua nhiều rương mạnh nhanh | Leader có thể tìm ra | – |
| MD-14 | Các lỗi chọn sửa ngay làm mất chiến thắng, nhân tiền bán hoặc làm thú vô dụng; số còn lại chỉ tự hại nhịp chơi | S | Không đổi với người chơi trung thực | – | – |
| MD-15 | Tăng số là mất save khi quay lại bản cũ | S | Quay lại an toàn | Khoá con phải tự kiểm kiểu | – |
| MD-16 | Người chơi trả Lõi để yếu đi, leader sẽ gặp ở bậc 6 | S–M | Đụng `weapons.json` đang đóng băng | Lệch số B3.2 | Cho phép mở file |
| MD-17 | Hợp nguyên tắc tự động, không làm chậm ngoài ý | S | Tê Giác không còn thay Thằn Lằn; có Cáo Than thì Trâu, Nghê, Ma Mút cũng không tự thay | Người chơi có thể không thấy con mới; có huy hiệu | – |
| MD-18 | Chủ dự án đã chốt | M | – | Khó dạy tiến hoá; kiểm bằng người lạ | MD-02 |
| MD-19 | Alpha chỉ buộc 45 ngày, nhưng không được cụt | S–M | Leader thấy hướng đi tiếp | Endgame còn mỏng | MD-02 |
| MD-20 | Trái tinh thần "không bán sức mạnh" dù chưa ép ai mua | S | Doanh thu đổi cơ cấu | Cần thêm món trang trí | – |
| MD-21 | Godot có thể ghi `.import` vào kho symlink chung (HYPOTHESIS) | S thử | Quyết định có song song được không | Đĩa, thời gian import | – |
| MD-22 | Bot đo 111–146 giây; người chậm hơn | S (tài liệu) | Không kéo dài farm giả | – | – |
| MD-23 | Chưa có số hiệu năng nào được lưu; đêm nặng nhất tới 66 quái chưa từng đo | S nếu có máy | Biết còn bao nhiêu chỗ để thêm nội dung | Không có máy thì tiêu chí FPS không kiểm được | Chủ dự án |
| MD-24 | Đụng kinh tế gỗ và nhiều file trung tâm | L | – | Trượt Alpha | MD-01 |
| MD-25 | Không bù thì sưu tầm thú là tự làm yếu mình; bù đủ rương thì mất lựa chọn | S | Thu một ngày không vượt ngày đi lối dữ | Vẫn có thể lệch, kiểm ở .7 | MD-02, 04 |
| MD-26 | Bấm là có Ngọc không giới hạn, trái luật Alpha | S | Leader chơi đúng luật; Ngọc chỉ từ chơi | Tắt cả quảng cáo thì mất lượt cứu, sửa nhà mà bản thật có | – |

### 8.3. Exploit và lỗi, chi tiết cho MD-14

| Đường lợi dụng hoặc lỗi | Nguồn | Mức | Khi nào sửa |
|---|---|---|---|
| Trùm cuối đã chết, lều sập trong vài giây sau → tính thua, làm lại ba đêm | F, `turtle_world.gd:693` | **P1** | .1 |
| Nhận quà Ngọc rồi mua trang trí giá cao hơn số Ngọc lúc sáng, tắt app: giữ món, nhận lại quà | F E12, `progress.gd:480` | **P1** | .1 |
| Dê Núi vô tác dụng; thú tự đổi sang con chậm hơn (MD-17) | D, `progress.gd:572`, `:582` | **P1** | .1 |
| Mua gói giả: bấm là nhận, không trừ tiền, gói Ngọc không giới hạn (MD-26) | Reviewer, `services.gd:20`, `shop.json` | **P1** | .1 |
| Mở rương rồi tắt app để đổi kết quả (mọi loại rương, lò rèn) | F E1 | P2, **P1 trước khi bán thật** | Trước khi nối thanh toán |
| Tắt app xoá phạt về trễ, gục, thua đêm; bỏ luật làm lại ba đêm | F E13, E14 | P2 | Chấp nhận ở Alpha |
| Ngày trùm: đánh đầu đàn, lên lưng, tắt app, lặp lại lấy Lõi | F E3 | P2 | B5 |
| Không lấy Đá Tim hoặc cố thua đêm vây để nhận thưởng đêm mãi | E, F E9, E10 | P2 | B5 (phần sau ngày 45 sửa ở .6) |
| Đánh lại trùm cộng dồn XP, Vỏ Sò | B4.1 | P3 | B5 |
| Đổi map, đổi sự kiện, nhận trùm hai lần | F | Không có đường | – |

Tất cả là đọc code, **chưa tái hiện** (riêng gói giả là chủ ý của bản thử, code ghi rõ). `.1` phải viết test tái hiện trước khi sửa.

### 8.4. Quyết định của agent nằm ở đâu

| Master | Agent |
|---|---|
| MD-01, 24 | Q1, D-03, D-07 |
| MD-02, 03, 17 | D-01, D-02, D-04, D-05, D-06, D-10, Q5, C5, F1 |
| MD-04, 10 | E-1, Q2, Q3 |
| MD-05 đến 09 | MAP-1 đến MAP-6, MAP-8, Q4 |
| MD-11, 12, 13 | C1, C2, C3, C4, C6, C7, C8, E-2, E-3 |
| MD-14, 15 | MAP-7, E-5, E-6, E-7, F3 đến F6 |
| MD-16, 21, 22 | F2, F7, Q7, Q8 |
| MD-18, 19, 20 | E-4, E-8 đến E-12, D-08, D-09 |
| MD-25, 26 | Phát sinh từ review |

Chi tiết nhỏ đã theo mặc định: cấp thú giữ như nay (D-06); Hươu Thần vẫn là phần thưởng kết (D-08); dùng model thú có yên, kể là bị quái bắt (D-10).

## 9. Tồn đọng B3.2 và cân bằng

B3.2 vẫn **PAUSED / DEFERRED**. Đánh giá ảnh hưởng tới Alpha:

| Vấn đề | Mức | Xử lý |
|---|---|---|
| Tụt sức mạnh 50→51 | P1, cần quyết | MD-16 |
| Tụt 70→71 (Ống thổi −15 đến −29%, Lao −14%); Nỏ bậc 7 | P2 | B5 |
| Lửa của công trình, cự thú yếu hơn vì không còn ăn lực hero | P1 **đo ngắn** | Vài đêm chọn trước ở `.7`, B4.5 |
| Chưa có số đêm nào sau B3.2 | P1 | Như trên. Mọi số đêm trong tài liệu cũ là **trước** B3.2 |
| Vùng 4 dễ kẹt: trong bộ số B4 (trước B3.2) có lượt bot thua hơn 20 đêm | P1 **đo ngắn** | Leader có thể mắc ở đây. `.7` ghi số lần thua, B4.5 chỉnh sơ bộ |
| Tương tác nguồn trạng thái | P3 | Hiệu ứng mới phải truyền đúng nguồn |

## 10. Asset

**Dùng lại:** 21 model và icon thú, `env_cage`, `env_chest`, `env_obsidian`, `env_quartz`, cụm quái theo vùng, `ev_*.png`, `paw.png`, `map_1..5.png`, shader suối, banner. Danh sách đầy đủ ở mục 10 của từng báo cáo. **Chưa ai xem hình** các model lâu không dùng; phải xem trước khi đặt vào game.

| Asset mới | Cần cho | Mức |
|---|---|---|
| 1 hình vết chân (hoặc dựng bằng mã) | .3 | Cần |
| 1 icon mạch quý, 1 icon sổ | .4, .6 | Nên có |
| Nhạc hoặc tiếng nền theo vùng (nay chỉ một bản ban ngày) | B4.4 | Nên có, ngoài phạm vi B4.3.2 |
| Icon huy hiệu thử thách, skin mới | Sau Alpha | Sau |

## 11. Hiệu năng

FACT: có công cụ đo (`tests/perf_rua.gd`) nhưng không có số nào được lưu, và cảnh đo dừng ở ngày 5. Vì vậy mọi nhận định về hiệu năng là HYPOTHESIS tới khi `.0` có mốc.

Chốt chặn khi thêm nội dung: dưới 700 node vùng săn; không quá 40 mỏ; không thêm cụm quái (điểm đáng tìm dùng cụm có sẵn); tối đa 1 thú động ngoài thú đang cưỡi; làm nóng model và shader mới trước khi xuống đất.

## 12. Phạm vi Alpha so với yêu cầu

| Yêu cầu ALPHA 1 | Nay | Đóng ở |
|---|---|---|
| Ngày 1, save mới | Có | Kiểm gói khi build |
| Không đặc quyền, không cấp thêm tài nguyên | **Chưa:** gói nạp giả cho Ngọc miễn phí | .1 (MD-26) |
| Dạy chơi đầy đủ | Thiếu: hệ thống từ ngày 6 không được giới thiệu | .5 |
| Tự farm, săn đồ | Có farm, săn đồ chưa có đích | .3, .4 |
| Thuần hoá thú | **Chưa có** | .3 |
| Tự mở khoá các hệ | Có | – |
| Đủ 45 ngày | Có trong code; **chưa người nào chơi trọn** | .7, B4.5 |
| Không lỗi nặng | 1 lỗi mất chiến thắng cuối, 1 lỗi nhân Ngọc | .1 |
| Cân bằng sơ bộ | Chưa có số đêm sau B3.2 | .7, B4.5 |

**Kết luận:** Alpha khả thi với phương án B. Đường găng là `.0 → .1 → .3 → .4 → .5 → .7`.

## 13. Agent đã chạy

| Agent | Model | Thời gian | Token | Lượt dùng công cụ |
|---|---|---|---|---|
| A Bản đồ | Sonnet | 5 phút 57 giây | 297.021 | 45 |
| B Farm | Sonnet | 4 phút 27 giây | 285.027 | 41 |
| C Vật phẩm | Sonnet | 4 phút 19 giây | 279.714 | 33 |
| D Thú | Sonnet | 4 phút 22 giây | 280.278 | 38 |
| E Kinh tế | Sonnet | 4 phút 56 giây | 362.565 | 39 |
| F Rủi ro | Sonnet | 5 phút 34 giây | 365.514 | 33 |
| Review Master | Opus (`advanced-reviewer`) | 4 phút 1 giây | 263.880 | 38 |
| Tổng hợp | Opus (Lead) | không đo riêng | không đo riêng | |

- A–D chạy **song song thật**; E chờ A–D; F chờ A–E. Mọi agent đọc cùng một bản chụp của baseline.
- `architect` **không dùng**: F đã đề xuất interface đủ để duyệt; giữ lượt đó cho lúc chốt chữ ký ở B4.3.2.0 nếu cần. Haiku không dùng.
- Biên bản review và cách xử lý: [REVIEW_MASTER_DESIGN.md](b43/REVIEW_MASTER_DESIGN.md). Các sửa đổi sau review **chưa được review lại** (giới hạn một lượt Opus).
- Agent A–F có quyền ghi về mặt kỹ thuật, bị giới hạn bằng lời giao việc; Lead kiểm lại bằng `git diff`.
- Không agent nào chạy Godot. RAM và CPU không được công cụ báo lại.

## 14. Giới hạn của bản này

- Không có người chơi thử nào. Mọi nhận định "vui", "nhàm" là phán đoán từ cấu trúc.
- Số từ bot không phải số từ người: nhãn `lo` nghĩa là ngày nào cũng về trễ, `nhat` là về sớm; không phải "farm ít" và "tối ưu".
- Lead đã đối chiếu các dẫn chứng chính của cả sáu báo cáo với source, không kiểm từng con số.
- Bảng số thú bắt được ở mục 4.4 là phép thử trên lịch với tỉ lệ giả định, không phải hành vi người chơi.
- Giờ làm ở mục 5 và 7 là ước tính, không phải cam kết.
