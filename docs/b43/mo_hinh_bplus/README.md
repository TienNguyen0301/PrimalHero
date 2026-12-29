# Mô hình tính tay cho B+

Chỉ đọc `game/data/*.json`, không chạy Godot, không ghi file. Kết quả là **ESTIMATE**, không phải số đo. Chạy từ thư mục gốc của repo.

| File | Tính gì |
|---|---|
| `bon_kieu_choi.py` | Thu nhập cộng dồn của bốn kiểu chơi dưới luật B+ (sau phản biện), gỗ và đá tách riêng, hai nhịp lên chuồng, kiểm kiểu trội, quét độ nhạy |
| `so_thu.py` | Số thú săn được theo tỉ lệ chọn dấu chân và nhịp lên chuồng |
| `lich.py` | Bảng luân phiên cuối cùng, kiểm không lặp quá hai ngày |
| `dem_co_ten.py` | Đổi thành phần đêm mà giữ tổng máu |
| `lang.py` | Hoàn vốn nhóm kinh tế của làng |
| `kinh_te_cu.py` | Mô hình luật hiện tại (agent I); `bon_kieu_choi.py` dùng lại hàm |
| `luan_phien_g.py` | Bản thử luân phiên ban đầu (agent G), **trước phản biện**, giữ để tra cứu |

Giả định chính: thu được 25% đồ mọc ở mọi lối, bắt thú thành công 90%, mỗi dân 4,5 chuyến một ngày, không kẹt trùm, đồ mọc chia đều gỗ và đá. Hệ số 25% chỉnh theo log bot nên **không phải kiểm độc lập**. Nhịp chuồng "như bot" là cấp 1, 2, 3 ở ngày 9, 12, 25; "dồn chuồng" là 7, 9, 14.

Chưa tính: trần bao, thời gian lần vết, thua đêm, cửa hàng, quảng cáo.
