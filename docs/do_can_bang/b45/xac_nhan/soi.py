#!/usr/bin/env python3
"""soi.py <tên lượt...>: in từng ngày: vùng, Kho, bàn, lực, thu/chi gỗ+đá, nhà hỏng, kết quả đêm."""
import sys, re
from tong import *
for n in sys.argv[1:]:
    r = doc_log(f"{K}/log/{n}.log", "chinh"); print("==", n, r["tg"]["vi_sao"])
    for d in r["ng"]:
        be = re.search(r"be(\d+)(!?)", d["lang"]); sp = re.search(r"sp(\d+)", d["lang"])
        print(f"  ng{d['ngay']:3} v{d['vung']} kho{d.get('kho_lv')}({d.get('kho')}) bàn{be[1]}{be[2]} tháp_nỏ{sp[1]} lực{d['luc']:5} thu{d.get('thu_g'):4}/{d.get('thu_d'):<3} chi{d.get('chi_g'):4}/{d.get('chi_d'):<3} hỏng sáng {d.get('hong_s')} vk {d.get('vk_chinh')} đồ {d.get('do')} kq {d.get('kq')}")
