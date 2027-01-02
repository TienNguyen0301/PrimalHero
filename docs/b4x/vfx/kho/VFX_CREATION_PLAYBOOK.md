# VFX Creation Playbook: từ ý tưởng tới nghiệm thu

Trạng thái: **ĐANG THỬ** (quy trình đề xuất; mới dùng cho lửa trại). Liên quan: [Bible](VFX_ART_BIBLE.md) · [Techniques](VFX_TECHNIQUES.md) · [Checklist](VFX_QUALITY_CHECKLIST.md) · [Failure](VFX_FAILURE_CASES.md)

## 1. Thứ tự làm
1. Viết phiếu một trang (mục 2). 2. Phân tích chất: tách hiệu ứng thành **bộ phận vật lý** (mỗi bộ phận có chuyển động riêng thì là một lớp). 3. Tham khảo nếu mới (mục 5). 4. Chọn phương pháp rẻ nhất đạt được dáng (mục 3). 5. **Khối xám đúng nhịp** trước, duyệt nhịp, rồi mới hình và màu. 6. Dựng đủ lớp. 7. Phòng thử rồi gameplay. 8. Chấm, sửa, tối thiểu 3 vòng. 9. Ghi kho.

## 2. Phiếu thiết kế một trang (điền trước khi code)
```
Tên:                       Loại: một lần | lặp môi trường | trạng thái bám
Người chơi cần biết:       (ai, tốt/xấu, ở đâu, khi nào, rộng tới đâu)
Chất:                      Hướng lực:            Cảm xúc:
Bậc (Bible mục 5):         Phủ màn tối đa:
Primary (1, cỡ px ≈ r):    Secondary (2-4, ≈ r/3):    Tertiary (chi tiết, ≈ r/20):
Lớp | bộ phận vật lý | kỹ thuật | hoà trộn | màu | chuyển động riêng
Timeline: pha | khung bắt đầu-kết thúc | điều gì đổi
Khung gameplay tác dụng:   Nguồn giờ (lệnh nào gọi):
Chỗ bám (Realtime mục 1):  Huỷ/ngắt/đổi vùng thì:
Chạm với thế giới:         (đất, vật, ánh sáng, để lại gì)
Asset: có sẵn / phải tạo (script) / phải xin
Bậc chất lượng 0/1/2 bớt gì:   Ngân sách dự tính:
Phép thử sẽ dùng:          Rủi ro lớn nhất và cách thử sớm:
```
Lưu phiếu cạnh kết quả (trong `docs/b4x/vfx/`), không để trong scratchpad.

## 3. Chọn phương pháp
| Dáng cần | Phương pháp | Đổi lại |
|---|---|---|
| Rõ, có chủ ý, cỡ nhỏ (**chỉ môi trường**) | flipbook vẽ bằng mã (`tools/vfx/ve_tay_lua.py` là mẫu) | công viết dáng, hơi cơ học |
| **Chiến đấu: năng lượng, tia, sóng, bụi mềm** | hàm có sẵn của `FxFine` (shader trên MultiMesh và tấm đất) | phải có hình chính; xem [Combat 3D mịn](VFX_COMBAT_3D_MIN.md) |
| Khối cuộn vẽ tay (môi trường) | cụm cầu vẽ bằng mã (`tools/vfx/ve_khoi_cau.py`): bóng chung, tan bằng khoét | một góc máy; dáng theo số ngẫu nhiên, phải chọn hạt giống |
| Thể tích cuộn tả thực | mô phỏng rồi chiếu, tô màu sau | bake lâu, khó điều khiển, lệch phong cách đã chọn |
| Dòng liên tục, hình ổn định | mesh + nhiễu cuộn trong shader | dễ thành "tấm vải trượt" |
| Đường mảnh, quỹ đạo | ribbon/quad kéo giãn | cần lấy điểm theo thời gian |
| Vật rắn | mesh thật trên MultiMesh | CPU theo số mảnh |
| Đốm nhiều, không cần va chạm | hạt tự bay trong shader (`tan_lua`) | CPU không biết vị trí |
| Dấu để lại | quad phẳng + shader (không Decal) | chỉ nền phẳng |
Thường là **lai**: mỗi bộ phận một phương pháp. Chưa chắc thì dựng 2 phương án thô cạnh nhau rồi xem.

