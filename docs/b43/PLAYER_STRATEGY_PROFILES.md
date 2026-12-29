# B+ — Bốn kiểu chơi và hành trình 45 ngày

Ngày 29/12/2026. **PROPOSAL, chờ duyệt.** Thiết kế gốc: [GAMEPLAY_DEPTH_BPLUS](GAMEPLAY_DEPTH_BPLUS.md). Số trong bài là **ESTIMATE** từ [mô hình](mo_hinh_bplus/), không phải kết quả chơi.

Đây **không phải class**. Game không hỏi, không gắn nhãn, không khoá. Bốn kiểu chỉ là cách kiểm xem luật B+ có nuôi được nhiều cách chơi không.

## 1. Tóm tắt

| | A. Nhà thám hiểm | B. Thợ săn | C. Nhà xây dựng | D. Người thuần thú |
|---|---|---|---|---|
| Muốn | thấy nơi mới, vét rương | hạ con to, nuôi vũ khí | làng vững, đêm yên | đủ đàn thú |
| Ưu tiên lối | R, D | A, D | M | D, A |
| Vũ khí hợp | Boomerang, Cung | Lao (mạnh lên trùm), Nỏ | Ná, Ống thổi | Cung, Ống thổi |
| Thú hợp | Thằn Lằn Gió, Phượng, Ngựa Vằn | Tê Giác, Báo Đốm, Nghê | **Dê Núi**, Chim Mỏ Sọ, Giáp Long | con đang theo dấu cần gì thì cưỡi con đó |
| Cự thú hợp | Ba Sừng (thêm 20 giây) | Ma Mút, Tê Tê | đổi theo nhà đang có | Ba Sừng ban ngày |
| Xây trước | Kho, Bàn, Chuồng | Bàn 5, Lò rèn, Bếp | Lều, Lán, Mỏ, rồi Rào, Đài | Chuồng 3, Bàn, Rào |
| Hơn người khác ở | trang bị | Lõi, vũ khí | gỗ, là thứ nghẽn | thú |
| Trả giá | ít Lõi nhất | ít gỗ nhất, đông quái | không thú săn, không thứ hiếm ở ngày mạch | ít trang bị nhất; phải bỏ 350 vật liệu lên chuồng 3 |
| Nguy ở đâu | tham mẻ cuối, trễ nhiều | hero khoẻ, nhà mỏng | đêm ngày 6–20 khi dồn kinh tế | đêm 11–13 nếu dồn chuồng quá sớm |

## 2. Có kiểu nào trội không

Cộng dồn tới ngày 45, luật B+ sau phản biện, chuồng lên theo nhịp bot:

| Kiểu | Gỗ | Đá | Vỏ Sò | Lõi Thú | Cấp trang bị được phát | Thú săn được |
|---|---|---|---|---|---|---|
| A | 2.211 | 2.363 | 13.793 | 95 | **284** | 10,8 |
| B | 2.187 | 2.349 | 13.757 | **110** | 269 | 7,2 |
| C | **2.384** | 2.274 | 13.632 | 101 | 260 | 0 |
| D | 2.230 | **2.388** | 13.634 | 104 | 259 | **13,5** |
| Đổi luân phiên | 2.272 | 2.334 | 13.686 | 103 | 266 | 8,1 |
| *Luật cũ: luôn lối dữ* | *cộng 6.271* | | *14.362* | *120* | *272* | – |
| *Luật cũ: luôn an toàn* | *cộng 4.136* | | *13.289* | *93* | *224* | – |

Đọc bảng:

- **Không kiểu nào hơn hoặc bằng kiểu khác ở mọi cột.** Đã thử chín tổ hợp hệ số: kết luận đứng ở tám. Trượt ở tổ hợp thấp nhất (thu 20%, mạch ×1,6): khi đó đổi luân phiên trội hơn kiểu C. Vì vậy mạch đặt ×2,0, và số này phải đo lại ở B4.5.
- **Chênh lệch tổng thu rất nhỏ:** gỗ 9%, Lõi 16%, trang bị 10%. Bốn kiểu khác nhau ở **thú, thứ tự có đồ và cách tiêu**, không ở giàu nghèo. Mặt tốt là không ai bị phạt nặng; mặt xấu là người chơi có thể thấy "đi đường nào cũng vậy". HYPOTHESIS, cần góp ý.
- Mọi kiểu ít gỗ đá hơn "luôn lối dữ" cũ 26–28%, nhiều hơn "luôn an toàn" cũ khoảng 10–13%.

## 3. Người thuần thú có tự làm yếu tới mức không qua được không

Đây là câu hỏi quan trọng nhất về D (MD-25). **Trả lời: có lý do để tin là không kẹt, nhưng chưa chứng minh. HYPOTHESIS.**

