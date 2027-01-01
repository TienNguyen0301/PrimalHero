# Hợp đồng nội dung ngày 4 tới 7 (01/01/2027)

Chủ dự án duyệt VFX đòn thường ("đạt rồi") và bảo "làm tiếp cho tôi các ngày khác đi nha". Bố cục gốc: `02_CAMPAIGN_45_NGAY.md` mục 7, 8. Luật chung: [HOP_DONG_NGAY_1.md](HOP_DONG_NGAY_1.md) mục 3. Không đổi giá công trình, bảng quái chung, `schema_version` 3. Bản lưu không có `rua.cal = 2` chạy y như 1.5.

## Mỗi ngày là một câu hỏi, trả lời xong trong ngày
| | Ngày 4: Trảng Tê Giác | Ngày 5: Hẻm Đá Lở | Ngày 6: Đồi Có Đầu | Ngày 7: Tổ Vua Sừng Đá |
|---|---|---|---|---|
| Câu hỏi | Ai đang kêu cứu? | Máy bắn đá thiếu đạn | Cửa đá khoá, bên trong có gì? | Lấy Đá Tim cho Cụ |
| Trả lời | Dụ tê giác húc đá cho vỡ giáp, mở lồng | Vào hẻm ôm đá tảng rồi chạy thoát | Đập ba cụm đá sáng, tuỳ thứ tự | Qua ba vòng đá, nhấc viên đá lên |
| Trận đáng nhớ | Tê giác giáp đá, đánh thẳng không xi nhê | Vua Sừng Đá rượt phía sau | Lợn húc vào cọc | Trùm: dụ húc cọc |
| Bất ngờ | Lồng khắc hình người | Sừng nó mẻ đúng mảnh mình nhặt | Ngọn đồi thở, "hang" khép như mí mắt | Ba con non đang sưởi quanh viên đá |
| Lựa chọn | | Dừng ba giây ôm đá, hay chạy | **Đón con non hay vác trụ đá** | Dùng thứ đã chọn để giữ làng |
| Đêm đổi gì | Bụp lên chòi ném đá | Máy bắn đá bắn bầy đông | Cọc thứ nhất: lợn húc vào thì choáng | Cọc, Bụp, máy, con non hoặc cọc hai |

Không con đường nào của ngày 6 mạnh hơn: cả hai cho đúng hai lần khựng thêm, cả hai đều phải tự tay làm.

## Nhịp
| Ngày | Ô việc theo thứ tự |
|---|---|
| 4 | Theo tiếng · Nhử tê giác · Hạ nó! · Mở lồng · Về làng · đêm: Chặn! |
| 5 | Vào hẻm · Chạy! (hai hốc có đá tảng) · Về làng · Lắp máy · đêm: Chặn! |
| 6 | Tới cửa · Đập đá 0/3 · Vào trong · Chọn một · Về làng · đêm: Nhử vào cọc |
| 7 | Vào ổ · Hạ hết · Hạ hết · Lấy đá · Về làng · đêm trùm: Nhử vào cọc / Đánh! / Tới con non |

## Không kẹt
- Ngày 4: húc hụt ba lần thì tê giác tự đâm đổ lồng, giáp rơi hết.
- Ngày 5: bị đuổi kịp thì bị hất lên trước, mất ít máu, không chết. Không ôm đá thì máy vẫn lắp nhưng đêm đó im.
- Ngày 6: chưa chọn thì không có gì bị khoá; đứng cạnh thứ nào một nhịp là chọn thứ ấy.
- Đêm 7: không dùng cọc vẫn thắng được; thua thì đánh lại đúng đêm ấy, cọc và lựa chọn còn nguyên.

## Làm theo đề xuất, chưa có lời chốt riêng
- D6: Cụ **ủ** Đá Tim rồi trao cho Ma Mút, không ăn.
- D8: Máy bắn đá ngày 5 có được nhờ chuyện, không tốn Vỏ Sò.

## Nghiệm thu
Quay liền từ sáng ngày 4 tới sáng ngày 8 và xem bằng mắt. Mỗi lúc đúng một mũi tên (trừ lúc chọn ở ngày 6), ô việc không quá ba từ, không hộp thoại dừng game, không lộ nơi sau trước lúc sáng. Chủ dự án chơi là bước cuối.

## Tự thêm ngoài bản này khi dựng (để duyệt)
- Con non là mẫu mới `creatures/con_non` (dựng bằng bộ thú cưỡi, `tools/v3/props_con_non.py`): mẫu tê giác cũ có yên và quá nhỏ, không ra con của Vua Sừng Đá.
- Tê giác ngày 4 khi còn giáp và đang bị nhử thì chạy tới nhanh gấp đôi, đi xuyên tầm nhìn bị đá che. Chỉ con này, chỉ lúc nhử; máu, đòn, tầm húc giữ nguyên.
- Đêm trùm: thanh lều và rào nhấc lên trên thanh máu trùm, ô việc nằm ngay dưới. Trước đó hai thanh đè nhau và không có ô việc.
- Máy bắn đá được lắp ở ô Kho còn trống rồi nhảy về chỗ sau lều.
- Đêm trùm: đứng sau cọc thì Vua Sừng Đá bỏ lều, ưu tiên húc về phía người chơi. Nhờ vậy mẹo "nhử nó đâm vào cọc" học từ tê giác ngày 4 dùng lại được. Máu và sát thương giữ nguyên.
- Cảnh kết: Vua Sừng Đá đi xuống theo cầu thang, mấy con nhỏ chạy ra đón; Ma Mút nằm trước cửa hang, máy nhìn ngang để thấy rõ lúc trao đá.
- Mũi tên và vòng đích cất hẳn trong mọi cảnh sáng và lúc xem nó đâm vào đống đá ở cuối đoạn rượt ngày 5.
