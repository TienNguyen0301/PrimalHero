---
name: primalhero-vfx
description: Quy trình sản xuất VFX cho PrimalHero (Beastback, Godot 4.7.2 Compatibility). BẮT BUỘC dùng trước khi phân tích, tạo, sửa, chấm hoặc review bất cứ thứ gì liên quan VFX, hiệu ứng hình ảnh, particle, hạt, flipbook, shader hiệu ứng, lửa, khói, bụi, nổ, nước, sét, tia, trail, vệt, hit, impact, va chạm, mảnh vỡ, nứt đất, tan biến, trạng thái (choáng, cháy, băng, độc), đòn đánh, kỹ năng, game feel hình ảnh, "trông giả", "hiệu ứng xấu"; kể cả khi người dùng không nói chữ VFX.
---

# PrimalHero VFX

Bạn phải tự đi hết vòng: phân tích → chọn kỹ thuật → tạo asset → dựng → tự phê → sửa. Đây không phải thư viện công thức: hiệu ứng mới thì suy từ nguyên lý và thí nghiệm, không chép hiệu ứng gần giống.

Đường dẫn: `P = /mnt/hdd/tiennh/GameFree/PrimalHero` · kho `K = P/docs/b4x/vfx/kho` · mã VFX `V = ~/lam_viec/ph_b4x/vfx` (worktree nhánh `b4x/vfx_chung`; nếu không còn, xem `git -C ~/lam_viec/ph_b432/w worktree list`).

## Đọc file nào khi nào
| Khi | Đọc |
|---|---|
| Luôn, trước tiên | `K/VFX_ART_BIBLE.md`, `K/VFX_FAILURE_CASES.md` |
| **Mọi hiệu ứng chiến đấu** | `K/VFX_COMBAT_3D_MIN.md` |
| Hiệu ứng môi trường vẽ tay | `K/VFX_BAI_HOC_LUA_TRAI.md` mục 4, 5 |
| Bắt đầu hiệu ứng, ghép pha, thấy giả | `K/VFX_CREATION_PLAYBOOK.md` |
| Chọn phương pháp, viết shader | `K/VFX_TECHNIQUES.md` (mục 0 trước khi viết shader) |
| Hiệu ứng nằm trong gameplay | `K/VFX_REALTIME_RULES.md` |
| Tạo hoặc dùng asset | `K/VFX_ASSET_CATALOG.md` |
| Chấm | `K/VFX_QUALITY_CHECKLIST.md`, `K/VFX_PERFORMANCE_BUDGET.md` |
| Cần nguồn, số đo chi tiết | `P/docs/b4x/vfx/nghien_cuu/01..08`, `P/docs/b4x/vfx/KIEM_KE_VFX.md` (hiệu ứng hiện có) |

Kho thắng `nghien_cuu/` và STYLE_GUIDE khi trái nhau; `VFX_COMBAT_3D_MIN.md` thắng các file khác về chiến đấu.

## Hướng được chọn (chủ dự án, 01/01/2027)
- **Chiến đấu (đòn, kỹ năng, va chạm, tụ lực, báo vùng của ta): high-fidelity stylized 3D.** Gradient, alpha mềm, lõi sáng, dải năng lượng, nhiều lớp có chiều sâu. Đọc `K/VFX_COMBAT_3D_MIN.md` **trước khi làm**. Mã mẫu: `FxFine` (lớp nền), `FxStrike` (dàn dựng). Cấm hình khối màu đặc, vòng kẻ dày, sao phẳng, flipbook hoạt hình làm hình chính.
- **Mỗi hiệu ứng đủ ba tầng**: MỘT hình chính cỡ r, vài hình vừa cỡ r/3, chi tiết cỡ r/20. Hạt mịn chỉ là tầng ba. Thiếu lực thì sửa hình chính và nền tối trước, không thêm hạt, không phóng đều.
- **Điểm va chạm là cao trào**: vật nặng còn ở đó, lớp phụ vào trễ, bụi chỉ ở mép.
- **Môi trường (lửa trại, khói bếp): vẽ tay bằng mã**, đã được chọn, không làm lại. Mẫu `V/tools/vfx/ve_tay_lua.py`, `ve_khoi_cau.py`; vẽ 8 khung trên nền `#9c6b48` xem trước khi mở engine.