## 4. Ghép hiệu ứng theo timeline
| Pha | Điều khiển gì | Bỏ khi |
|---|---|---|
| Anticipation (báo) | tư thế, bóng điểm rơi, rung vật nhỏ, tối đi | đòn nhẹ tự động, animation vũ khí đã đủ |
| Charge (tụ) | hút vào tâm, cỡ lõi, tần số xung, ngừng sinh ngay trước khi phóng | không tích lực |
| Release (phóng) | chớp 2-4 khung, giật lùi, bụi chân | vật đã bay sẵn, sự kiện môi trường |
| Travel (bay) | hình theo hướng, vệt thuôn, bóng dưới đất | tác dụng tức thời (bay 0-2 khung) |
| Impact | hình chính theo chất, khựng, rung, tiếng, cùng khung trừ máu | không có va chạm |
| Secondary | mảnh rơi nảy, sóng bụi, nứt, vật quanh phản ứng | bậc thường khi đông quái, máy yếu |
| Dissipation | rách, xói, co; nguội màu | không bao giờ bỏ (chỉ rút ngắn) |
| Recovery (trả cảnh) | tắt đèn/quầng, vết mờ dần, trả ô về kho | không để lại gì |

Quy tắc ghép: mỗi pha có một thứ dẫn mắt; pha sau bắt đầu trước khi pha trước hết (chồng 2-6 khung); mọi pha chạy từ **một** mốc giờ game, không hẹn Timer riêng; ba cỡ vật phải chuyển động khác nhau.
Hiệu ứng **lặp** không theo bảng này: Khởi động (12-30 khung) → Lặp (2-3 lớp chu kỳ lệch, từng bộ phận một nhịp) → Tắt (ngừng sinh, phần cũ tự tan 20-40 khung). Thiết kế thêm: chỗ bắt đầu, chỗ kết thúc, đường tiếp đất, phản ứng khi người đi qua.

Cảnh thử tối thiểu cho hiệu ứng mới: `game/tests/<tên>/<tên>.tscn` trỏ một script `Node3D`; chép phần máy quay, môi trường, nắng, đất, vật đứng gần và vòng chụp của `vfx_lab/nen.gd` (chiến đấu) hoặc `vfx_lab/lab.gd` (lửa), đọc `nen`, `ra`, `khung`, `buoc` từ dòng lệnh. Đặt một hình người cao 1 H làm thước. Có thêm bối cảnh thật (gờ đá, dốc) nếu hiệu ứng phải gắn vào địa hình.

## 5. Tham khảo khi hiệu ứng mới
- Tìm ít nhất 2 mẫu game/stylized và 1 tư liệu vật thật; dùng công cụ web được phép, ghi link, ghi [THẤY] tách khỏi [SUY]. Chỉ rút nguyên lý, không chép hình, không tải asset khi chưa được đồng ý.
- Đo từ video: tách khung `ffmpeg -ss <giây> -t 1 -i v.mp4 -vf "fps=30,scale=270:-1,tile=6x5" -frames:v 1 ke.jpg`, đếm khung từng pha. Mẫu: `../nghien_cuu/07_PHAN_TICH_VIDEO.md`.
- Không tìm được thì ghi "không có nguồn" và đánh dấu số là đề xuất.

## 6. Khi trông giả: tự tìm nguyên nhân
Bước 1, cô lập: tắt từng lớp, xem còn giả không. Bước 2, xem đúng cỡ gameplay rồi mới phóng to. Bước 3, hỏi lần lượt:
| Hỏi | Dấu hiệu | Thuộc |
|---|---|---|
| Bóng đen một màu còn đoán ra không? | cục tròn, cột đều | hình |
| Ảnh xám còn tiêu điểm không? | lẫn nền | giá trị |
| Hai khung cách nhau có đổi DÁNG không hay chỉ phóng/trượt? | sticker phóng co | chuyển động |
| Các phần có cùng nhịp, cùng tốc độ không? | đều như máy | nhịp |
| Gốc/đáy ở đâu, có chạm đất, hắt sáng không? | lơ lửng | gắn kết thế giới |
| Nhìn thấy mép quad, ô lặp, đường nối, đa giác? | lộ kỹ thuật | dựng |
| Màu trên màn có đúng màu định không? (chụp, đo điểm ảnh) | đục, viền bẩn | đường màu/alpha |
Bước 4: đổi **một** thứ, chụp lại cùng góc, cùng giây, đặt cạnh nhau. Sửa hai lần không hơn thì đổi phương pháp. Tra `VFX_FAILURE_CASES.md` trước khi đoán.

## 7. Nghiệm thu
Gói nộp: phiếu, ảnh dải khung ngày + đêm, video gameplay 540x960, bảng chấm Checklist, số đo chi phí, danh sách chưa đạt. Agent chỉ được ghi ĐÃ CHẠY; **ĐÃ DUYỆT chỉ chủ dự án đặt**.
