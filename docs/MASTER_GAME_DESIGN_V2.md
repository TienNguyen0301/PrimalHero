# BEASTBACK — Master Game Design V2

Ngày 31/12/2026, cập nhật 02/01/2027 (thêm mục 15, đề xuất) · Trạng thái: **đã duyệt làm thử chương 1**; ba ngày đầu có bản thử nội bộ, chưa phát hành. Mục nào ở phần B và D chưa được trả lời rõ thì vẫn là đề xuất.

> **Nguyên tắc đứng trên mọi mục khác (chủ dự án duyệt 01/01/2027): chơi là hiểu.**
> Game phải chơi được, hiểu được và vui khi người chơi bỏ qua mọi hội thoại, không đọc chữ nào, chỉ nhìn hình và dùng một ngón tay. Câu chuyện làm gameplay sâu hơn, không được là điều kiện để hiểu cách chơi.
> 1. Mỗi cơ chế: thấy vấn đề → thử → nhận công cụ → dùng → kết quả đổi trước mắt.
> 2. Ba ngày đầu có nhiều nhất ba khoảnh khắc dừng game, chạm là qua, không mở lúc đang đánh hay đang kéo tay.
> 3. Lời đầy đủ nằm trong nhật ký ở bản đồ hành trình, ai thích thì mở.
> 4. Mỗi ngày nhiều nhất sáu bước, một khoảnh khắc đáng nhớ và có chỗ để tự khám phá.
> 5. Game không tự trao kết quả thay người chơi. Hụt nhiều lần thì có lưới đỡ, nhưng phải nhìn thấy vì sao nó xảy ra.
> 6. Hiểu và vui chỉ được kết luận bằng người chơi thật chưa biết game. Chưa đạt thì chưa làm ngày 4–7.
>
> Chỗ nào dưới đây tả thoại dài, thẻ nhiệm vụ bằng chữ hay hướng dẫn từng bước thì theo sáu điều này.
Bản chơi được mà tài liệu này nhận xét: 1.5. Chi tiết và nguồn nằm ở 8 báo cáo trong [b4x/](b4x/); kế hoạch làm thử nằm ở [VERTICAL_SLICE_PLAN.md](VERTICAL_SLICE_PLAN.md). Chỗ nào báo cáo con nói khác thì **tài liệu này thắng**.

Nhãn: **FACT** kiểm được trong mã hoặc ảnh chụp game · **ƯỚC TÍNH** · **GIẢ THUYẾT** phải thử với người chơi.

---

## A. Kết luận một trang

**Bệnh gốc.** Game không quá nhanh ở thao tác. Nó quá nhanh ở chỗ *mọi chuyện xảy ra trước khi người chơi kịp thấy, kịp đoán, và sau đó không để lại gì*. Ba con quái đầu đời chết trong chưa tới 1 giây; nhiệm vụ đầu xong ở giây thứ 8; đêm 1 thắng khi đứng yên (FACT, Lead tự chơi). Sau đó 45 ngày hỏi cùng một câu, trên cùng một ô đất phẳng 60×60 m.

**Hướng chọn: "Đường của Cụ Rùa".** Cụ Rùa đang đi tới một nơi. Mỗi ngày có **một chuyện** nhớ được, ở **một nơi** có địa hình riêng; thứ mang về **hiện trên lưng thú** và **làm đêm đó khác đi**; sáng ra lộ đầu mối kế. Tất cả nằm trên một câu hỏi lớn: **"Viên đá trong tay mình là của ai?"**

**Năm thay đổi đáng tiền nhất**

| # | Thay đổi | Chữa feedback nào |
|---|---|---|
| 1 | Mỗi ngày một chuyện, một địa hình; bỏ "Hạ N / Gom N" khỏi vai mục tiêu chính | lặp lại, bản đồ giống nhau, thiếu phiêu lưu |
| 2 | Ngày nuôi đêm: vật mang về đứng trên lưng thú và vào trận | hệ thống rời rạc, thiếu lý do quay lại |
| 3 | Thẻ lên cấp và vũ khí đổi **cách chạy**, không chỉ cộng số | vũ khí, kỹ năng nhạt |
| 4 | Đòn có sức nặng, dễ đọc; giữa trận không có thông báo | VFX rẻ, nhịp trôi |
| 5 | Mỗi ngày mở tối đa một thứ, bằng việc xảy ra trong truyện, có khoảnh khắc nhận | UI, thứ tự mở khoá |

**Không làm:** thêm giờ farm, thêm tiền tệ, thêm vũ khí, trang bị, thú hay công trình, thêm nút chiến đấu.

**Xin duyệt:** bảng quyết định ở mục B và phạm vi Vertical Slice.

---

## B. Quyết định cần chủ dự án duyệt

**Trạng thái 31/12/2026.** Chủ dự án duyệt slice chương 1. Điều gì không có trong tin duyệt thì coi như **chưa duyệt**.

| | Trạng thái | Ghi chú |
|---|---|---|
| D1 | Duyệt cho chương 1 (7 ngày), trên bản thử riêng | Độ dài chương 2–5 đã nối sẵn trong mã nhưng chưa được duyệt để phát hành |
| D2, D3, D4, D7 | Duyệt trong phạm vi slice | Tài nguyên ngày thám hiểm hữu hạn |
| D5 | **Không duyệt** bản tăng máu toàn game | Chỉ thử số theo từng ngày trong slice |
| D6, D8 | Còn mở | Mốc A chưa đụng tới. Cần chốt trước mốc B (ngày 5 và ngày 7) |
| D9, D10, D11 | Còn mở | Bản lưu 1.5 hiện giữ nguyên hoàn toàn, chưa nhận đòn đánh mới |

| # | Xin đổi | Đang chốt | Vì sao | Nếu không duyệt |
|---|---|---|---|---|
| D1 | Độ dài vùng **7/8/12/13/5** (trùm ngày 7, 15, 27, 40, 45), chỉ áp cho **lượt chơi mới** | 5/8/12/15/5 | Vùng 1 đang dồn cục, vùng 4 rỗng 11 ngày | Chương 1 gói trong 5 ngày: bỏ ngày 2 và 5, giữ thám hiểm |
| D2 | Mỗi chương **một ngày thám hiểm không đồng hồ** | ngày nào cũng 100–125 giây | Cho người chơi nhìn, chọn, thở; số mỏ và quái bằng ngày thường nên không thành ngày farm | Đổi thành ngày 180 giây |
| D3 | Cho phép **vách, xương, cột, nước chắn đường** trong vùng săn; là khối liền, hình khác hẳn mỏ | mọi cây đá thấy được đều khai thác được | Không có vật chắn thì không thể có địa hình. Cây, đá lẻ vẫn khai thác được hết | Bản đồ chỉ khác màu như hiện nay |
| D4 | Thẻ lên cấp: **thẻ nét** đổi cách đánh, mang tối đa vài nét, đổi miễn phí ở làng | 9 thẻ cộng số, giữ vĩnh viễn | Cấp 31 ai cũng gần đủ 35 lượt thẻ nên ai cũng giống ai (FACT) | Giữ thẻ số, chỉ thêm hình |
| D5 | Máu quái **ban ngày** nhân một hệ số **cố định theo ngày/vùng** (không đọc sức hero, nên nâng cấp vẫn thấy mạnh lên), nhắm 2–3 phát một con | từ khoảng ngày 10 chết một phát | Đúng mục tiêu dự án đã ghi. Không thêm quái, không giảm thưởng. Slice chỉ thử ngày 4–7; từ vùng 2 trình số đo rồi mới áp | Thẻ và vũ khí mới không có dịp thể hiện từ vùng 2 |
| D6 | Cụ Rùa **ủ** Đá Tim rồi trao, không ăn; Hoả Gầm là **kẻ vá núi** | Cụ Rùa ăn đá; Hoả Gầm đốt núi | Đang có lỗi: đá đã ăn rồi mà cự thú mới lại nhận "viên đá ấy" (FACT `turtle_main.gd:53`, `chapter_screen.gd:15`) | Chỉ sửa câu chữ cho khỏi mâu thuẫn |
| D7 | Ngày 1–5 HUD gọn: tab, ô tiền, cột nút **mọc dần** | đủ hết từ giây đầu | Ngày 1 có 5 tab, 4 ô tiền số 0 và chấm đỏ mà chưa dùng được gì | Giữ, chỉ sửa hàng đợi thông báo |
| D8 | Máy bắn đá ngày 5 **trao bằng truyện**, không tốn Vỏ Sò | mua, chế trong màn Cự thú | Thành phần thưởng của ngày đá lở | Bán như cũ, ngày 5 thưởng đá tảng |
| D9 | Sau trùm đầu, **rải mở khoá**: Tiến hoá 9, Chuồng 10, Lều dân 13; Nhiệm vụ, Quà ngày, Cửa hàng ngày 10–14 | gần như mở hết trong một buổi sáng | Sáng hôm đó đang có khoảng 11 thứ mới | Giữ mở cùng lúc, chỉ rải thông báo |
| D10 | Gộp **Bảy đêm** vào Nhiệm vụ; Quà ngày còn một lối vào | hai nút, hai lối | Bớt chấm đỏ trùng nhau; quà giữ nguyên | Giữ nguyên |
| D11 | **Bản lưu 1.5 đang chơi:** giữ lịch, chuyện, độ khó cũ; được nhận đòn đánh, VFX, giao diện, thẻ nét mới; có lời mời chơi lại từ đầu | – | Không phá tiến độ ai, mà người đã góp ý vẫn thấy thay đổi | Bản cũ không nhận gì |

