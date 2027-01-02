# Checklist chất lượng (chấm được)

Trạng thái: **ĐANG THỬ** (ngưỡng đề xuất, chưa hiệu chỉnh qua nghiệm thu). Chấm 0 = trượt, 1 = tạm, 2 = đạt, **từ ảnh/video thật đã mở xem**, mỗi điểm ghi tên file làm chứng. Qua khi: không mục nào 0 ở A-C, tổng >= 80% các mục áp dụng. Tự chấm không thay được nghiệm thu.

## A. Đọc hiểu (xem ở 540x960, cả ngày và đêm)
| # | Phép thử | Đạt (2) |
|---|---|---|
| A1 | Xem 1 lần, không tiếng không chữ, nói "chuyện gì vừa xảy ra" (nên nhờ agent chưa đọc phiếu) | đúng tốt/xấu, chất, đối tượng |
| A2 | Bóng đen: lệnh S1 dưới, khung đỉnh | đoán được loại và hướng lực, không phải cục tròn |
| A3 | Xám: `ffmpeg -i k.jpg -vf format=gray g.jpg` | tiêu điểm tách khỏi nền |
| A4 | Thu ô cắt quanh hiệu ứng còn 64 px | còn thấy hình chính |
| A5 | Phủ màn khung đỉnh (đếm điểm đen của S1 / tổng) | <= bậc trong Bible mục 5 |

| A6 | Ba tầng: chỉ ra một hình chính, vài hình vừa, chi tiết; che hình chính bằng tay | che đi thì mất lực; hình chính ≈ bán kính tác dụng |
| A7 | Khung trừ máu: mắt nhìn vào đâu đầu tiên | điểm va chạm; vật nặng còn thấy; đọc được quái nào trúng |
| A8 | Không có vòng kẻ dày, khối đặc, sao phẳng (chiến đấu) | không có |

## B. Hình và chuyển động
| # | Phép thử | Đạt |
|---|---|---|
| B1 | Khung 0, 3, 8, 20, giữa tan đặt cạnh nhau | đổi DÁNG, không chỉ phóng/trượt |
| B2 | Dải mọi khung (`tile`) | đỉnh trong 1/4 đầu; diện tích không đổi thẳng đều |
| B3 | Phóng 4x mép trên nền tối và sáng | không viền đen/nâu, không cạnh quad, không đa giác thô |
| B4 | Khung cuối đời | mất bằng rách/co/rơi; không biến mất đột ngột, không mờ đều |
| B5 | Lặp (hiệu ứng loop): xem 30 s; đo mối nối S2 | không nhận ra chu kỳ; tỉ số <= 1,3 |
| B6 | Lặp 10 lần (một lần) | có lật/xoay/cỡ khác, không giống hệt |
| B7 | Chạm đất/vật | có đáy, bóng hoặc ánh hắt; không lơ lửng, không bị đất cắt ngang |

## C. Khi đang chạy (gameplay thật, quay video)
| # | Phép thử | Đạt |
|---|---|---|
| C1 | 12 quái + hiệu ứng + một vùng báo đỏ dưới chân | mọi khung thấy hero và viền đỏ |
| C2 | Chạy vòng 360 độ, đảo chiều gấp, đứng đột ngột | không trễ, vượt, xoay sai; vệt không đứt |
| C3 | Ghi khung trừ máu và khung sinh chớp (100 lần) | lệch 0 |
| C4 | Giết mục tiêu / huỷ đòn / đổi vùng / hero chết giữa chừng | không treo hình, tiếng, lỗi |
| C5 | Chạy `--fixed-fps 30` và 60, so cùng thời điểm | cùng độ dài vệt, cùng thời lượng |
| C6 | Dồn 10 lần liên tiếp | không mất vùng báo, không đẻ node (đếm trước/sau), rung không cộng |
| C7 | `?vfx=0` | vẫn đọc được A1 |

## D. Nghệ thuật
Vật liệu thật (không ký hiệu) · đúng bảng màu · vật thể theo toon của game, hiệu ứng chiến đấu theo 3D mịn (đặt cạnh ảnh gameplay) · không phạm điều cấm Bible mục 2.

## E. Chi phí
Đo và ghi theo `VFX_PERFORMANCE_BUDGET.md`; shader mới đã vào `scripts/world/warm.gd`; log không có `SCRIPT ERROR`.

## Theo loại
Lửa, bụi, nổ: chấm thêm từng dòng ở `../BANG_CHUAN_VFX.md` mục 4.

## Lệnh đo
S1 bóng đen (cần khung nền `bg.png` chụp cùng máy, tắt hiệu ứng):
```
ffmpeg -v error -y -i k.png -i bg.png -filter_complex "blend=all_mode=difference,format=gray,lut=y='if(gt(val,18),0,255)'" bong.png
```
S2 mối nối lặp (thư mục khung liên tiếp đúng một chu kỳ, cần đồng hồ khớp chu kỳ):
```
python3 -c "import sys,glob,numpy as np;from PIL import Image;F=[np.asarray(Image.open(f).convert('RGB'),float) for f in sorted(glob.glob(sys.argv[1]+'/*'))];d=[np.abs(a-b).mean() for a,b in zip(F,F[1:])];print(np.abs(F[-1]-F[0]).mean()/np.median(d))" thu_muc
```
Video: `--write-movie a.avi --fixed-fps 30` rồi ffmpeg sang mp4 (mẫu `~/lam_viec/ph_b4x/quay.sh`).
