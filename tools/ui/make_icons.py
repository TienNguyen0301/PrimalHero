# Hinh mon do 192 px: anh chup tu model + vien toi. python3 tools/ui/make_icons.py <thu_muc_anh_chup> <thu_muc_ra>
import sys, glob, os
from PIL import Image, ImageFilter
src, out = sys.argv[1:3]
for f in sorted(glob.glob(src + '/*_25.png') + glob.glob(src + '/hero_roc_gr_*_20.png')):
    n = os.path.basename(f)[:-7].replace('hero_roc_', '')
    im = Image.open(f).convert('RGBA'); whole = 'hero_roc_' in f
    if not whole: im = im.crop(im.getbbox())
    s = 172; k = s / max(im.size); im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    c = Image.new('RGBA', (192, 192)); c.paste(im, ((192 - im.width) // 2, (192 - im.height) // 2))
    al = c.getchannel('A').filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1)); o = Image.new('RGBA', (192, 192), (24, 30, 28, 255)); o.putalpha(al); o.alpha_composite(c)
    if whole:  # mon mac tren nguoi: cat tron
        m = Image.new('L', (768, 768)); from PIL import ImageDraw; ImageDraw.Draw(m).ellipse((16, 16, 752, 752), fill=255); m = m.resize((192, 192)); bg = Image.new('RGBA', (192, 192), (62, 84, 76, 255)); bg.alpha_composite(o); bg.putalpha(m); o = bg
    o.save(f'{out}/{n}.png')