**Mỗi quyết định giúp người chơi:** D1, D9 luôn có thứ để mong · D2, D3 tò mò muốn nhìn, muốn đi vòng · D4, D5 đánh vui hơn vì chọn được cách đánh · D6 tò mò về viên đá · D7, D10 biết rõ việc trước mắt · D8 phần thưởng có câu chuyện.

Lead khuyên duyệt cả mười một. D1, D3, D4 quyết định thành bại của hướng này. Slice chỉ dùng D1–D8.

---

## C. Hiện trạng: giữ, sửa, bỏ

**Cách kiểm:** Lead chơi tay ngày 1–2 của bản 1.5, xem loạt ảnh chụp tự động năm vùng, tám agent đọc mã và dữ liệu. Cây dùng để chụp chậm hơn bản 1.5 đúng một commit (chỉ khác một dòng chữ báo lưu game). Ngày 3–45 **chưa ai chơi tay liền mạch** trong đợt này.

### C1. Tốt, giữ nguyên
| Thứ | Vì sao giữ |
|---|---|
| Làng trên lưng cự thú, cả làng dọn sang con mới | Bản sắc không lẫn vào đâu; ảnh đẹp nhất của game |
| Vòng sáng → ngày → hoàng hôn → đêm; kéo để chạy, tự đánh | Dễ vào, một tay |
| Art UI, lều, cự thú, tranh gặp thú, model quái | Chất lượng đủ thương mại |
| Báo đòn quạt / vệt / tròn / vòng; né kịp thì sống | Công bằng, dễ đọc |
| Động tác riêng từng vũ khí, đạn là model thật, quái văng khi chết, quay chậm khi hạ trùm | Nền tốt cho phần "đã tay" |
| Hai ngã rẽ (ổ quái con, Gùm), câu "quái mẹ cõng con nhỏ mà chạy" | Mầm cảm xúc sẵn có |
| Bản lưu có migration, công tắc tắt từng phần, `warm.gd` | Nền kỹ thuật an toàn |

### C2. Đang gây chán
Ảnh: [Hang Pha Lê](b4x/anh/hang_pha_le.jpg) · [vùng 3–5](b4x/anh/vung_3_4_5.jpg) · [trùm 3, 4](b4x/anh/trum_3_4.jpg) · [các màn UI](b4x/anh/cac_man_ui.jpg)

| Triệu chứng | Bằng chứng (FACT) |
|---|---|
| Tên màn, thẻ nhận đồ, dòng báo đè lên trận đánh đầu tiên của ngày | thấy ở mọi vùng đã chụp |
| Kỹ năng dọn sạch đàn trước khi người chơi thấy đàn | tự tung khi có 2 con trong tầm; 110 sát thương lên con 40 máu |
| Bản đồ là một ô đất | 45 ngày dùng 4 bộ đường, 3 cấu trúc; 8 cặp ngày liền trùng khung; thứ chắn đường duy nhất là rặng cây, dãy đá chặt được, trông như mỏ thường |
| Mục tiêu là đếm số | gần hết mục tiêu là `kill`, `gather` |
| Quái ban ngày không khoẻ lên | từ khoảng ngày 10 thằn lằn chết một phát |
| Lên cấp không đổi gì | 9 thẻ đều là phần trăm |
| Đoạn rỗng | ngày 28–32 và 34–39 không có gì mới, không câu truyện nào |

### C3. Thừa hoặc trùng
| Thứ | Xử lý |
|---|---|
| Năm kiểu thưởng song song: mục tiêu ngày, Nhiệm vụ, Bảy đêm, Quà ngày, thưởng đêm | Gộp Bảy đêm vào Nhiệm vụ; Quà ngày còn một lối; mục tiêu ngày thành "chuyện hôm nay" |
| Thẻ lên cấp, trang bị, điểm kỹ năng cùng cộng một loại số | Thẻ chuyển sang nét; trang bị giữ vai số |
| Trang bị chỉ có một dòng món mỗi ô, "mặc tốt nhất" luôn đúng | Coi là thanh tiến độ, không quảng bá như build |
| Thẻ `area`, `magnet` | Không đưa ra chọn nữa; **giữ mục dữ liệu** để bản lưu cũ không mất phần đã học |
| Ảnh chuỗi VFX kỹ năng cũ không còn ai gọi (khoảng 5,7 MB, trừ `rune`) | Kiểm gói xuất rồi xin phép xoá |

Không hệ thống nào bị xoá hay viết lại trong slice. Mọi thứ "rút" đều có công tắc và bản lưu cũ giữ nguyên.

### C4. Chưa nối với nhau
- Ngày cho gỗ đá, đêm cho thắng thua; người chơi không thấy thứ mang về làm gì trong đêm.
- Đồ gắn cự thú tự đánh ban đêm, nhưng thẻ báo hiện giữa trận săn.
- Vũ khí mới vào thẳng ô phụ, không có lúc nào thấy "đòn mới khác đòn cũ".
- Cơ chế riêng của vũ khí (choáng, xuyên, đẩy, lan độc) gần như không nhìn thấy.
- `unlocks.json` có tên và lời giới thiệu từng tính năng, nhưng mã không hiện ra ở đâu.

### C5. Chỗ dễ bỏ game (dự đoán, chưa có số liệu người chơi)
1. **Phút 0–2:** không có khoảnh khắc nào nhớ được.
2. **Sáng ngày 6:** khoảng 11 thứ mở cùng lúc.
3. **Ngày 7–8:** hẫng sau trùm đầu.
4. **Ngày 28–39:** rỗng dài nhất.
5. **Ngày 41–42:** tưởng hết game mà chưa biết còn gì.