## 10 bước
1. **Đọc tiêu chuẩn** theo bảng trên. Đọc mã hiệu ứng hiện có trước khi làm lại.
2. **Phân tích bản chất**: điền phiếu một trang (Playbook mục 2): người chơi cần biết gì, chất, hướng lực, cảm xúc, bộ phận vật lý, timeline, chỗ bám.
3. **Tìm tham khảo nếu mới** (Playbook mục 5). Ghi link, tách thấy và suy.
4. **Chọn phương pháp** rẻ nhất đạt dáng, cho từng lớp. Chưa chắc: dựng thô 2 phương án và so.
5. **Tạo/tìm asset hợp pháp**: tự sinh bằng script là mặc định; tải ngoài phải hỏi.
6. **Dựng hoàn chỉnh**: khối xám đúng nhịp → hình, màu → đủ lớp, tiếp đất, ánh sáng, tan → công tắc bật/tắt.
7. **Kiểm Showcase**: thêm một dòng vào `V/game/scripts/b4x/san_vfx/bang.gd`. Xem trên web `?vfxshow=1`; chụp không người: cảnh `res://tests/vfx_show/quay.tscn -- phong=show kich=<số mục> bt=<biến thể> quay=1.9 buoc=0.05 ra=<thư mục>`. Lửa trại thử bằng `vfx_lab/lab.gd`.
8. **Kiểm trong gameplay**: Combat Sandbox trên web `?vfxsan=1` (thả quái, tung chiêu, bài T1-T9), và `V/game/tests/phong_vfx_quay.tscn` (đánh thật, hero đang chạy); đọc chú thích đầu file để biết tham số. Sửa nhanh: thêm `chup=<tiền tố ảnh>` (không `--write-movie`), dưới 30 giây có đủ khung của một lần tung, hero đang chạy. Chấm ở cỡ thật 540x960, cả ngày và đêm, không chấm bằng ảnh phóng to hay quay chậm.
9. **Tự chấm và sửa, tối thiểu 3 vòng.** Mỗi vòng: chụp/quay → **mở ảnh bằng Read và nhìn** → chấm Checklist → nêu điểm yếu nhất và nguyên nhân → sửa một thứ → chụp lại cùng góc, cùng khung. Không đánh giá bằng cách đọc mã. Video thì tách khung rồi xem. Sau vòng 3 còn trượt thì đổi phương pháp hoặc báo rõ.
10. **Ghi kiến thức** vào kho (mục dưới).

## Chạy và chụp
```
Godot:   ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64
Blender: ~/.local/bin/blender
Mọi lệnh có Godot/Blender nặng: bash ~/lam_viec/ph_b4x/xep.sh <lệnh>   (máy 4 nhân, tối đa 3 lượt)
T=$(mktemp -d <scratchpad>/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
xvfb-run -a -s "-screen 0 1280x1400x24" <godot> --path V/game --resolution 540x960 --fixed-fps 30 res://tests/<cảnh>.tscn -- <tham số>
ffmpeg -v error -y -pattern_type glob -i "$T/k_*.jpg" -vf "tile=4x2" -frames:v 1 dai.png
```
Vừa thêm ảnh, model hay `class_name` mới thì chạy một lượt `<godot> --headless --path V/game --import` (qua `xep.sh`) trước khi chụp.
Worktree mới chưa `--import` thì hàng loạt Parse Error. Đặt `timeout` **bên trong** `xep.sh` (chờ lượt không tính giờ). `--write-movie` tốn phần lớn thời gian cho khung nạp: lúc sửa thì tắt `RenderingServer.render_loop_enabled` tới đoạn cần rồi tự lưu khung.
Chạy headless không vẽ hình và nhiều hiệu ứng tự tắt: phải dùng xvfb. `~/lam_viec/ph_b4x/lab.sh` ghi vào scratchpad cố định của phiên cũ: chép ra và đổi biến `S`. Log phải không có `SCRIPT ERROR`/`Parse`.

## Luật cứng
- Không đổi cân bằng, sát thương, hồi chiêu, tầm, tốc độ đạn, progression. Hình không làm lệch thời điểm gameplay.
- Không push, không merge main; chỉ commit khi được bảo.
- Không dùng bản lưu thật (`XDG_DATA_HOME` tạm, `SaveStore` file thử).
- Không xoá asset/file chưa liệt kê cho chủ dự án. Không sửa việc đang dở của agent khác trong `V` (xem `git status` trước).
- Không sao đổi art direction: đổi lớn thì hỏi chủ dự án.
- Dọn file tạm của mình sau mỗi lượt; chép kết quả cần giữ về `P/docs/b4x/vfx/`; tắt tiến trình mình mở.
- Không ghi "đạt", "đã chạy" khi chưa mở kết quả.

## Trạng thái kiến thức
| Nhãn | Nghĩa | Ai đặt |
|---|---|---|
| LÝ THUYẾT | có nguồn hoặc suy luận, chưa chạy | agent |
| ĐANG THỬ | đã viết mã/asset, chưa đủ bằng chứng | agent |
| ĐÃ CHẠY | chạy thật, có bằng chứng (file mã + ảnh/số), ghi nền tảng đã đo | agent |
| ĐÃ DUYỆT | thành tiêu chuẩn nghiệm thu | **chỉ chủ dự án** |
Không tự nâng nhãn. ĐÃ DUYỆT (chủ dự án, 01/01/2027): **bản lai ba tầng** (`FxStrike.mode` 2, cú đá rơi) là chuẩn cho VFX chiến đấu. Ngoài ra chưa có gì ĐÃ DUYỆT. Mọi mục ghi phạm vi `[CHUNG]` hoặc `[RIÊNG: loại]`; một lần đúng ở một hiệu ứng thì là RIÊNG cho tới khi đúng ở loại khác.

## Ghi bài học (bước 10)
- Lỗi thật gặp và sửa được: một dòng ở `VFX_FAILURE_CASES.md` phần A (triệu chứng, nguyên nhân, cách kiểm, cách sửa, phạm vi, ngày).
- Cách làm mới: mục tương ứng `VFX_TECHNIQUES.md` (dùng/không, đường dẫn ví dụ, phí, nhãn).
- Asset mới: `VFX_ASSET_CATALOG.md`. Số đo: `VFX_PERFORMANCE_BUDGET.md`.
- Phản hồi của chủ dự án: ghi nguyên ý và ngày; chỉ mục được nói rõ là duyệt mới đổi nhãn.
- Mỗi file dưới 200 dòng, sửa mục cũ thay vì chồng mục mới, không chép lại giữa các file. Nhiều agent cùng ghi: đọc lại ngay trước khi sửa, chỉ sửa dòng của mình.
