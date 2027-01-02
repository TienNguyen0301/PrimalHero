# Bàn giao Beastback (B4X), cập nhật 02/01/2027

Mở phiên mới thì gõ: **"làm tiếp Beastback B4X theo docs/b4x/BAN_GIAO.md"**.

## Mục tiêu
Làm lại trải nghiệm 45 ngày: chơi là hiểu, ít chữ, mỗi ngày một chuyện. Bản 1.5 giữ nguyên làm đối chứng.

## Chỗ làm
- Mã mới nhất: `~/lam_viec/ph_b4x/tien`, nhánh `b4x/tien_trinh`. Kho git của cây này là `~/lam_viec/ph_b432/w/.git`, không phải thư mục `/mnt/hdd/tiennh/GameFree/PrimalHero`.
- Đã đẩy lên GitHub ngày 02/01/2027 theo lời chủ dự án: nhánh `b4x/tien_trinh` ở `https://github.com/TienNguyen0301/PrimalHero` (kho công khai). Máy khác: `git clone -b b4x/tien_trinh <kho>`, rồi chạy Godot 4.7.2 `--headless --path game --import` một lượt. Các script trong `tools/ph_b4x/` viết cho đường dẫn của máy này. `origin` của cây `tien` là thư mục trong máy, muốn đẩy thì ghi thẳng địa chỉ GitHub.
- `kieu` (`b4x/kieu_danh`) đã gộp hết vào `tien`, không cần dùng nữa.
- Tài liệu gốc sửa ở `/mnt/hdd/tiennh/GameFree/PrimalHero/docs/`, bản chép nằm trong nhánh.
- Công cụ: `~/lam_viec/ph_b4x/*.sh`, bản chép ở `tools/ph_b4x/` trong nhánh.

## Tài liệu chuẩn
- `docs/MASTER_GAME_DESIGN_V2.md` mục 13 (45 ngày), 15 (mở khoá, chuyến phụ).
- `docs/b4x/KE_HOACH_HOAN_THIEN.md` (làm gì, còn gì), `docs/b4x/CHECKLIST_CHOI_TRON_BO.md` (phiếu chơi, điều chờ duyệt).
- VFX: skill `primalhero-vfx`, `docs/b4x/vfx/kho/VFX_COMBAT_3D_MIN.md`, `docs/b4x/vfx/kho/`.

## Đã xong
- Ngày 1–7 đã nghiệm thu. Ngày 8–45 chơi được hết.
- Cổng Đá với ba chuyến: Giếng Đá, Heo Đá Già, Hầm Pha Lê. Kiểu đánh thứ hai cho cả sáu loại vũ khí.
- Trùm chương 2–5 ngã được bằng địa hình. Bản đồ 45 ngày. Thay hết vòng tròn kẻ.
- Claude tự chơi trọn Heo và Hầm trên web. B4X 31/31, hồi quy 127/127 ở `388b889` (`rua_18` hỏng lúc máy tải nặng, chạy lại ở `b9124d4` thì đạt). Các commit sau đó mới chạy lại bảy bộ liên quan, chưa chạy lại hồi quy đầy đủ.

## Bước tiếp theo
1. Nghe chủ dự án chơi bản 8785 rồi góp ý.
2. Khi được duyệt: mười thẻ nét, lịch mở khoá mới.
3. Sau đó mới làm D3, D4, S2–S4, kệ trưng bày.
4. Trước lần giao kế: chạy lại hồi quy đầy đủ.

## Chờ chủ dự án quyết
- Mười thẻ nét; mang 3 hay 4 thẻ; lịch mở khoá, dời ngày mở công trình, vũ khí, đồ; bỏ mốc cộng dồn bậc 2/4/7.
- Bốn kiểu đánh mở bằng làm đúng động tác 8–12 lần (lệch với "không đếm số"); hệ số 0,17 của Tên xâu.
- Trùm ngã 3 giây, tối đa 4–6 lần một đêm. Lợn Gai húc rơi giáp đá ở mọi nơi.
- Phần tự thêm: nhử mồi, cưỡi lợn đuổi, lái tia sáng, dấu chân `poi`; bỏ móc "bóng ngày mai".
- Nợ cũ: Cụ ủ Đá Tim trao Ma Mút; máy bắn đá ngày 5 không tốn Vỏ Sò; con non mẫu mới; trùm quay húc khi đứng sau cọc; ngày 4–7 ẩn cửa hàng, bản đồ, Vỏ Sò; đạn Loạt tên và Ba hơi độc xuyên vách; tám quyết định ở `docs/B45_BAO_CAO_CUOI.md` mục 7.
- Tab Nhân vật mới chờ góp ý.

## Chưa biết
Chưa có người thật chơi các chuyến mới, chưa nghe tiếng, chưa đo FPS. Một chuyến khoảng hơn 2 phút, mục tiêu 3–5 phút.

## Luật đã chốt
- Không push thêm, không merge main, không đụng bản 1.5, không deploy, không đụng cổng 8787 và 8791–8799 khi chưa được bảo. Commit ở máy trên `b4x/*` thì được.
- Giữ schema 3, tính năng mới tắt được. Không tăng máu quái theo sức hero. Không tự trao thưởng việc chưa làm.
- Không đo trên Redmi. Không dùng vòng tròn kẻ. Không gợi ý chuyện ngày sau. Mũi tên chỉ sai là lỗi nặng.
- Commit không có dòng ghi tên AI.

## Lệnh hay dùng (`cd ~/lam_viec/ph_b4x`)
| Việc | Lệnh |
|---|---|
| Một test | `bash xep.sh bash t.sh tien test_san` |
| Trọn bộ, lâu, chạy nền | `bash chaybo.sh <tên>` rồi xem `log/ket_<tên>.txt` |
| Dựng lại gói web 8785 (phải commit trước) | `bash dungweb.sh tien` |
| Bật lại cổng sau khi khởi động máy | `setsid nohup bash lead/tools/ban_alpha.sh chay ban_thu3 8785 > log/chay.txt 2>&1 < /dev/null` |

Chơi: `http://<tên bất kỳ>.localhost:8785/?ngay=14`, mỗi tên mới là một lượt mới. Tối đa 3 Godot cùng lúc. File tạm ở `~/lam_viec/ph_b4x/tam`.

Bài học: máy chơi từng che lỗi cửa không mở, nên luôn tự chơi trên web trước khi giao.