### C6. Làm xong rồi nhưng chưa tạo giá trị
21 thú cưỡi (chỉ khác tốc độ và một nội tại khó thấy) · 48 hình vũ khí (bậc 1 và 8 trúng đòn cùng một hình) · 18 màu bản đồ trên cùng một nền · đồ gắn cự thú · sự kiện ngẫu nhiên. **Hướng dùng:** thú thành chìa khoá mở lối phụ; bậc vũ khí có mốc hành vi; màu bản đồ đi kèm địa hình; sự kiện có điều kiện.

---

## 1. Bản sắc và trải nghiệm cốt lõi

**Một câu:** *Cả làng sống trên lưng một con thú khổng lồ đang đi tìm quê mới. Ban ngày xuống đất, mang một thứ về. Ban đêm, chính thứ đó giúp giữ làng.*

**Người chơi phải thấy ba điều:**
| Cảm giác | Đến từ | Kiểm bằng câu hỏi |
|---|---|---|
| "Hôm nay là chuyện khác" | chuyện + địa hình riêng | "Kể lại một chuyện vừa xảy ra" |
| "Mình khéo nên thắng" | chỗ đứng, dụ quái, thẻ nét | "Cầm lao khác cầm đá chỗ nào?" |
| "Phía trước là gì?" | đầu mối, câu hỏi về viên đá | "Phía trước Cụ Rùa có gì?" |

**Luật thiết kế:** chỗ đứng là kỹ năng duy nhất của người chơi, nên mọi vũ khí, thẻ, quái, trùm phải thưởng cho **đứng đúng chỗ**. Thấy trước, nói sau. Đất này biết đi: đồi có thể là thú ngủ.

## 2. Vòng chơi mới

```
SÁNG (≈30 giây)          NGÀY (100–125 giây)           HOÀNG HÔN      ĐÊM (≈50 giây)   
một người chỉ đầu mối →  đi theo nó qua một nơi    →   chạy về,   →   thứ mang về vào trận
1–2 quyết định           1 đỉnh, 1 ngách, 1 chọn       mang MỘT       2 đợt · lặng · đợt chốt
                         gỗ đá nhặt dọc đường          thứ thấy được       │
   ▲                                                                       ▼
   └────────────── sáng mai lộ đầu mối kế ◄────────── tổng kết 3 nhịp, có "ngày mai"
```

| Khâu | Trước | Sau | Vui, tò mò hay rõ mục tiêu hơn ở đâu |
|---|---|---|---|
| Sáng | thoại rồi xuống đất | một người nhờ một việc | mục tiêu là một chuyện, không phải con số |
| Ngày | đánh, chặt, về | tín hiệu trước → đỉnh → hậu quả | có lúc đoán, có lúc hồi hộp |
| Hoàng hôn | chuông reo | chạy về với một vật trên vai | sợ mất thứ vừa có được |
| Đêm (đêm thường sáng ở giây 48; đêm trùm tới khi xong) | đứng yên cũng thắng đêm 1 | đọc hướng quái, chạy tới đúng cổng, dùng thứ mang về | thấy ban ngày có ích, thấy mình có vai trò |
| Kết đêm | bảng số | thưởng → dải chấm chương → bóng "ngày mai" | biết gần tới đâu, mai có gì |

## 3. Vòng nội dung

Nội dung ghép từ ba bộ mảnh, dựng tay, dùng lại được cho cả game:

**13 kiểu việc**, mỗi kiểu tối đa 5 ngày trong 45: chạm trán · lần dấu · lùa thú · cứu người · thoát hiểm · thám hiểm · lấy Đá Tim · tới nơi mới · hộ tống · lựa chọn · giữ lửa · phá tổ · đi săn thường (2 ngày nghỉ).

**7 khuôn địa hình** (mục 9). **5 cách đêm khác đi:** đổi hướng quái, thêm viện binh, vật trên lưng, đổi một đợt, một con quái có lý do riêng. Tổng quái mỗi đêm giữ như hiện tại. Thứ mang về không được chỉ làm đêm dễ đi: **từ đêm 2, đứng yên cả đêm phải trả giá thấy được** (lều hoặc rào hỏng nặng), đạt bằng hướng và thứ tự đợt, không bằng thêm quái.

**Mỗi ngày một đạo diễn.** Hiện cứ khoảng 9 giây lại có một tốp quái kéo tới, và lợn đầu đàn tự chen vào giữa ngày từ ngày 2 (FACT `turtle_world.gd:862-876`). Ở ngày có chuyện, tốp quái và đầu đàn do chuyện hôm đó điều khiển, không thì "một ngày một chuyện" bị chen nát.

Không hai ngày liền trùng kiểu việc hay trùng khuôn (đã kiểm trên bảng 45 ngày). Mỗi nội dung mới chỉ là "ghép mảnh + một chi tiết riêng", nên chương sau rẻ hơn chương đầu.

## 4. Vòng giữ chân

| Tầng | Người chơi muốn | Thấy ở đâu | Trả bằng |
|---|---|---|---|
| Phiên, 5–10 phút, khoảng 2 ngày game | xong chuyện hôm nay, xem nó đổi đêm | vật mang về | thứ mới trên lưng, một đòn mới |
| Chương, 5–13 ngày | xong chuỗi, hạ trùm, cứu người | dải chấm chương, mặt trùm | cự thú, vũ khí, người |
| Hành trình, 45 ngày | tới Đất Xanh, biết đá là của ai | bản đồ 45 bước, trời đổi màu | kết truyện, chế độ chơi tiếp |

**Móc câu:** đặt ở sáng hôm sau, lúc game vừa lưu, nên nghỉ không mất gì. Luân phiên năm kiểu: thấy bóng lạ · hứa phần thưởng · hỏi nửa câu · gần xong · hai lối đang chờ. Luôn có một chuỗi sắp xong và một chuỗi vừa mở.

**Không dùng:** đồng hồ thật, chuỗi điểm danh, mất đồ khi vắng, đếm ngược khuyến mãi.

**Sau ngày 45:** giữ chế độ đi tiếp hiện có. Khung chuyện và khuôn địa hình dùng lại được cho nó; thiết kế riêng để sau khi chương 1 được duyệt.

## 5. Timeline 45 ngày

Bảng đủ cột (khuôn, ai nhận ai trao, đêm khác gì, mở gì, cảm xúc, móc câu) ở [b4x/02](b4x/02_CAMPAIGN_45_NGAY.md). Bản rút gọn, **ngày đậm là trùm**, ° là thám hiểm:

| Vùng | Các ngày | Chuỗi nhiều ngày |
|---|---|---|
| **1 Rừng Sỏi** 1–7 | 1 Bụi cỏ rung · 2 Vết móng ở mỏ đá · 3 Đàn lợn chắn suối · 4 Cái lồng (Bụp) · 5 Đá lở sau lưng · 6° Đồi có đầu · **7 Ổ ấm** | Cái bóng sừng · Bụp giữ chòi |
| **2 Hang Pha Lê** 8–15 | 8 Lên lưng Ma Mút · 9 Khe dơi · 10 Bọ tha mảnh sáng · 11 Người trong tổ (Mèo) · 12 Đưa Mèo tới bích hoạ · 13 Thợ mỏ hay mạch lớn · 14° Ổ run lạnh · **15 Ngai Thạch Vương** | Đứa nghe được bọ · Người cầm đục · Hơi ấm trứng |
| **3 Đồng Tro** 16–27 | 16 Làng cháy · 17 Chuông dưới tro · 18 Mưa than · 19 Đoàn người chạy nạn · 20 Treo lại chuông · 21 Vèo đang đếm · 22 Đi săn cho bữa đêm · 23 Đàn thú chạy lửa · 24 Kho giấu · 25 Ổ than · 26° Nhà của Gùm · **27 Đá nóng** | Tiếng chuông · Gùm đói · Kho của Vèo |
| **4 Tim Núi Lửa** 28–40 | 28 Đất nứt · 29 Sập đường · 30 Tổ bọ lửa dưới cầu · 31 Dấu búa · 32 Giữ lửa hiệu · 33 Đưa đá về hốc · 34 Rào hay cầu · 35 Lồng trên miệng núi (Gầm) · 36 Săn cùng Gầm · 37 Dụ trâu lửa lấp khe · 38° Kẻ vá núi · 39 Chạy trước dòng lửa · **40 Viên cuối** | Tiếng búa · Bốn hốc đá · Con đường xuống |
| **5 Đất Xanh** 41–45 | 41 Cỏ thật · 42 Dẫn đàn về suối · 43 Giữ bếp · 44° Đồi mở mắt · **45 Tàn lửa** | Dựng nhà |

