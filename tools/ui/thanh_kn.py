"""Bỏ ô chữ "Cấp" trong khung thanh máu/kinh nghiệm: kéo thanh kinh nghiệm thành một dải liền tới viền chân dung.
Chạy sau cut_concept.py. Chạy lại nhiều lần kết quả vẫn như cũ. Dùng: python3 tools/ui/thanh_kn.py (từ thư mục gốc dự án)"""
from PIL import Image
P = "game/assets/ui/kit/hud_bars.png"
im = Image.open(P).convert("RGBA")
seg = im.crop((200, 92, 360, 180))  # đoạn thanh trơn, không có ô ngăn
im.paste(Image.new("RGBA", (182, 88)), (0, 92))
im.paste(seg.transpose(Image.FLIP_LEFT_RIGHT).crop((0, 0, 160, 88)), (22, 92))
im.save(P)
