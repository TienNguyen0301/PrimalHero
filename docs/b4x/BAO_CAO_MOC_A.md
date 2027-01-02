# Bàn giao ba ngày đầu, bản "chơi là hiểu"

> Bản mới nhất: nhánh `b4x/ba_ngay`, cổng 8785, phiếu chơi [CHECKLIST_CHOI_NGAY_2_3.md](CHECKLIST_CHOI_NGAY_2_3.md). Ngày 2 và 3 đã làm lại theo chuẩn ngày 1. Phần dưới là bản trước (cổng 8789), giữ để đối chiếu.

01/01/2027 · nhánh `b4x/moc_a` ở `~/lam_viec/ph_b4x/lead`, tách từ `d5f526e`. Chưa push, chưa merge, bản 1.5 giữ nguyên.
Chơi thử: [CHECKLIST_CHOI_MOC_A.md](CHECKLIST_CHOI_MOC_A.md) · Thử với người lạ: [THU_KHONG_CHU.md](THU_KHONG_CHU.md) · Cần vẽ, cần thu: [ASSET_CAN_SAN_XUAT.md](ASSET_CAN_SAN_XUAT.md)

## Trước và sau
| | Bản trước (đối chứng) | Bản này |
|---|---|---|
| Lần game dừng để nói chuyện trong ba ngày | 25 | tối đa 3, chạm là qua |
| Chơi khi tắt hết chữ và tiếng | không có chế độ này | `?khongchu=1&khongtieng=1`, Lead chơi từ ngày 1 tới hết đêm 3 |
| Lời đầy đủ | chen giữa game | trong nhật ký ở bản đồ hành trình |

## Ba ngày bây giờ
| Ngày | Chuyện nhìn thấy | Học bằng cách làm | Khoảnh khắc đáng nhớ |
|---|---|---|---|
| 1 Bìa Rừng | người làng bị vây, thứ sáng kẹt trong đá | nhử lợn húc vỡ đá | mang lửa ấm về, sương trên mai tan |
| 2 Mỏ Đá Cũ | vách đá chặn đường | dựng bàn, làm Lao, đứng yên ném vỡ tường; hoặc nhử lợn; hoặc đi vòng | chạm chiếc sừng khổng lồ, đá lở |
| 3 Suối Gãy Cầu | suối chặn cả làng | nhử lợn húc đổ gỗ thành cầu; hoặc lội bãi cạn | bóng sừng trên gờ đá, tiếng người bị nhốt |

## Đã kiểm
| Kiểm | Kết quả | Ở commit |
|---|---|---|
| Hồi quy hệ thống cũ | 127/127 phần đạt | `0d35a7e` |
| Kiểm riêng của bản làm lại | 19 phần, 0 hỏng | `e3aa524` |
| Máy tự chơi bốn kiểu | 10 lượt đầu: 9 xong, 1 kẹt. Lỗi ở tay lái máy chơi, đã sửa, chạy lại 6 lượt đều xong | `e3aa524` và sau đó |
| Gói ở cổng 8789 | 53/53 | `e3aa524` |
| Bản lưu thật | 108/108 tệp không đổi | |

- Sau hồi quy chỉ còn một thay đổi trong game: hình trăng trên nút ở chuông và chỗ đặt bong bóng. Commit cuối chỉ sửa máy chơi thử.
- Lead chơi tay trên web, không chữ không tiếng: ngày 1, 2 và ngày 3, trên các gói trước gói cuối. Cảnh chuông mới chỉ xem qua ảnh chụp và ca kiểm. Bản có chữ mới lướt phần đầu ngày 1.

**Lỗi tìm ra nhờ xem lại video:** xong việc trong ngày, ngoài rừng mũi tên gọi về làng, vào làng vòng vàng lại chỉ ra cổng, thành chạy ra chạy vào tới tối. Nay trong làng nó chỉ tới chuông, chạm nút trăng khuyết là vào đêm. Cùng một lượt máy chơi rút từ 479 xuống khoảng 330–370 giây.

**Những con số trên chỉ chứng minh game không hỏng, không kẹt. Chưa ai chứng minh được người mới hiểu và thấy vui.**

## Lead tự thêm, ngoài tài liệu gốc
Người làng bị vây và mảnh đá ấm (ngày 1); đá lở và hốc bí mật (ngày 2); quái mờ húc thử rào trước đêm, mũi nhọn chỉ hướng ném lao, sương tan trên mai, dấu chân khổng lồ; con lợn tự lao vào đá hoặc gỗ sau ba lần hụt; chuông vào đêm sớm (có sẵn từ trước) nay được chỉ tới khi xong việc. Tất cả là hình và nhịp chơi, không cộng chỉ số.

## Hạn chế
- Chưa đo trên điện thoại, chưa thử Redmi Note 8. Không coi là đạt chất lượng mobile thương mại.
- Chưa nghe duyệt âm thanh; tiếng mới vẫn là tiếng tạm.
- Quanh chỗ dấu chân kết thúc (ngày 3) khá trống, Lead chạy quá đà hơn 30 m rồi mới theo mũi tên quay lại. Đáng để ý khi người lạ chơi.
- Cụ Rùa run và sụp mí mắt khó thấy từ góc nhìn cao; dáng ngả người lấy đà còn mờ; mảnh đá ấm trên mai nhỏ. Cần hoạt ảnh thật.
- Tổ hợp tường nứt không phải của bước đang làm thì Lao không tự nhắm (hốc bí mật có đường xử lý riêng).

## Còn chờ quyết định
- Ngưỡng đạt khi thử với người lạ (mục 5 của THU_KHONG_CHU.md là đề xuất).
- Cách đưa bản thử tới điện thoại của người lạ. Hiện chỉ mở được trên máy này.
- D6, D8 trước khi làm ngày 4–7; D9–D11 để sau. Bốn lỗi lịch từ ngày 4 trở đi nằm ở mục 1c của VERTICAL_SLICE_PLAN.md.

## Mở lại, tắt đi
- Mở lại sau khi khởi động máy: `~/lam_viec/ph_b4x/lead/tools/ban_alpha.sh chay ~/lam_viec/ph_b4x/ban_thu 8789`
- Bản lưu cũ không có `rua.cal` thì chạy y như 1.5; từng phần mới tắt được qua `B4x.on()`.
