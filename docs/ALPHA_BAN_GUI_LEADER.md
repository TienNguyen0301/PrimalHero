# Bản gửi leader (ALPHA 1): địa chỉ riêng, không dùng chung bản lưu

**Kết luận: đã chuẩn bị và diễn tập trên máy; CHƯA triển khai, chưa tạo tên miền, chưa gửi ai.** Chưa dựng được bản gửi thật vì bốn công tắc còn tắt ([mức sẵn sàng](ALPHA_READINESS.md)).

## 1. Vì sao phải tách
- Bản web giữ `user://` trong IndexedDB `/userfs`, **theo origin** (giao thức + tên máy + cổng). Khoá là đường dẫn đầy đủ: `/userfs/primal-hero/save_rua.json`.
- Vì vậy `custom_user_dir_name` **tách được cả trong cùng origin**: bản Alpha đọc `/userfs/primal-hero-alpha1/`, không thấy bản lưu `primal-hero`.
- Dùng cả hai lớp: tên miền riêng và thư mục lưu riêng. Cùng origin thì vẫn chung một cơ sở dữ liệu: leader "xoá dữ liệu trang" là mất cả hai.

## 2. Đã chứng minh (diễn tập, công tắc tắt)
Chrome headless, một hồ sơ, bản lưu mẫu ngày 30 đặt vào bản thường:

| Ca | Kết quả |
|---|---|
| Khác origin: mở alpha | ngày 1, ví 0, chỉ ná; bản lưu thường nguyên từng byte |
| Cùng origin: đổi máy chủ sang alpha | ngày 1; bản lưu thường nguyên từng byte |
| Quay lại bản thường | ngày 30; bản lưu alpha không bị đụng |

Kịch bản và log: `~/lam_viec/ph_b432/plan8/D/tach/`. Chưa thử trên điện thoại và Safari.

## 3. Dựng
Cần cây git sạch ở commit được duyệt, đã có model, ảnh, tiếng (không nằm trong git). Đích nằm ngoài repo và ngoài `/mnt/hdd`.

```bash
bash ~/lam_viec/ph_b432/xep.sh tools/ban_alpha.sh <cây nguồn> ~/ban_alpha1
tools/ban_alpha.sh chay ~/ban_alpha1          # xem trên máy: http://127.0.0.1:8789/
tools/ban_alpha.sh dung ~/ban_alpha1
```

- Chỉ đổi `custom_user_dir_name`; không có dấu "BẢN THỬ", menu thử, `?nap`, `?fps`.
- Công tắc đúng theo commit. Chưa bật đủ bốn thì script từ chối. Tập dượt: thêm `--dien-tap` (in "DIỄN TẬP, KHÔNG GỬI").
- Script tự chạy `kiem_goi --luu primal-hero-alpha1 --cong-tac bat --may-sach`: không test, không `thu/`, data trùng commit, máy sạch vào ngày 1.
- Cổng mặc định 8789 (8799 đang do dự án khác dùng). Cổng 8791–8798 bị từ chối.
- Leader đã từng chơi một bản Alpha mà cần chơi lại từ đầu: đổi tên (tham số thứ ba, `primal-hero-alpha2`).

## 4. Địa chỉ đề xuất
`https://alpha-primalhero.tieny.xyz` (một cấp tên miền con như bản công khai, khác origin với `primalhero.tieny.xyz`), tunnel riêng tới `127.0.0.1:8789`. Tên miền cuối do chủ dự án chọn.

## 5. Triển khai: CHỜ CHỦ DỰ ÁN DUYỆT, chưa chạy bước nào
1. Dựng gói (mục 3), không `--dien-tap`.
2. Đóng gói nén, tên theo mã nội dung (sau bước kiểm, vì `kiem_goi` đọc file `.pck`):
   `python3 tools/public_pack.py ~/ban_alpha1/game/build/web ~/ban_alpha1/web-public`
3. Phục vụ: `setsid nohup python3 tools/public_serve.py 8789 ~/ban_alpha1/web-public > ~/ban_alpha1/public.log 2>&1 &` (ghi lại PID).
4. Tạo tunnel mới `primal-hero-alpha` và file cấu hình **mới** `~/.cloudflared/primal-hero-alpha.yml` (ingress tới 8789, còn lại 404). Không sửa `primal-hero.yml`.
5. `cloudflared tunnel route dns primal-hero-alpha alpha-primalhero.tieny.xyz`
6. `cloudflared tunnel --no-autoupdate --config ~/.cloudflared/primal-hero-alpha.yml run` (ghi lại PID).
7. Ai có đường dẫn đều mở được. Muốn chỉ leader vào: thêm Cloudflare Access trước khi gửi (chủ dự án quyết).

Máy khởi động lại thì không tự bật lại (cron hiện chỉ lo `primalhero`, `choibumdao`).

## 6. Quay lui: CHỜ CHỦ DỰ ÁN DUYỆT
1. Tắt đúng hai tiến trình đã ghi PID ở bước 3 và 6. Không dùng `pkill` theo tên chung.
2. Xoá bản ghi DNS `alpha-primalhero` trên bảng điều khiển Cloudflare, rồi `cloudflared tunnel delete primal-hero-alpha`.
3. Bản công khai và bản lưu của người chơi không bị đụng. Bản lưu Alpha vẫn nằm trên máy leader.
4. Gói lỗi, muốn thay gói: dựng lại, chạy lại bước 2; giữ tên thư mục lưu để leader không mất tiến trình.

## 7. Kiểm trước khi gửi
- [ ] Bốn công tắc đã được duyệt bật và nằm trong commit; `kiem_goi` 0 hỏng, không `--dien-tap`.
- [ ] Regression đầy đủ, quay lui, migration xanh trên đúng commit đó.
- [ ] Mở địa chỉ thật trên máy chưa từng chơi: ngày 1, có tiếng, chạy hết gói thứ hai.
- [ ] Mở trên máy đã chơi bản công khai: vẫn ngày 1; mở lại bản công khai: bản lưu còn.
- [ ] Đóng mở lại trình duyệt: còn tiến trình.
- [ ] iPhone Safari (chính sách WebKit có thể xoá dữ liệu trang lâu không mở; chưa kiểm ở đây).
- [ ] Người chưa biết game chơi phần đầu; chơi trọn 45 ngày.

## 8. Lỗi nhỏ đã biết
- **Gợi ý Kho sau khi sửa Kho (P3, chưa sửa vì source đang đo).** Kho đang hỏng, người chơi gom đầy bao rồi sửa Kho ngay hôm đó: sáng sau vẫn được nhắc nâng Kho một lần, dù sức mang đã trở lại. `Tribe.give` chỉ xoá `flags.goi_bao` ở nhánh nâng cấp, chưa xoá ở nhánh sửa. Không mất đồ, không chặn tiến trình.