Hai đoạn rỗng cũ được lấp bằng chuỗi "Tiếng búa", "Bốn hốc đá", "Con đường xuống". **Luật không kẹt:** bước nào lỡ hạn thì sáng sau tự xong với một cảnh ngắn; không bước nào là điều kiện để gặp trùm, qua vùng hay mở vũ khí.

## 6. Hệ thống mở khoá

**Để người chơi:** luôn có đúng một thứ mới để thử, và biết vì sao có nó.

**"Một hệ"** = một màn mới, một ô đồ mới hoặc một loại quyết định mới. Thêm công trình vào việc xây đã học thì không tính; các ô đất hiện lần lượt Bàn → Rào → Chòi → Kho, ô sau hiện khi ô trước xong. Điểm kỹ năng dùng trong tab Nhân vật, không báo riêng.

**Bốn luật:** mỗi ngày tối đa một hệ mới · mở bằng việc trong truyện · chưa dùng được thì chưa hiện · mỗi lần mở có khoảnh khắc nhận.

| Vùng | Ngày → mở |
|---|---|
| 1 | 1 thẻ nét · 2 Bàn chế tạo + Lao (tab Nhân vật) · 3 Chọn đường (tab Bản đồ, dải chấm) · 4 Dân làng (tab Làng) · 5 Máy bắn đá do Bụp nghĩ ra |
| 2 | 8 Ma Mút, Cung (tab Cự thú) · 9 Tiến hoá · 10 Chuồng thú · 11 Boomerang + đổi người săn · 13 Lều dân · Nhiệm vụ, Quà ngày, Cửa hàng rải vào ngày 10–14 |
| 3 | 16 Tê Tê, Ống thổi · 17 Bếp lửa · 19 Đài pha lê · 21 Vèo · 26 Sự kiện |
| 4 | 28 Ba Sừng, Nỏ · 29 Lò rèn · 30 Đồng minh canh đêm · 31 Lò gạch · 35 Tháp đồng |
| 5 | 41 Rồng, Tượng Tim · 45 Hươu Thần |

Ngoại lệ có chủ đích: ngày sang vùng (8, 16, 28, 41) có cự thú và vũ khí vì là thưởng hạ trùm; ngày 11 có Mèo và boomerang của Mèo. Phát lần lượt trong cùng một cảnh, không đè nhau. Người chơi cũ đã có gì thì giữ nấy.

## 7. Chiến dịch và cốt truyện

**Vì sao phải có Đá Tim:** đá giữ hơi ấm cho cự thú. Cụ Rùa đang nguội dần; nguội hẳn thì cụ nằm xuống, hoá thành đồi, và làng kẹt lại giữa vùng tro. Câu mở đầu đổi từ "Ta đói quá" thành "Chân ta lạnh dần rồi…". Vì vậy lấy đá là đúng, mà lũ nhỏ bị lạnh cũng là thật.

**Sự thật lộ dần.** Mỗi lớp làm lớp trước đổi nghĩa:

| Vùng | Người chơi nghĩ | Rồi thấy | Bằng hình gì |
|---|---|---|---|
| 1 | Trùm giữ đá vì tham | Lấy đá lên, ổ con non tối dần | ánh trên lưng lũ nhỏ tắt từng con |
| 2 | Quái là quái | Người và thú từng sống chung; ai đó đã đục núi | hai bích hoạ, chiếc lồng do người làm |
| 3 | Núi tự cháy | Mỗi viên lấy đi, trời đỏ thêm; Gùm mất nhà vì thế | trời, tro dày dần |
| 4 | Hoả Gầm đốt núi | Hắn đang vá núi | bốn hốc đá trống |
| 5 | Đất Xanh là chỗ trốn | Là nơi cự thú sinh ra; Cụ Rùa từng chở người đục viên đầu tiên | ngọn đồi mở mắt |

**Nhân vật** (mỗi người một điều muốn, một giọng): Róc muốn làm được việc lớn, hay hỏi "Sao lại…?" · Bụp sợ bị nhốt, "Ném cái là xong!" · Mèo nghe được bọ · Vèo đếm mọi thứ, giấu kho · Gầm ít chữ, dựng rào · Gùm xưng tên · Trưởng làng biết bài hát cũ mà giấu · Cụ Rùa có một lời xin lỗi.

**Kể bằng:** vật lạ trên bản đồ, bích hoạ, người đổi chỗ đứng, đêm khác đi, trời đất đổi màu. Mỗi ngày tối đa một hộp thoại chuyện, 2 câu, không mở khi đang đánh. Hướng dẫn chơi vẫn chỉ dùng bàn tay và mũi tên.

**Lựa chọn:** mỗi chương một lần, hai bên đều tử tế, mỗi bên mất một thứ nhìn thấy được, không bên nào mạnh hơn.

**Để sau, chưa xin duyệt:** kết "trả đá hay giữ đá"; ngã rẽ lòng núi vùng 4; quái thường "vỡ tro rồi chạy" thay vì chết.

## 8. Vũ khí, trang bị, kỹ năng, build

**Để người chơi:** thấy tay mình đổi cách chơi, không chỉ thấy con số to hơn.

### 8.1 Sáu vũ khí = sáu cách chạy
| Vũ khí | Đứng thế này thì được thưởng | Mạnh / yếu |
|---|---|---|
| Ná | **đang chạy** thì bắn nhanh hơn | nhịp, choáng / giáp dày |
| Lao | **đứng 0,6 giây** thì cây kế nặng gấp đôi | trùm, cụm dày / hở khi đứng |
| Cung | kéo quái **nối đuôi**, tên xuyên hàng | hàng dài / bị vây |
| Nỏ | **hất quái vào vách, đá** thì choáng | có địa hình / bãi trống |
| Boomerang | **đi ngang** để lái lượt về qua đàn | đám vừa / trùm đơn |
| Ống thổi | **châm rồi rút**, con đuổi theo ngấm mạnh dần | đàn đông / hạ từng con |

Ô phụ không chạy hành vi riêng, nên vũ khí mới được **đặt vào ô chính lúc trao** để người chơi thấy ngay, đổi lại lúc nào cũng được ở làng. Hành vi lõi có ngay từ bậc 1 để vũ khí khác nhau từ ngày nhận. Mốc hành vi thêm ở bậc 2, 4, 7, cộng dồn. Hiệu ứng nguyên tố, hình 8 bậc, tiến hoá, ô chính/phụ giữ nguyên.

