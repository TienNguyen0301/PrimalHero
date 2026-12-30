# Kịch bản chơi tay B4.4 (G2) — CHƯA CHƠI

Chỉ chơi trên **bản thử nội bộ** (có chữ "BẢN THỬ NỘI BỘ" góc dưới trái, bốn công tắc bật, thư mục lưu `primal-hero-thu`). Không dùng bản đang chơi thật.

## Chuẩn bị

```
bash <w>/tools/ban_thu.sh <w> ~/lam_viec/ph_b432/ban_thu
bash <w>/tools/ban_thu.sh web  ~/lam_viec/ph_b432/ban_thu
bash <w>/tools/ban_thu.sh chay ~/lam_viec/ph_b432/ban_thu      # http://127.0.0.1:8796/
bash <w>/tools/ban_thu.sh dung ~/lam_viec/ph_b432/ban_thu      # chơi xong
```
`<w>` là cây đã tích hợp. Máy chủ chỉ nghe 127.0.0.1: chơi trên chính máy này (điện thoại không vào được).

Nạp bản lưu khởi đầu:
- Web: mở `http://127.0.0.1:8796/?nap=c34` (tham số tự xoá sau khi nạp; bản đang có được cất đuôi `.truoc-nap`).
- Máy bàn: `bash <w>/tools/nap_ban_luu_thu.sh c34` rồi `bash <w>/tools/ban_thu.sh may ~/lam_viec/ph_b432/ban_thu`; hoặc `... may <đích> nap=c34`.

| Tên | Sáng ngày | Lối bot | Vì sao chọn |
|---|---|---|---|
| `moi` | 1 | — | xoá, chơi mới |
| `c25` | 25 | xây dựng (cấp 15) | trùm vùng 3; bảy công trình đang hỏng |
| `c34` | 34 | xây dựng (cấp 20) | chỗ bắt đầu thua liền |
| `c40` | 40 | xây dựng (cấp 22) | trùm vùng 4; làng hỏng, 10 gỗ 10 đá |
| `a34` | 34 | thám hiểm (cấp 21) | đối chứng: lối ít kẹt |
| `a45` | 45 | thám hiểm (cấp 25) | vào đoạn chơi tự do |
| `c45` | 45 | xây dựng (cấp 23) | chơi tự do, 0 đá |
| `hong` | — | — | bản lưu hỏng một phần, để soi màn phục hồi |
| `tmp` | — | — | chỉ còn file `.tmp` (ngày 34), để soi phục hồi của gói A |

Bản lưu lấy từ lượt bot (`log/b5_ck/`, khoá `s`): vũ khí, đồ, nhà theo cách bot chơi, không phải cách người chơi. Bot kẹt không có nghĩa người sẽ kẹt, và ngược lại.

## Thông tin lượt chơi

Người chơi: ______ Đã biết game chưa: ______ Máy / trình duyệt: ______ Ngày: ______ Bản (commit): ______

Người quan sát **không chỉ dẫn**, chỉ ghi. Thời lượng là ESTIMATE (một ngày game khoảng 3–5 phút).

## Đoạn 1: ngày 1–13 (`moi`, 45–70 phút) — người chưa biết game

| Bước | Làm | Câu hỏi cho người chơi | Đạt | Không | Ghi chú |
|---|---|---|---|---|---|
| 1.1 | Vào game lần đầu, chơi hết ngày 1 | Giờ phải làm gì? Sao biết? | ☐ | ☐ | |
| 1.2 | Ngày 2: xây bàn chế tạo, kho; chuông, hoàng hôn | Bao giờ phải về? Về đâu? | ☐ | ☐ | |
| 1.3 | Ngày 3: thẻ chọn đường lần đầu; cho nhìn **2 giây** rồi che | Mỗi lối được thưởng gì? | ☐ | ☐ | |
| 1.4 | Đi lối **Dấu chân** | Tìm ba vết và cái lồng không cần hỏi? Con thú về đâu? | ☐ | ☐ | |
| 1.5 | Đi lối **Mạch gỗ/đá** | Tìm được đích? | ☐ | ☐ | |
| 1.6 | Đi lối **Rương đồ** (từ ngày 7–10) | Có biết trước trong rương là gì? | ☐ | ☐ | |
| 1.7 | Đi lối **Đầu đàn lớn** (ngày 10–11) | Có đáng đánh? Hạ mất bao lâu (giây)? | ☐ | ☐ | |
| 1.8 | Trùm ngày 5 và ngày 13 | Thua mấy lần? Hiểu "Chuẩn bị thêm"? | ☐ | ☐ | |
| 1.9 | Vùng 2: tự chọn công trình xây | Thấy bị ép hay bị lạc? Vì sao chọn lối? | ☐ | ☐ | |
| 1.10 | Đóng tab **giữa ngày** rồi mở lại | Đúng sáng hôm đó, không mất, không nhân đôi? | ☐ | ☐ | |
| 1.11 | Đóng tab **giữa đêm** rồi mở lại | như trên | ☐ | ☐ | |
| 1.12 | Đóng tab **đúng lúc bảng thưởng** hiện | như trên; đếm Lõi/Vỏ Sò/thú trước và sau | ☐ | ☐ | |