| Mặt | D so với kiểu cao nhất | Đánh giá |
|---|---|---|
| Gỗ | −6% so với C | nhỏ |
| Lõi | −5% so với B | nhỏ |
| Trang bị | −9% so với A | vẫn hơn 224 của lối an toàn cũ |
| **Chuồng 3** | 350 vật liệu | **đây mới là chỗ nguy:** nếu dồn trước ngày 13 là bỏ khoảng 4 ngày thu, đúng lúc nhà còn mỏng và sắp gặp Thạch Vương |

Căn cứ đỡ (FACT, log `docs/do_can_bang/b4/`): bot **luôn đi lối an toàn, không mở rương lối, không vào cửa hàng, không xem quảng cáo** qua cả năm vùng ở 3 seed, thua tổng cộng 1 đêm. Tổng thu mô hình của bot đó là 4.136 gỗ đá; D dưới luật B+ là 4.618, trừ hẳn 350 cho chuồng vẫn còn 4.268.

Chỗ lập luận chưa đủ:

- Bot đó cũng lên chuồng 3, nhưng mãi ngày 24–27. **Chưa ai thử dồn chuồng trước ngày 13.**
- Log có trước B4.1, B4.2, B3.2; bot không mất thời gian lần vết.
- Một bot luôn về trễ (seed 7) kẹt ở vùng 4, thua 121 đêm. Mất 30% đồ liên tục mới là thứ giết người chơi, và D hay lần vết xa nên dễ trễ hơn.

Vì vậy mốc `.3` có thêm một lượt bot ngắn: ngày 6–13, dồn chuồng 3 trước mọi thứ, 3 seed. Hỏng thì báo chủ dự án, không tự tăng thưởng.

**Cách bù (sửa MD-25).** Món trang bị của B chỉ đáng khoảng 13 Vỏ Sò. Thay bằng:

1. Thú vừa cứu **chở về 12 gỗ, 12 đá**, đúng bằng phần gỗ đá rương lối đang cho; ở B+ rương không còn phần này. Chỉ nhận khi tự dắt về trước khi hết hoàng hôn.
2. Con thứ 4, 8 và 12 mỗi mốc cho **1 Lõi Thú**, một lần duy nhất. Chỉ đếm con **bắt bằng dấu chân**; con có sẵn trong bản lưu cũ không tính và không nhận bù.
3. Nếu đang trong ngày cuối không kịp về: thú ở lại, mai còn dấu; không mất vĩnh viễn.

Số chưa chốt. Mốc `.8` so bốn kiểu bằng bot; nếu D thua nhiều hơn kiểu khác trên 3 đêm cả chiến dịch thì báo chủ dự án, không tự tăng thưởng.

## 4. Chuyển kiểu giữa chừng

| Từ → sang | Cách | Mất gì |
|---|---|---|
| bất kỳ → D | sáng nay chọn lối có dấu | không gì, dấu cũ còn nguyên |
| D → B | đi A thay D; đổi thú giáp dày (cấp chung nên dùng ngay) | con đang theo lùi lại |
| C → B | dừng Lán, Mỏ; dồn vào Bàn, Lò rèn | khoảng 3–5 ngày vật liệu |
| B → C | đi M vài lần | Lõi chậm khoảng 2 mỗi lần bỏ A |

Không thao tác nào tốn Ngọc, không khoá, không phá công trình.

## 5. Hành trình 45 ngày

Mọi dòng "vì sao" là ý đồ thiết kế, **chưa kiểm với người chơi**.

### 5 phút đầu và ngày 1

- **Cần:** hiểu kéo để chạy, tự đánh, chuông là phải về.
- **Lựa chọn:** một lối. Chặt thêm vài cây hay về sớm; góp gỗ vào Bàn hay để dành.
- **Bỏ qua:** không gì đáng kể, đêm đầu chỉ 6 quái một cổng.
- **Ngày sau:** Bàn xong thì có Lao.
- **Bốn kiểu:** chưa khác nhau, và không nên khác.
- **Động lực:** thứ đầu tiên mọc trên lưng thú; sáng mai là nơi khác.

### Ngày 3: lần đầu chọn đường

- **Cần:** đồ cho hero, gỗ cho rào hoặc chòi. **Lựa chọn:** R / M.
- **Vì sao:** R có hai lượt trang bị khi còn thiếu ô; M đủ nâng một công trình.
- **Bỏ qua:** loại kia, đợi vài ngày. **Ngày sau:** R dễ cứu Bụp hơn; M đứng vững đêm 4 ba cổng.

| A | B | C | D |
|---|---|---|---|
| R | R, hero khoẻ để đánh | M | R, chưa có thú để theo |

### Ngày 5: trùm đầu

- **Cần:** lấy Đá Tim, đứng vững trước Vua Sừng Đá. **Lựa chọn:** về sớm xây rào hay vét thêm. **Bỏ qua:** phần đồ cuối ngày.
- **Ngày sau:** Ma Mút, tiến hoá, chuồng, lều đều mở.
- **Bốn kiểu:** C về sớm nhất; B tin vào vũ khí. **Động lực:** cự thú mới tới, từ mai có thú để tìm.