### 8.2 Thẻ nét
- 18 thẻ thiết kế sẵn trong [b4x/04 §3.2](b4x/04_CHIEN_DAU_VU_KHI.md); slice làm 8.
- Mỗi lần lên cấp ít nhất một thẻ nét, có hình động ngắn cho thấy đòn đổi ra sao. Học rồi giữ vĩnh viễn, **mang có giới hạn**, đổi miễn phí khi ở làng.
- Lên cấp không bật giữa trận; chờ hết quái quanh hero.

### 8.3 Năm phong cách, không thêm tiền tệ
Diện · Xuyên giáp · Khống chế · Tốc độ · Phòng thủ. Vũ khí quyết định đường chạy, thẻ quyết định phần thưởng, thú và trang bị bù số. Không có cách nào là bắt buộc để qua trùm.

### 8.4 Kỹ năng
Giữ 6 kỹ năng. Tự tung khi **đáng**: từ 3 con, hoặc đầu đàn/trùm, hoặc hero dưới 40% máu; và quái đã ở trong tầm ít nhất 0,6 giây. Chạm nút vẫn tung ngay.

### 8.5 Quái và trùm
- Mỗi loại quái một vai (xông, húc, ném, chắn trước, giáp, bay, gọi bầy). Một tốp tối đa hai vai; vai mới ra mắt một mình.
- Địa hình thành vũ khí: con húc đâm vách thì choáng. Hero tự bắn không ngừng được, nên dễ giết con húc trước khi kịp dụ (FACT `combat_controller.gd`). Vì vậy con dùng để dạy hay để mở đường có **giáp đá**: đòn thường chỉ làm mẻ, đâm vách giáp mới vỡ; kỹ năng không tự tung vào nó khi giáp còn. Hụt quá lâu thì đường vẫn tự mở.
- **Mỗi trùm một cách lợi địa hình**, làm đúng thì hở sườn 3 giây; không làm vẫn thắng được, chỉ lâu hơn. Vua Sừng Đá: dụ húc vào cọc đá (làm mới: hiện cú húc của trùm không biết va vào gì, FACT `boss.gd:100`). Thạch Vương: dụ húc gai pha lê. Gùm: dụ qua đất than. Hoả Gầm: đứng sát khi nó đập vòng. Tàn Lửa: dụ ra mép mai.

## 9. Level design và khám phá

**Để người chơi:** muốn biết sau khúc quanh có gì, và kể lại được mình đã tới đâu.

**Giới hạn thật của máy quay** (góc 59°): thấy khoảng 19 m phía trên hero, 8 m phía dưới, rộng 11–17 m. Vì vậy **không dựa vào mốc cao nhìn từ xa**. Thay bằng: vệt dẫn trên đất, mốc to theo bề ngang, và máy quay lướt 1,5 giây tới đích lúc đầu ngày. Đường chính chạy **bắc–nam** để hợp màn dọc.

| Khuôn | Hình | Cách chơi đổi ra sao |
|---|---|---|
| M Bãi mở | như hiện nay | ngày thở |
| B Bậc di tích | ba sân, tường nứt phá được | phá hay vòng |
| K Vòng khoá | thấy cửa trước, tìm chìa rồi quay lại | chọn thứ tự |
| D Đầm cầu | đảo nối cầu 4 m | giữ đầu cầu, bắn qua nước |
| R Hẻm rượt | một chiều, hiểm hoạ đuổi sau | dừng lấy hay chạy |
| T Tổ | sân vòng, giữa có tổ | tự quyết lúc đánh thức đợt kế |
| X Xác cự thú | xương sống là đường chính | đánh trong hành lang |
| V Đảo dung nham | hoãn tới vùng 4 | canh nhịp |

**Luật dựng:** đất phẳng (đường đạn, tìm đường và máy quay đều dựa vào đó). Nước là dải vẽ, có khối **chắn chân mà không chắn đạn**; phần này chưa có, phải làm lớp va chạm mới cho hero, quái và mũi tên dẫn đường. Lối rộng từ 4 m, vật cản lồi, không góc chữ U vì quái không tìm đường.
**Khám phá:** mỗi ngày một ngách ngoài đường chính. Thú cưỡi thành chìa khoá theo bốn tư chất Húc / Nhảy / Lội / Lửa, **chỉ chắn thưởng phụ**, cổng hiện sẵn icon thứ cần. Nơi cũ nhớ việc người chơi đã làm.

## 10. VFX, hoạt ảnh, âm thanh

**Để người chơi:** thấy rõ mình đánh ai, vũ khí đang làm gì, và né là do mình quyết.

**Chẩn đoán:** nền kỹ thuật tốt, thiếu phân cấp. Đòn thường rung chưa tới 1 điểm ảnh; trùm bị đánh thành khối trắng; sáu vũ khí trúng cùng một hình, một tiếng; quái ném đúng viên sỏi của hero (FACT `world.gd:192-202, 341`). Ảnh chụp bốn kỹ năng bậc 1 (Ná, Lao, Cung, Boomerang) cho thấy hình đạn đã đúng loại vũ khí; hỏng ở chỗ khác: lúc trúng cả đàn thành mảng trắng che mất đòn, và một nhịp sau không còn dấu vết ([ảnh](b4x/anh/ky_nang_bac_1.jpg)). Kỹ năng Nỏ, Ống thổi và bậc cao chưa chụp.

| Nguyên tắc | Nội dung |
|---|---|
| Ngôn ngữ | Đồ của làng: đá, gỗ, xương, sáng lên bằng hoa văn ngọc trên mai rùa. Đồ của địch: gai nhọn, lõi tối, viền đỏ |
| Thứ tự nhìn | vùng báo > hero > quái > đòn của ta > đồ rơi > trang trí |
| Đỏ | chỉ địch và vùng nguy hiểm được dùng |
| Ba pha | chuẩn bị – trúng – dư âm, có bảng mili giây cho từng đòn |
| Sức nặng | khựng riêng con trúng đòn, rung theo năm nấc, đồ rơi trễ 150 ms để cái chết được nhìn. Không đụng tốc độ thời gian; quay chậm vẫn chỉ khi hạ trùm |
| Cơ chế thấy được | mỗi vũ khí một dấu riêng ở đường bay, chỗ trúng và tiếng |
| Kỹ năng | tụ lực 0,4 giây, chỗ sẽ trúng hiện dấu ngà (khác vùng đỏ của địch) |
| Âm thanh | tiếng theo chất: vảy, lông thịt, giáp đá, pha lê; bỏ tiếng bom cho cú ném đá. Tiếng thật do công cụ tạo, chủ dự án nghe duyệt |
| Kỹ thuật | không thêm GPUParticles; vật liệu mới phải vào `warm.gd`; ngân sách hạt mỗi đòn ghi ở [b4x/05 §3](b4x/05_VFX_CAM_GIAC_DON.md) |

**Quy trình:** dựng phòng thử VFX trước; làm trọn một vũ khí làm chuẩn để duyệt, rồi mới nhân ra.

## 11. Luồng UI/UX

**Để người chơi:** lúc nào cũng biết nhìn vào đâu, gần tới đâu, mai có gì.

1. **Một hàng đợi** cho mọi thông báo. Đang đánh: chỉ còn vùng báo, số sát thương, máu.
2. **HUD mọc dần:** ngày 1 chỉ máu, ô ngày, nút kỹ năng; ngày 2–5 thêm gỗ đá và tab; ngày 8–14 thêm dần cho đủ bộ.
3. **Nhận món, ba hạng:** nhỏ 0,6 giây (bay vào tab) · vừa 2 giây (cũ → mới) · lớn 3 giây (hero vung thử). Chạm để bỏ qua.
4. **Dải chấm chương** dưới ô ngày: một chấm một ngày, cuối dải là mặt trùm.
5. **Thẻ chọn đường bằng tranh:** nơi đến, một phần thưởng, đầu lâu; bỏ dòng số gỗ đá.
6. **Tổng kết đêm ba nhịp:** thưởng → dải chấm → bóng "ngày mai".
7. **Vùng chạm** tối thiểu 48 dp; hiện ô vũ khí phụ chỉ 36 dp, nút thu cột 35×21 dp.
8. **Bỏ** hai dòng chữ hướng dẫn còn sót, trái luật đã chốt (`turtle_world.gd:514, 569`).

