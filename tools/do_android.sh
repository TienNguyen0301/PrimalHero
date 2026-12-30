#!/usr/bin/env bash
# Đo FPS bản thử trên MỘT điện thoại Android qua cáp. Không cài, không xoá, không đổi cài đặt máy, không đụng dữ liệu trình duyệt.
#   tools/do_android.sh mo   <serial> [ngan|dai]   gắn adb reverse cổng 8796, mở Chrome ở trang đo (ngan: 4 đêm x 30 giây; dai: lặp đủ 30 phút)
#   tools/do_android.sh may  <serial>              in tên máy, chip, RAM, Android, Chrome, độ phân giải, pin, nhiệt (chỉ đọc)
#   tools/do_android.sh don  <serial>              gỡ đúng cổng 8796 đã gắn
# Thêm --kho để chỉ in lệnh, không gọi adb. Chạy thật phải thêm --dong-y (người chạy xác nhận được phép chạm vào điện thoại này).
# Serial lấy bằng `adb devices` do chính người chạy gõ; script không tự chọn máy. Cổng và adb đổi bằng PORT=..., ADB=...
set -euo pipefail
ADB="${ADB:-adb}"; PORT="${PORT:-8796}"
loi() { echo "TỪ CHỐI: $*" >&2; exit 1; }
dung() { sed -n 2,7p "$0"; exit 1; }

KHO=0; DONGY=0; A=()
for q in "$@"; do case "$q" in --kho) KHO=1;; --dong-y) DONGY=1;; -*) loi "không biết tham số $q";; *) A+=("$q");; esac; done
[ ${#A[@]} -ge 2 ] || dung
VIEC="${A[0]}"; SERIAL="${A[1]}"; KIEU="${A[2]:-ngan}"
case "$VIEC" in mo|may|don) ;; *) dung;; esac
[[ "$SERIAL" =~ ^[A-Za-z0-9._:-]+$ ]] || loi "serial không hợp lệ: $SERIAL"
[[ "$PORT" =~ ^[0-9]+$ ]] || loi "cổng không hợp lệ: $PORT"
case "$PORT" in 8791|8792|8793|8794|8795) loi "cổng $PORT dành cho bản đang chơi/bản công khai";; esac
case "$KIEU" in
  ngan) URL="http://127.0.0.1:$PORT/?fps=all&giay=30";;
  dai)  URL="http://127.0.0.1:$PORT/?fps=all&giay=60&phut=30";;
  *) loi "kiểu đo là ngan hoặc dai, không phải $KIEU";;
esac
[ $KHO = 1 ] || [ $DONGY = 1 ] || loi "lệnh này chạm vào điện thoại $SERIAL. Xem trước bằng --kho, chạy thật bằng --dong-y"

a() { if [ $KHO = 1 ]; then printf '[khô]'; printf ' %q' "$ADB" -s "$SERIAL" "$@"; echo; else "$ADB" -s "$SERIAL" "$@"; fi; }

if [ $KHO = 0 ]; then
  command -v "$ADB" >/dev/null || loi "không thấy $ADB"
  [ "$("$ADB" -s "$SERIAL" get-state 2>/dev/null || true)" = device ] || loi "máy $SERIAL chưa sẵn sàng (cắm cáp, bật gỡ lỗi USB, bấm cho phép trên điện thoại)"
fi

case "$VIEC" in
  may)
    for p in ro.product.manufacturer ro.product.model ro.board.platform ro.soc.model ro.build.version.release; do echo "-- $p"; a shell getprop "$p"; done
    echo "-- RAM";         a shell "grep MemTotal /proc/meminfo"
    echo "-- màn hình";    a shell wm size
    echo "-- tần số quét"; a shell "dumpsys display | grep -m3 -o 'fps=[0-9.]*'"
    echo "-- Chrome";      a shell "dumpsys package com.android.chrome | grep -m1 versionName"
    echo "-- pin, nhiệt (nhiệt: phần mười độ C)"; a shell "dumpsys battery | grep -E 'level|temperature|powered'";;
  mo)
    if [ $KHO = 0 ]; then curl -sf -o /dev/null "http://127.0.0.1:$PORT/" || loi "chưa có bản thử ở cổng $PORT: chạy tools/ban_thu.sh chay <đích> trước"; fi
    a reverse "tcp:$PORT" "tcp:$PORT"
    # URL có dấu & nên phải bọc nháy đơn cho shell trên điện thoại
    a shell "am start -a android.intent.action.VIEW -d '$URL' com.android.chrome"
    cat <<HD

Đọc kết quả (ngay trên màn điện thoại, chữ trắng viền đen):
  - Dòng "Máy: ..." đầu tiên: GPU. Có chữ "CẢNH BÁO: vẽ bằng phần mềm" thì bỏ cả lượt.
  - Mỗi đêm một dòng "vòng 1, đêm 30: FPS TB ... | 1% thấp ... | khung chậm nhất ... ms".
  - Xong khi có "PERF_B44: N test, 0 hỏng". Chụp màn hình bằng nút trên điện thoại rồi chép số vào docs/B44_CHECKLIST_THIET_BI.md.
Trong lúc đo: giữ màn sáng, Chrome ở trước, máy dọc, không chạm. Lượt "dai" mất hơn 30 phút.
Cắm cáp thì pin đang sạc và máy ấm hơn bình thường: ghi rõ vào bảng.
Đo xong: tools/do_android.sh don $SERIAL --dong-y
HD
    ;;
  don) a reverse --remove "tcp:$PORT"; echo "Đã gỡ cổng $PORT. Tab Chrome tự đóng tay.";;
esac
