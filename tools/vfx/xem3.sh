#!/usr/bin/env bash
# xem3.sh <thư mục khung> <loại> <cột> <ô>: phối ba kiểu, ghép dọc để so
B=$(dirname $1); for k in mem tay dam; do python3 $(dirname $0)/to_mau.py $1 $2_$k $B/x_$2_$k.webp $3 $4 & done; wait
python3 -c "
from PIL import Image; import sys
a=[Image.open('$B/x_$2_%s_xem.png'%l) for l in ('mem','tay','dam')]; w,h=a[0].size; o=Image.new('RGB',(w,h*3)); [o.paste(x,(0,h*i)) for i,x in enumerate(a)]; o.save('$B/xem.png')"