Sơ đồ màn hình hiện tại và phác thảo: [b4x/06](b4x/06_UI_UX_LUONG.md).

## 12. Asset cần bổ sung

| Nhóm | Slice (chương 1) | Để sau |
|---|---|---|
| Model 3D (ChatGPT vẽ concept trước) | ván cầu lành/gãy · tổ đá và vách nứt · đạn gai của quái · đá choáng nhỏ · cọc đá tổ tiên · Tê Giác Con (thử thu nhỏ model tê giác sẵn có trước) · mảnh giáp vỡ và động tác cúi đầu, quay đi của Vua Sừng Đá (thử ghép động tác đi sẵn có trước) | bộ xương cự thú · trứng lớn · đảo, bè dung nham |
| Tranh 2D | 8 hình thẻ nét · bia "thú ôm viên sáng" · vòng hoa văn mai rùa · 6–7 tranh bóng "ngày mai" · tranh nơi đến cho thẻ chọn đường | bích hoạ vùng 2–5 · 4 biểu tượng kiểu đòn |
| Tiếng (công cụ tạo, không tổng hợp bằng mã) | trúng theo chất · Ná, Lao · tụ lực, đá vỡ, lao cắm · quái lấy đà, choáng · con non kêu, trùm rống xa · đá lở | bốn vũ khí còn lại |
| Dùng lại, không cần mới | bia, trụ, cổng, lồng, vách đá, khúc gỗ rỗng, quả đá rêu, tranh mặt trùm | lều cháy, chuông, phượng bay xa |

Ảnh và tiếng mới phải thêm vào `tools/goi_dau.txt`. Vật liệu, shader mới vào `warm.gd`.

## 13. Lộ trình theo mức ưu tiên

Mỗi mức chỉ mở khi mức trước được duyệt. Baseline 1.5 giữ nguyên suốt quá trình.

| Mức | Nội dung | Ra được gì | Cổng |
|---|---|---|---|
| **P0** | Slice mốc A, **bản thô ngày 1–3**: lịch mới, ba ngày có chuyện và địa hình thô, Ná/Lao đổi cách chạy, thẻ nét, kỹ năng biết chờ, trận đánh không bị thông báo che | Trả lời câu "chơi có vui hơn không" trước khi tốn công vẽ | **Chủ dự án chơi, duyệt hướng** |
| **P1** | Slice mốc B, **trọn 7 ngày đạt chất lượng**: địa hình và chuyện ngày 4–7, trùm, đòn đánh, VFX, tiếng, UI, cảnh nhận món | Một chương hoàn chỉnh | Lead nghiệm thu |
| **P2** | Slice mốc C: hồi quy, bản lưu cũ, 6 người mới và 1–2 người cũ chơi thật | Số liệu người chơi | **Chủ dự án duyệt làm tiếp hay sửa** |
| **P3** | Chương 2 Hang Pha Lê: khuôn K, X; Cung, Boomerang; mốc bậc 2; máu quái ngày theo vùng; Mèo, bích hoạ | 15 ngày liền mạch | người chơi thật |
| **P4** | Chương 3–4: lấp ngày 28–39; khuôn V nếu cần; 10 thẻ nét còn lại; ba vũ khí còn lại; cơ chế trùm | 40 ngày | người chơi thật |
| **P5** | Chương 5, kết truyện, chế độ đi tiếp dùng lại khuôn và chuyện | trọn 45 ngày | chủ dự án |

**Hoãn, không đưa vào mức nào:** roguelite đi lại chặng, mô phỏng nhu cầu dân làng, chênh cao thật, minimap, hạ góc máy quay, PvP, cửa hàng tiền thật, thêm vũ khí, trang bị, thú, công trình.

## 14. Chi phí, rủi ro, kiểm thử

### 14.1 Chi phí
"Điểm công" là cỡ tương đối do agent ước, sai số ±30%, **không phải giờ đồng hồ**.

| Gói | Điểm công |
|---|---|
| Chương 1 (Vertical Slice, bắt buộc) | khoảng 133 |
| Chương 2 | 60–75 (dùng lại khung, khuôn R, D, T, B) |
| Chương 3 | 45–60 |
| Chương 4 | 50–80 (cao nếu làm đảo dung nham) |
| Chương 5 và kết | 25–40 |
| Vũ khí, thẻ, VFX còn lại | 40–60 |

**Thước đo thật:** batch B4.3.2 (bản đồ, thuần hoá thú, kế hoạch ngày, bảo vệ bản lưu) chạy khoảng **8 giờ đồng hồ** với các agent song song, cộng khoảng nửa ngày ổn định (FACT, lịch sử commit 29–30/12). ƯỚC TÍNH chương 1 lớn gấp đôi: **khoảng 2–4 ngày máy chạy**. Phần chờ lâu hơn là vẽ, tạo tiếng, chủ dự án duyệt và người chơi thử.

Phân loại từng đề xuất (tận dụng, mở rộng, asset mới, đổi kiến trúc, rủi ro bản lưu, hiệu năng): bảng 32 dòng ở [b4x/08 §2](b4x/08_KY_THUAT_QA.md).

### 14.2 Bản lưu và hệ thống đã nghiệm thu
- **Lịch theo bản lưu.** Lượt chơi mới ghi `rua.cal = 2`. Bản lưu cũ không có khoá này nên chạy đúng lịch cũ, không chuyển đổi gì. Lịch mới được tính là lịch cũ dịch đi 2 ngày sau vùng 1, nên file dữ liệu vùng 2–5 không phải sửa. Vài chỗ trong mã tính thẳng theo số ngày (cấp đồ rơi `progress.gd:350`, thưởng đêm, skin, chỉ tiêu nhiệm vụ, ô rương) sẽ lệch 2 ngày nếu bỏ sót; gom về một hàm "ngày cân bằng" và đưa hết vào test.
- Rút vùng 4 còn 13 ngày làm ở P4, nhưng **phải chốt trước khi phát hành lịch mới** ra ngoài. Slice dùng thư mục lưu riêng, bản lưu thử bỏ được, nên chưa bị ràng buộc.
- `schema_version` giữ 3. Chỉ thêm khoá có mặc định. Mỗi phần có công tắc tắt về hành vi 1.5.
- Lưới an toàn hiện có: 121 phần kiểm, 7.143 điểm kiểm, khoảng 15 phút với 2 Godot.

### 14.3 Rủi ro lớn nhất
| Rủi ro | Khả năng | Phòng |
|---|---|---|
| Phạm vi phình | cao | bản thô duyệt trước; có thứ tự cắt sẵn trong kế hoạch slice |
| Hero tự bắn chết con húc trước khi người chơi kịp dụ, hỏng ngày 1, 3, 4 | cao nếu không xử lý | giáp đá, kỹ năng nhịn, đường tự mở; thử đầu tiên |
| Chơi một ngón không hợp với "đứng đúng chỗ", nhất là Lao phải dừng | vừa | thử ngay ở bản thô, trước khi vẽ |
| Vách, nước làm quái hoặc hero kẹt (quái không tìm đường) | vừa–cao | vật cản lồi, lối từ 4 m, quái kẹt thì rút về; công tắc `terrain` |
| Sót một chỗ tính theo ngày, vùng 2 lệch độ khó | vừa | test bắt buộc: lịch cũ = lịch mới ở mọi ngày vùng 2–5 |
| Ghi đè bản lưu thật khi thử | vừa | thư mục lưu, địa chỉ web riêng; chép dự phòng trước |
| Giật do shader mới | cao | `warm.gd`, đo trên trình duyệt thật |
| Trẻ em không hiểu "lũ nhỏ bị lạnh" qua hình | chưa biết | câu hỏi riêng khi thử người chơi |
| Vẽ, tiếng về trễ | cao | xin ngay từ đầu; thiếu thì dùng đồ sẵn có, không chặn |