Đạt cả đoạn: tự qua ngày 13, không ai chỉ, nói được vì sao chọn lối.

## Đoạn 2: ngày 25 và 34–40 (`c25`, `c34`, `c40`, `a34`; 45–60 phút)

| Bước | Làm | Câu hỏi | Đạt | Không | Ghi chú |
|---|---|---|---|---|---|
| 2.1 | `c25`: trùm ngày 25 | Số lần thua: __. Biết sửa gì trước? | ☐ | ☐ | |
| 2.2 | `c34`: chơi tới đêm 40, ghi thắng/thua từng đêm | Chuỗi thua dài nhất: __. Thấy kẹt từ lúc nào? | ☐ | ☐ | |
| 2.3 | Sau một đêm thua | Có sửa **bàn chế tạo** trước? Có thấy/dùng "Sửa hết công trình"? | ☐ | ☐ | |
| 2.4 | Nhìn kho: gỗ, đá, Vỏ Sò | Biết Vỏ Sò tiêu vào đâu? Đá thiếu vì sao? | ☐ | ☐ | |
| 2.5 | `c40`: trùm ngày 40 (tối đa 6 lần) | Qua ở lần mấy: __. Muốn bỏ game chưa? | ☐ | ☐ | |
| 2.6 | `a34`: chơi ngày 34–36 | Khác gì so với `c34`? | ☐ | ☐ | |
| 2.7 | Một lần vào thẳng lúc hoàng hôn khi đang gõ búa trên lưng, đúng đêm trùm | Có treo, có lỗi trên màn hình? | ☐ | ☐ | |

## Đoạn 3: ngày 45–55 (`a45` rồi `c45`; 40–60 phút)

| Bước | Làm | Câu hỏi | Đạt | Không | Ghi chú |
|---|---|---|---|---|---|
| 3.1 | Hạ trùm cuối (ngày 45) | Có biết mình đã xong chiến dịch, đang chơi tự do? | ☐ | ☐ | |
| 3.2 | Chơi ngày 46–55, ghi từng đêm: T / H | Chuỗi thua dài nhất: __ | ☐ | ☐ | |
| 3.3 | Sau một đêm thua | Gượng dậy được trong mấy ngày? | ☐ | ☐ | |
| 3.4 | Mỗi sáng | Còn việc gì muốn làm? Bao giờ chán? | ☐ | ☐ | |

Ghi đêm: 46__ 47__ 48__ 49__ 50__ 51__ 52__ 53__ 54__ 55__

## Đoạn 4: màn phục hồi bản lưu (`hong`, `tmp`; 5 phút)

| Bước | Làm | Câu hỏi | Đạt | Không | Ghi chú |
|---|---|---|---|---|---|
| 4.1 | Mở `?nap=hong` | Đọc màn khoá: hai nút làm gì? (hỏi trước khi bấm) | ☐ | ☐ | |
| 4.2 | Bấm "Thử lại" | Vẫn khoá, không mất gì | ☐ | ☐ | |
| 4.3 | "Phục hồi phần còn đọc được" rồi "Không, giữ nguyên" | Quay lại màn khoá | ☐ | ☐ | |
| 4.4 | "Phục hồi..." rồi "Cất bản gốc rồi chơi tiếp" | Vào làng ngày 34, ví mất Vỏ Sò: người chơi có được báo đủ rõ? | ☐ | ☐ | |
| 4.5 | Mở `?nap=tmp` | Phải vào ngày 34, không được lặng lẽ về ngày 1. Đừng đóng tab trong phút đầu sau khi nạp mẫu | ☐ | ☐ | |

