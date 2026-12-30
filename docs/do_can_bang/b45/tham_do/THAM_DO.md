# Thăm dò: chơi từ ngày 1 (Lead, 31/12/2026)

**Thăm dò, không dùng để tuyên bố đạt cửa.** Thiết kế ghi trước khi chạy: [GHI_TRUOC.md](GHI_TRUOC.md). Kiểu C với P1b được chọn sau khi đã thấy số của N2. Mọi chuỗi được báo, 0 lỗi, 0 treo. Cây đo `4dffde0`, seed 43, 47, 53. Từng chuỗi: [bang.csv](bang.csv).

N1 = luật hiện tại, bot cũ (chuỗi dựng, chỉ đo tới ngày 45) · N2 = luật hiện tại, nâng Kho và sửa bàn trước · N3 = hệ số sửa 0,10, bot cũ · N4 = hệ số 0,10, nâng Kho và sửa bàn trước.

## Kết quả (FACT)

| | N1 | N2 | N3 | N4 |
|---|---|---|---|---|
| A, B, D: số chuỗi kẹt | 0/9 (tới ngày 45) | 0/9 (tới ngày 55) | không đo | không đo |
| **C: số chuỗi kẹt** | **2/3** (trùm ngày 25) | **3/3** (trùm ngày 40) | **1/3** (trùm ngày 40) | **2/3** (trùm ngày 40) |

- N2 tới ngày 55: **9/12**. Dồn Kho trước không qua được cổng; nó dời chỗ kẹt của kiểu C từ ngày 25 sang ngày 40. C seed 53 qua được với bot cũ thì lại kẹt.
- **Sáu chuỗi kẹt ở trùm ngày 40 đều thua 9/9 đêm từ ngày 31 tới 39** và cuối mỗi đêm Kho đều hỏng, sức mang còn 30 món. Ba chuỗi C tới được ngày 55 thua 0/9 đêm ở đoạn đó. Không có trường hợp ở giữa.
- Kiểu C, gộp hai cách chơi: hệ số 0,25 kẹt 5/6, hệ số 0,10 kẹt 3/6. Mẫu quá nhỏ để kết luận.

## Vì sao kiểu C sập: bàn chế tạo không lên cấp

[ban_c.csv](ban_c.csv), 10 chuỗi C qua được ngày 25:

| | 4 chuỗi sống (N1 53, N3 47, N3 53, N4 43) | 6 chuỗi kẹt ở ngày 40 |
|---|---|---|
| Cấp bàn chế tạo sáng ngày 28 | **5, 5, 5, 5** | **1, 2, 2, 2, 1, 1** |
| Lực lúc vào đêm 31 | 4.596–4.839 | 2.648–3.306 |
| Đêm thua, ngày 31–39 | 0/9 mỗi chuỗi | 9/9 mỗi chuỗi |

- FACT: **làng hỏng không phải nguyên nhân đủ.** N4 C_53 vào 8/9 đêm với làng lành nguyên, N3 C_43 vào 6/9 đêm như vậy, vẫn thua cả 9.
- FACT: **tiền sửa cũng không giải thích hết.** Với hệ số 0,10, sửa cả làng chỉ cần khoảng 40–90 gỗ, ít hơn thu nhập một ngày, mà ba chuỗi vẫn sập. Với hệ số 0,25 thì nặng thật: 97–209 gỗ, 56–132 đá, so với thu 120–160 gỗ, 58–109 đá mỗi ngày.
- FACT: bot kiểu C xếp nhà, lán, mỏ, rào, tháp Tim trước, việc nâng bàn từ cấp 2 trở lên nằm cuối danh sách. "Sửa bàn trước" trong đợt đo chỉ **sửa** bàn hỏng, không **nâng** bàn.
- ESTIMATE: bàn thấp làm vũ khí yếu, vào vùng 4 là thua, thua thì hỏng làng, đồ gom được lại đổ vào sửa nên bàn càng không lên. Chưa chứng minh được chiều nhân quả: chuỗi nghèo cũng khó nâng bàn hơn. Cần đo riêng bằng bot nâng bàn trước vùng 4.

## Hệ quả cho kết luận của đợt chính

Đợt chính thấy "nâng Kho và sửa bàn" giảm kẹt khi bắt đầu từ bản lưu ngày 21 do bot cũ dựng (đã có rào). **Không được suy ra điều đó cho người chơi làm vậy từ ngày 1.**

Bot dồn Kho lên cấp 3 trước mọi thứ, mạnh hơn nhiều so với gợi ý trong game (nhiều nhất 2 câu tới khi nâng, không khoá gì). Vì vậy số này không chứng minh gợi ý có hại, cũng không chứng minh có lợi.