### 14.4 Kiểm thử
Hai lớp tách bạch:
- **Máy kiểm:** hồi quy ở hai cấu hình (tắt hết, bật hết công tắc), bản lưu cũ, không kẹt chuỗi, hiệu năng. Bot chỉ tìm lỗi, **không kết luận vui hay không**. Cổng cân bằng bot 12/12 cũ vẫn chưa đạt; không dùng làm điều kiện cho slice.
- **Người chơi thật:** 6 người chưa từng chơi, thêm 1–2 người đã chơi 1.5, không giải thích trước, quay màn hình, hỏi lại hôm sau. Bộ câu hỏi và ngưỡng ở [kế hoạch slice, mục 8](VERTICAL_SLICE_PLAN.md).

---

## 15. Mở khoá và tiến trình dài hạn (02/01/2027 — ĐỀ XUẤT, chờ chủ dự án duyệt)

45 ngày là chiến dịch chính, không phải toàn bộ game. Từ sau trùm đầu người chơi có thêm việc tự chọn, không phải đợi tới ngày 45. Mục này nối vào mục 6 và 13; chỗ nào lịch mở ở mục 6 khác bảng dưới thì **mục 6 còn hiệu lực cho tới khi bảng dưới được duyệt**.
Hồ sơ chi tiết: [b4x/tien_trinh/](b4x/tien_trinh/) (A nghiên cứu, B ma trận từng ngày, C hoạt động, D chiều sâu, E giao diện, F hệ thống và rủi ro, N1–N2 sáu game tham khảo).

### 15.1 Chọn ba nhóm, một vòng
> Chọn việc ở **cổng đá trên lưng thú** (buổi sáng, không tốn ngày) → thắng thì có **cách chơi mới** → dùng nó ở ngày săn, đêm, trùm → quay lại lấy dấu sao.

| Nhóm | Là gì | Khác hệ đã có ở đâu |
|---|---|---|
| A. Thám hiểm di tích | chuyến 3–5 phút nhiều phòng: dụ thú phá đá, né bẫy, cứu người, rương giấu | ngày săn là gom đồ trước chuông; di tích không gom, không đồng hồ, phòng trước mở phòng sau |
| B. Săn thú đặc biệt | một con có tên: chọn mục tiêu → chuẩn bị → lần dấu → đối đầu | thuần thú cho **con để cưỡi**; săn cho **liên kết** (một khả năng), không cho thêm thú |
| C. Tinh thông vũ khí | chọn 1 trong 2 biến thể đổi cách chạy, hoặc giữ Gốc | không cấp, không thanh kinh nghiệm, không đếm số quái |

### 15.2 Sơ đồ tiến trình
```
hạ trùm 1 (7) ── lên Ma Mút (8) ── CỔNG ĐÁ (9)
                                     ├─ Tiếp tục hành trình ── 45 ngày, 4 trùm nữa
                                     ├─ Thám hiểm ── Giếng Đá (9) ─ D2 (14) ─ D3 (18) ─ D4 (36)
                                     │                  └ thắng → biến thể Ná ─┐
                                     ├─ Săn thú ── Chuồng + cưỡi lợn ─ Heo Đá Già (13) ─ S2 (23) ─ S3 (34) ─ S4 (38)
                                     │                                   └ thắng → liên kết thú ─┤
                                     └─ Tinh thông ◄──────────────────────────────────────────┘
                                        đem cách chơi mới vào ngày săn, đêm, trùm → lấy dấu sao còn thiếu
```
Chỉ **Giếng Đá** được dựng ở đợt đầu. Các nơi khác chờ người chơi thật nói Giếng Đá đáng vào lại.

### 15.3 Feature Unlock Matrix
| Hệ | Sớm nhất | Điều kiện thật | Trải nghiệm đầu | Chơi lại | Thưởng | Ảnh hưởng hành trình chính | Mục tiêu kế |
|---|---|---|---|---|---|---|---|
| Săn ngày, giữ đêm | 1 | – | gom, đánh, giữ lều | mỗi ngày | như cũ | là hành trình chính | trùm vùng |
| Vũ khí, tiến hoá | 1 | Bàn, hạ trùm, cứu người | nhận rồi ném thử | đổi, nâng | như cũ | cổng sức mạnh | bậc kế |
| Thẻ nét | 1 | lên cấp | chọn 1 | đổi 3 ô | cách đánh | nhẹ | đủ bộ 3 |
| Cự thú, đồ cự thú | 8, 10 | hạ trùm | chế một món, xem đêm | đổi món | như cũ | giữ đêm | món kế |
| Thú cưỡi | 10 | dựng Chuồng | cưỡi lợn | đổi con | con để cưỡi | đi nhanh | Chuồng cấp sau |
| Cửa hàng, Quà, Nhiệm vụ | 11–14 | tới vùng 2, có Mèo | nhận một món | theo ngày trong game | như cũ | nhẹ | – |
| **A. Di tích** | 9 | hạ trùm 1, đã lên Ma Mút | Giếng Đá | 3 sao, kỷ lục | biến thể vũ khí; sao: đồ trưng bày | không tốn ngày, không bắt buộc | đủ sao, Săn thú |
| **B. Săn đặc biệt** | 13 | Chuồng, đã cưỡi lợn | Heo Đá Già | 3 sao | liên kết thú | như trên | con kế |
| **C. Tinh thông** | 9 | thắng di tích của loại đó | đổi Gốc/A/B rồi thử ngay | đổi miễn phí | cách chạy mới, có được có mất, DPS ±10% | đổi cách đánh | loại kế |

Bảng từng ngày 1–45: [B_MA_TRAN_MO_KHOA.md](b4x/tien_trinh/B_MA_TRAN_MO_KHOA.md). Ngày chỉ là mốc sớm nhất để khỏi dồn; việc đã làm được mới là thứ mở.

### 15.4 Luật chung
1. Không tốn ngày, không vé, không hết hạn, không đồng hồ ngoài đời. Thua hay bỏ về: đầy máu, không mất gì.
2. Không rơi gỗ, đá, Vỏ Sò, Lõi, kinh nghiệm, trang bị, nên không farm được. Mỗi thưởng nhận đúng một lần.
3. Cổng có bốn ô. Ô khoá cho thấy **thứ sắp mở, phần thưởng, còn thiếu gì** (hình và tối đa ba từ), nhưng không lộ người, nơi hay chuyện của ngày chưa tới.
4. Khoá ở ngày trùm, lúc chuẩn bị đánh lại và ba đêm vây 43–45.
5. Lưu thêm khoá tuỳ chọn trong `rua` (`side`, `variant`, `bond`); `schema_version` vẫn 3; tắt được bằng công tắc.