## Đoạn 5: gợi ý "nâng Kho" và "sửa bàn chế tạo" (15–25 phút)

Câu chữ: Kho (Trưởng làng): "Mỗi chuyến chẳng mang được mấy mà việc làng thì nhiều. Dựng Kho to hơn, đỡ phải đi lại." · Bàn (Róc): "Bàn chế tạo hỏng, vũ khí của mình yếu đi nhiều. Sửa được bàn thì đánh khoẻ lại."

Nhịp: từ ngày 4, mỗi sáng nhiều nhất một câu, hai câu cách nhau ít nhất 2 ngày, cùng một loại cách 3 ngày và tối đa 2 lần cho tới khi tình trạng đổi. Nhường thoại truyện và bài học lần đầu. Thua trùm rồi "Chuẩn bị thêm" cũng tính là một sáng.

Hành vi mong muốn: nhắc nâng Kho khi sức chứa không đủ cho nhu cầu thu thập; ưu tiên gợi ý sửa bàn chế tạo khi bàn hỏng và ảnh hưởng lớn tới lực chiến; không ép thứ tự xây; không lặp gây khó chịu.

Bản lưu dùng được: `c25`, `c34`, `c40` (lối xây dựng, công trình đang hỏng). Đã thử: `c45` hiện gợi ý Kho ngay khi mở; `c25`, `c40` mở ra gặp thoại truyện trước, theo luật gợi ý sửa bàn hiện sau khi thua trùm và bấm "Chuẩn bị thêm" (chưa thử riêng trên hai bản này); `c34`, `a34`, `a45` không hiện lúc mở.

Người quan sát không chỉ dẫn. Hỏi **sau** khi người chơi đã thấy gợi ý, không hỏi trước.

| Bước | Làm | Câu hỏi / điều ghi | Đạt | Không | Ghi chú |
|---|---|---|---|---|---|
| 5.1 | Chơi tới khi bao đầy mà vẫn thiếu vật liệu nâng nhà | Gợi ý Kho có hiện? Người chơi có nhìn thấy (không cần nhắc)? | ☐ | ☐ | |
| 5.2 | Ngay sau đó, hỏi: "Dòng vừa rồi bảo làm gì? Vì sao?" | Nói được "nâng Kho để mang/chứa được nhiều hơn" | ☐ | ☐ | |
| 5.3 | Để người chơi tự quyết | Biết Kho ở đâu và nâng thế nào? Đá/gỗ thiếu thì làm gì? | ☐ | ☐ | |
| 5.4 | Sau một đêm thua làm hỏng bàn chế tạo | Gợi ý sửa bàn có hiện? Hiểu bàn hỏng làm mình yếu đi? | ☐ | ☐ | |
| 5.5 | Người chơi cố ý làm việc khác (không theo gợi ý) | Vẫn xây/sửa được theo thứ tự mình chọn, không bị chặn | ☐ | ☐ | |
| 5.6 | Chơi tiếp 3 ngày game | Số lần mỗi gợi ý hiện: Kho __ · Bàn __. Có hiện lại khi đã làm xong? | ☐ | ☐ | |
| 5.7 | Cuối đoạn | "Có dòng nhắc nào làm bạn khó chịu hoặc che mất thứ đang xem?" | ☐ | ☐ | |
| 5.8 | Đóng tab rồi mở lại | Gợi ý đã xem có hiện lại dồn dập? | ☐ | ☐ | |

Đạt cả đoạn: hiểu cả hai gợi ý mà không cần giải thích, và trả lời "không phiền".

## Kết luận

Việc Test plan mục 2: 1 (đoạn 1) ☐ · 2 (1.3) ☐ · 3 (1.4–1.7) ☐ · 4 (1.7) ☐ · 5 (1.10–1.12) ☐ · 6 (đoạn 4) ☐ · 7 (1.9) ☐ · 8 (đoạn 3) ☐ · gợi ý mới (đoạn 5) ☐
Lỗi và chỗ kẹt (kèm ngày game, ảnh chụp): ______
