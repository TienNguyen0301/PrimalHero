# Ve bang chu so cho so sat thuong (0-9 va !). Kenh R = ruot chu, A = ca vien. Chay tu thu muc game/
from PIL import Image, ImageDraw, ImageFont
F = 'assets/fonts/BeVietnamPro-Bold.ttf'; Z = 96; ST = 6; T = '0123456789!'
f = ImageFont.truetype(F, Z); asc, desc = f.getmetrics(); H = asc + desc; W = 80; o = Image.new('RGBA', (W * len(T), H + 2 * ST), (0, 0, 0, 0)); adv = []
for i, c in enumerate(T):
    a = f.getlength(c); adv.append(round(a / Z, 4)); x = (W - a) / 2
    full = Image.new('L', (W, H + 2 * ST), 0); ImageDraw.Draw(full).text((x, ST), c, font=f, fill=255, stroke_width=ST, stroke_fill=255)
    core = Image.new('L', full.size, 0); ImageDraw.Draw(core).text((x, ST), c, font=f, fill=255)
    o.paste(Image.merge('RGBA', (core, core, core, full)), (i * W, 0))
o.save('assets/vfx/digits.png'); print(o.size, 'be rong', adv, 'cao', (H + 2 * ST) / Z, 'rong', W / Z)
