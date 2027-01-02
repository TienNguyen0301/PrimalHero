# Bàn giao cho ChatGPT review

Cập nhật 01/01/2027.

## Mới nhất: B4X, ba ngày đầu "chơi là hiểu"

- Nhánh `b4x/moc_a`, mã game cuối `e3aa524`, chỉ ở máy, **chưa push, chưa merge**. Tách từ `d5f526e`; bản 1.5 không đổi.
- Đã làm: từ 25 lần dừng nói chuyện còn tối đa 3; mỗi cơ chế học bằng cách làm; chế độ thử không chữ, không tiếng.
- **Đang dừng chờ chủ dự án chơi.** Ngày 4–7 chưa làm.
- Chưa có bằng chứng người mới hiểu và thấy vui; chưa đo điện thoại; chưa duyệt âm thanh.
- Đọc: [báo cáo](docs/b4x/BAO_CAO_MOC_A.md), [phiếu chơi](docs/b4x/CHECKLIST_CHOI_MOC_A.md), [thử với người lạ](docs/b4x/THU_KHONG_CHU.md), [asset cần làm](docs/b4x/ASSET_CAN_SAN_XUAT.md).

---

Phần dưới đây là B4.5, viết ngày 31/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** B4.5 cuối trên baseline `b09c4a0`: đo xác nhận P0/P1b, gợi ý theo ngữ cảnh, đo đầu đàn máu ×2, kiểm mức sẵn sàng Alpha. Source cuối `d6993f8`. Các commit **chỉ có ở máy, chưa push**; review theo patch gửi kèm. Đang **dừng chờ nghiệm thu và quyết định thông số**.
- Bốn công tắc vẫn `false`, `schema_version` vẫn 3. Không số cân bằng nào đổi.
- **Chưa làm:** chơi tay, FPS và giao diện trên điện thoại thật, iPhone. Tất cả ghi CHƯA KIỂM.

Đọc trước: [báo cáo cuối B4.5](docs/B45_BAO_CAO_CUOI.md).

## Cần review gì

1. **Đo xác nhận**, [XAC_NHAN_B45](docs/do_can_bang/b45/xac_nhan/XAC_NHAN_B45.md): cách so luật với chiến lược, mức kết luận, và phần thăm dò chơi từ ngày 1, [THAM_DO](docs/do_can_bang/b45/tham_do/THAM_DO.md): dấu hiệu "cấp bàn chế tạo" có đủ để làm đợt đo tiếp không?
2. **Gợi ý** (`87ded01`, `ef407e9`, `d6993f8`), `tribe.gd` khối `goi_*`, `turtle_world.gd` `_morning_talk`, `_goi_talk`: điều kiện, nhịp nhắc, có phiền không, có trái MD-18, MD-34 không? Mũi tên ưu tiên bàn trong ngày được nhắc là phần tự thêm.
3. **Đầu đàn ×2**, [DAU_DAN_X2](docs/do_can_bang/b45/dau_dan/DAU_DAN_X2.md): cửa đêm thắng nằm đúng mép, có đủ để duyệt không?
4. **Công cụ kiểm gói** (`dcd1819`, `d6993f8`): `web.sh`, `ban_thu.sh`, `kiem_goi.py`, `ph_test.sh`.
5. **Mức sẵn sàng Alpha**, [ALPHA_READINESS](docs/ALPHA_READINESS.md).

## Cần chủ dự án quyết

Bảng tám khuyến nghị: [báo cáo mục 7](docs/B45_BAO_CAO_CUOI.md).

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| Regression source cuối | 121 phần, 7.143 kiểm, 0 hỏng, 0 `SCRIPT ERROR` |
| Quay lui `.1`, `.3`; 9 ca migration; 16 tổ hợp công tắc; node dưới 700 | 0 hỏng |
| Gợi ý mới, đỏ trước | 35/70 hỏng; nay 98/98 |
| Đo xác nhận, 240 lượt, seed mới | chưa nhóm nào đủ năm cửa |
| Thăm dò chơi từ ngày 1, 18 chuỗi | N2 tới ngày 55: 9/12; kiểu C kẹt ở mọi nhóm |
| Đầu đàn ×2, 120 lượt | đủ bốn cửa |
| Gói công tắc tắt và gói bản thử | mỗi gói 49/49 |
| Reviewer độc lập | không P0, P1; hai P2, năm P3 đã sửa, chưa đọc lại |

## Rủi ro còn lại

- **Cổng bot 12/12 chưa đạt.** Kiểu xây dựng thua liên tục từ khoảng ngày 26–31 rồi kẹt ở trùm ngày 40; chưa luật nào đã đo chữa được.
- Gợi ý mới chưa được người chơi thật thử và chưa có bằng chứng làm giảm kẹt; bot dồn Kho trước từ ngày 1 còn kẹt nhiều hơn ở kiểu C.
- Chưa có số FPS nào trên máy tầm thấp.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