### 15.5 Học gì từ sáu game
| Game | Lấy | Không lấy |
|---|---|---|
| Dave the Diver | xen kẽ nhiều loại việc trong một ngày, việc phụ nối về chỗ ở | quá nhiều hệ nhỏ |
| Monster Hunter Rise | chọn mục tiêu trước, mỗi con một cách đánh, thưởng dẫn tới một món | săn lặp để đủ nguyên liệu |
| Hades | biến thể đổi **đúng một hành vi**, thưởng lần đầu hữu hạn, độ khó tự chọn | đi lại từ đầu mỗi lần thua |
| Valheim | vật của trùm là chìa mở việc mới | lần mò không lời |
| Cult of the Lamb | chuyến ngắn rồi về làng, mang về một thứ thấy được | thanh đói, lòng tin, mất khi vắng |
| The Wandering Village | chỗ ở nằm trên con thú, lộ trình có ngã rẽ | nuôi con thú bằng thanh chỉ số |

Phần lớn là tài liệu chính thức hoặc trang bên thứ ba và suy luận; **chưa xem video chơi, không có số liệu giữ chân**. Một số trang Steam, Capcom, Devolver không mở được. Nguồn từng dòng ở N1, N2.

### 15.6 Ưu tiên và chi phí (ước tính, giờ agent)
| Mức | Việc | Giờ | Asset mới |
|---|---|---|---|
| **MUST** | Khung chuyến phụ + cổng đá; Giếng Đá; hai biến thể Ná | 10–12 + 6 + 5 | 0 |
| **MUST, sau khi chủ dự án chơi** | Săn Heo Đá Già; liên kết Lợn Gai | 7 | 0 (thử trước vì thú cưỡi không có động tác đánh) |
| **SHOULD** | D2–D4, S2–S4, biến thể ba loại vũ khí kế; bản đồ 45 ngày thôi lộ ngày sau; kệ trưng bày | 30–40 | 12 icon biến thể, 4 ảnh bìa |
| **COULD** | sự kiện bất ngờ trên ngày săn; thẻ cổ; biến thể Ống thổi, Nỏ | 15–25 | 10 icon |
| **Bỏ** | tinh thông bằng kinh nghiệm, dòng trang bị mới, vé, tiền mới, PvP, nhiều người, gacha, battle pass | – | – |

### 15.7 Gắn với ngày 8–45
Chuyến phụ chỉ vào buổi sáng, đã xuống đất thì thôi, nên không làm lỡ bước chuyện, chuông hay đêm. Bỏ hết chuyến phụ vẫn đi hết 45 ngày. Mã nằm nhánh riêng `b4x/tien_trinh`, không trộn với phần ngày 8–45 (`b4x/tron_bo`).

### 15.8 Kết quả bản thử đầu tiên: Giếng Đá (02/01/2027, chờ chủ dự án chơi)
Đã dựng: cổng đá nhô lên mỗi sáng, chuyến **Giếng Đá**, hai cách bắn Ná mới. Phần dựng sau ở 15.9.

| Phòng | Người chơi làm gì |
|---|---|
| 1 Cửa | dụ lợn giáp đá húc vỡ tảng chắn |
| 2 Ba ổ | dập ba ổ quái; rương kín sau bức tường nứt, tự nghĩ ra cách phá (**Sỏi đôi**) |
| 3 Đá lăn | vác lõi về bệ qua ba làn đá lăn |
| 4 Tê giác | né cho nó húc đá ba lần, nhặt **Sỏi nạp** |
| 5 Thử ngay | hai tốp quái, chỉ Ná bắn, để cảm được cách bắn mới |
| 6 Cứu dê con | đứng cạnh phá lồng khi quái kéo tới; dê chạy theo mình |
| 7 Chạy | đá khổng lồ đuổi trong hẻm tới cửa ra |

- **Sỏi đôi:** chạy đủ một giây thì bắn hai viên vào hai con. **Sỏi nạp:** chạy thì nạp, đứng lại thì xả tối đa bốn viên. Lực khi chơi đúng cách chênh Sỏi thường 7–11% (đo bằng mô phỏng nhịp bắn, chưa đo trận thật).
- Ba sao: qua giếng, mở rương kín, không bị đá lăn trúng. Sao chỉ để khoe, chưa có kệ trưng bày.
- Máy chơi hết chuyến trong 98–112 giây vì nó biết sẵn đường; **chưa biết người thật mất bao lâu**, mục tiêu vẫn là 3–5 phút.
- Hai cách bắn thấy rõ nhất khi Ná ở ô chính. Ngoài giếng bốn vũ khí cùng tự bắn nên khác biệt loãng đi: đây là rủi ro lớn nhất của nhóm C.

### 15.9 Dựng thêm sau Giếng Đá (02/01/2027, chờ chủ dự án chơi)
**Heo Đá Già (săn, từ ngày 13, cần đã có Lợn Gai).** Lần theo dấu chân → lấy bụi quả làm mồi → đặt mồi cho heo ra khỏi ổ → heo húc vỡ vách rồi chạy, mình cưỡi Lợn Gai đuổi theo, áp sát lúc nó hụt hơi để húc rơi từng mảng giáp → trận cuối ở hõm đá, heo cúi đầu chịu thua chứ không chết. Thưởng: Lợn Gai húc rơi giáp đá ở mọi nơi. Ba sao: thắng, vỡ hết giáp trước khi tới hõm, không trúng đòn.

**Hầm Pha Lê (di tích thứ hai, từ ngày 14).** Trụ pha lê bắn một tia sáng, tia quay theo chỗ mình đứng. Soi mắt đá để mở cửa, vác pha lê thắp trụ thứ hai, soi hai mắt, nhận Lao chông, rồi lái tia đốt từng đợt bọ và bọ chúa. Rương kín mở bằng một mắt đá khuất. Ba sao: qua hầm, mở rương, dưới 2 phút 30.

| Vũ khí | Kiểu thứ hai | Đổi cách chơi thế nào | Mở bằng |
|---|---|---|---|
| Ná | Sỏi nạp, Sỏi đôi | chạy rồi dừng xả / chạy không nghỉ | Giếng Đá |
| Lao | Lao chông | cắm lao xuống đất, dụ quái giẫm qua | Hầm Pha Lê |
| Cung | Tên xâu | đứng cho quái thẳng hàng | 12 mũi trúng từ hai con |
| Boomerang | Xoáy quanh | áp sát, boomerang xoay quanh người | 10 con hạ ở gần |
| Ống thổi | Vệt độc | chạy, để lại vũng độc sau chân | 8 con chết vì độc khi đang chạy |
| Nỏ | Tên ép | hất quái vào đá, cây | 8 lần hất trúng vật cản |

Sức mỗi kiểu khi chơi đúng cách nằm trong 0,88–1,09 lần kiểu gốc (đo 24 giây trong thế giới game, quái dựng sẵn). Chơi sai cách thì yếu hơn, thấp nhất 0,68.

**Cần chủ dự án quyết:** khung trên và ngày mở · dời ngày mở công trình, vũ khí, đồ cự thú theo bảng B (đổi cân bằng) · biến thể có từ ngày 9 và bỏ mốc hành vi cộng dồn ở mục 8.1 · câu "bóng ngày mai" ở mục 2, 11, 12 trái yêu cầu không gợi ý ngày sau, đề nghị bỏ.

**Nghiệm thu:** chỉ người chơi thật trả lời được có vui không. Bot và bài kiểm chỉ nói là chạy được.

## D. Điều chưa chắc
- Chưa có số liệu người chơi bỏ game ở đâu; mục C5 là dự đoán.
- Chưa ai chơi tay liền mạch ngày 3–45 trong đợt này; chưa nghe đánh giá âm thanh.
- Số thẻ, hệ số vũ khí, lượng gỗ đá 7 ngày đều là số thử đầu, phải đo.
- Lịch vùng 2–5 là khung. Chỉ chương 1 đã viết chi tiết từng ngày.