### Ngày 10: có Mèo, Cung, Gấu Băng

- **Cần:** Lõi cho Cung, trang bị cho đêm 11 (46 con). **Lựa chọn:** R / A.
- **Bỏ qua:** 2 Lõi hoặc 2 món đồ. **Ngày sau:** Cung lên bậc, hoặc hero trâu hơn.

| A | B | C | D |
|---|---|---|---|
| R; Kho 3 | A; Bàn 3 | R rồi về dựng Lán; Lều 2 | A, vì hôm nay không có dấu; Chuồng 2, **chưa** vội Chuồng 3 |

- **Động lực:** mai có dấu chân; 13 là Thạch Vương; biết còn bao nhiêu con ở vùng này.

### Ngày 20: Đồng Tro, có Vèo

- **Cần:** mở vũ khí thứ hai, chuẩn bị **đêm Dơi 21** (icon "đêm mai" hiện từ sáng nay). **Lựa chọn:** D (Phượng Đất nếu đã có Chuồng 3, không thì con bậc 2–3 còn thiếu) / A.
- **Bỏ qua:** nếu lấy Phượng thì Ống thổi chậm bậc. **Ngày sau:** 21 là D / M: Phượng hụt hôm qua, hay vật liệu cho đài.

| A | B | C | D |
|---|---|---|---|
| D | A | để dành, sáng mai nâng Đài | D; mai chọn giữa thú và nhà |

- **Động lực:** con nhanh nhất vùng; Gùm ngày 25.

### Ngày 30: giữa Núi Lửa, đêm Dơi

- **Cần:** gỗ, để đá đang dư thành Lò gạch hoặc Tháp đồng. **Lựa chọn:** R / M, và có về sớm xây hay không.
- **Bỏ qua:** hai lượt đồ, hoặc một công trình. **Ngày sau:** câu thoại sáng 31 nói dơi có phá lều không; 31 lại là D / R.

| A | B | C | D |
|---|---|---|---|
| R, chịu đau ở lều | R, hero đứng cạnh lều đánh dơi | M hôm 29 và 30, Lò gạch 2 | hôm 29 theo Giáp Long, hôm nay M |

- **Động lực:** thấy ngay nhà mới đỡ được dơi hay không; cứu Gầm ngày 33.

### Ngày 40: Hoả Gầm

- **Cần:** rào, lều, vũ khí bậc 7. **Lựa chọn:** đánh ngay hay chuẩn bị thêm một lượt (luật đã có); cự thú nào.
- **Bỏ qua:** một ngày nếu chuẩn bị thêm. **Ngày sau:** Rồng, Tượng Tim, Đất Xanh.
- **Bốn kiểu:** B dễ nhất nhờ vũ khí; C nhờ rào, lều; A nhờ trang bị; D cần dùng Lõi đã tích để theo kịp.
- **Động lực:** cảnh đổi từ đỏ sang xanh.

### Ngày 45: đêm cuối

- **Cần:** tiêu hết những gì đang giữ. **Lựa chọn:** vật liệu cuối vào rào hay đài; cự thú; vũ khí trùm hay vũ khí bầy.
- **Bỏ qua:** để dành không còn nghĩa. **Ngày sau:** thắng thì Hươu Thần tới; thua thì làm lại ba đêm vây như luật hiện nay.
- **Động lực:** giữ được Đất Xanh.

### Sau ngày 45

| A | B | C | D |
|---|---|---|---|
| nốt các con nhanh | nuôi vũ khí còn lại | xây nốt trên cự thú khác | **mục tiêu rõ nhất:** còn khoảng 1–5 con |

- **Lựa chọn:** chu kỳ D/R/A/M chạy tiếp; Hươu Thần hay con cũ.
- **Khi đủ thú và xong nhà thì hết quyết định.** Đây là giới hạn đã biết của Alpha; thử thách ở B4.6 mới giải.

## 6. Cách kiểm bốn kiểu

| Kiểm | Khi nào | Đạt khi |
|---|---|---|
| Bốn chính sách chọn lối cho bot, 1 seed mỗi kiểu, từ ngày 1 tới 55 | mốc `.8` | cả bốn tới ngày 46; không kiểu nào thua quá 5 lần liền ở một đêm. Hỏng thì báo, không tự chỉnh |
| Tỉ lệ người chơi chọn từng loại | B4.5, Alpha | không loại nào dưới 10% hoặc trên 50% ở ngày có mặt |
| Hỏi người chơi: "đêm qua vì sao đau?", "hôm nay vì sao chọn lối này?" | người lạ chơi thử ở `.8`, Alpha | trả lời được bằng lý do trong game, không phải "chọn đại" |
| Bao nhiêu lần về sớm để xây | Alpha | trên 0 ở đa số người chơi, tăng vào ngày có đêm có tên |

Bot chứng minh **qua được**, không chứng minh **vui**.
