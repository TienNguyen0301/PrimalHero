# Hinh skin (cat tu anh chup model) va 2 icon ky nang con thieu. python3 tools/ui/make_skill_icons.py <thu_muc_anh_chup>, chay tu game/
import sys, math
from PIL import Image, ImageDraw, ImageFilter
src = sys.argv[1]; S = 4
def edge(c):
    al = c.getchannel('A').filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1)); o = Image.new('RGBA', c.size, (24, 30, 28, 255)); o.putalpha(al); o.alpha_composite(c); return o
for k in ('base', 'forest', 'fire', 'ice', 'gold'):
    im = Image.open(f'{src}/hero_roc_{k}_0.png').convert('RGBA'); im = im.crop(im.getbbox()); w, h = im.size; im = im.crop((0, 0, w, int(h * .62))); k2 = 250 / im.height; im = im.resize((round(im.width * k2), 250), Image.LANCZOS)
    c = Image.new('RGBA', (260, 260)); c.paste(im, ((260 - im.width) // 2, 8)); edge(c).save(f'assets/ui/art/skin_{k}.png')
# mua da: da nham thach keo duoi lua
c = Image.new('RGBA', (192 * S, 192 * S)); d = ImageDraw.Draw(c)
for (x, y, s) in ((112, 128, 1.0), (46, 88, .55), (150, 58, .5)):
    for col, q in (('#ff6a1c', 1.0), ('#ffc23a', .62), ('#fff2a8', .30)):
        L = 108 * s * (1.25 - .25 * (1 - q)); r = 38 * s * q; a = math.radians(-52); ux, uy = math.cos(a), math.sin(a); nx, ny = -uy, ux
        d.polygon([(v[0] * S, v[1] * S) for v in ((x + nx * r, y + ny * r), (x + ux * L * q, y + uy * L * q), (x - nx * r, y - ny * r))], fill=col)
ro = Image.open('assets/ui/icons2/wp_stone_lava.png').convert('RGBA')
for (x, y, s) in ((112, 128, 1.0), (46, 88, .55), (150, 58, .5)):
    z = int(94 * s * S); q = ro.resize((z, z), Image.LANCZOS); c.alpha_composite(q, (int(x * S - z / 2), int(y * S - z / 2)))
edge(c.resize((192, 192), Image.LANCZOS)).save('assets/ui/icons2/sk_meteor.png')
# loc xoay: cac vong xoan hep dan xuong duoi
c = Image.new('RGBA', (192 * S, 192 * S)); d = ImageDraw.Draw(c)
for i in range(6):
    y = 34 + i * 26; w = 76 - i * 12; x = 96 + 7 * math.sin(i * 1.3); h = 17 - i * 1.4
    for col, dy, k in (('#8d7a55', 5, 1.0), ('#e9dcb8', 0, 1.0), ('#fffaf0', -3, .7)):
        d.ellipse([(x - w * k) * S, (y + dy - h * k) * S, (x + w * k) * S, (y + dy + h * k) * S], fill=col)
    d.ellipse([(x - w * .55) * S, (y - 6 - h * .42) * S, (x + w * .55) * S, (y - 6 + h * .42) * S], fill='#a8976e')
edge(c.resize((192, 192), Image.LANCZOS)).save('assets/ui/icons2/sk_tornado.png')
