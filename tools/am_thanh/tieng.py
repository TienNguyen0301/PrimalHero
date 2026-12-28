"""Dựng toàn bộ tiếng động của game vào game/assets/audio/sfx. Chạy: python3 tools/am_thanh/tieng.py [tên...]
Nốt nhạc của tiếng nhặt, xây, thưởng đều thuộc thang Đô - Rê - Mi - Son - La, cùng giọng với nhạc nền (nhac.py)."""
import os, sys, zlib
import numpy as np
import nen as N
from nen import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/audio/sfx"); T = {}
def am(db, *names, n=1):  # khai báo một tiếng: độ to và số bản khác nhau (ten, ten_2, ten_3)
    def deco(f):
        for i in range(n): T[f.__name__ + ("_%d" % (i + 1) if i else "")] = (f, i, db)
        return f
    return deco
U = lambda a, b: N.rng.uniform(a, b)

# ---- đốn gỗ, đập đá
@am(-15, n=4)
def chat_go(i): return rev(mix((wood_hit([205, 228, 188, 243][i], 1.0), 0, 1), (chips(.22, 12), .025, .30)), .35, .10)
@am(-15, n=2)
def do_go(i):  # cây đổ: răng rắc, đổ rầm, lá rơi
    return rev(mix((wood_hit(170 + 20 * i, 1.1), 0, .9), (crackle(.16, 26), .02, .55), (drum(66, .5, .2), .15, 1.0), (wood_hit(120, .5), .155, .6), (chips(.45, 22), .17, .35), (leaves(.75, .12), .08, .30)), .5, .16)
@am(-15, n=4)
def dap_da(i): return rev(mix((stone_hit([1650, 1880, 1500, 2050][i], .18, 1.3), 0, 1), (pebbles(.26, 12), .03, .26)), .35, .12)
@am(-15, n=2)
def vo_da(i): return rev(mix((stone_hit(1200 + 160 * i, .2, 1.2), 0, 1), (stone_hit(820, .2), .035, .8), (thump(62, .32, 1.4), .01, 1.0), (pebbles(.6, 40, 900, 3600), .03, .5), (norm(bp(white(.35) * dec(.35, .3), 400, 2600)), .01, .22)), .5, .16)
# ---- nhặt đồ: ngắn, có nốt, game tự nâng cao độ khi nhặt liên tục
@am(-21, n=2)
def nhat_go(i): return mix((tok(72, .34, .55), 0, 1), (tok(79, .30, .45), .042, .55), (chips(.06, 3), 0, .10))
@am(-21, n=2)
def nhat_soi(i): return mix((clink(84, .28, 1.0), 0, .8), (tok(72, .2, .3), 0, .5), (clink(91, .24, .8), .046, .5), (stone_hit(2300, .06, .6, .4), 0, .22))
@am(-23)
def nhat_xp(i): return rev(mix((kal(84, .5), 0, .8), (kal(91, .55), .05, .6), (whoosh(.16, 2500, 6000, .4), 0, .05)), .5, .22)
@am(-19, n=2)
def nhat_vo_so(i): return rev(mix((clink(88, .4, 1.5), 0, .8), (clink(95, .45, 1.7), .055, .8), (clink(100, .4, 1.4), .11, .35), (tok(76, .2, .3), 0, .25)), .45, .18)
@am(-18)
def nhat_ngoc(i): return rev(mix(*[(kal(m, 1.0), k * .06, .8) for k, m in enumerate([84, 88, 91, 96])], (clink(103, .6, 2.4), .20, .25)), .9, .35)
@am(-19)
def hoi_mau(i): return rev(mix((flute(76, .30, 0, .16), 0, .45), (flute(79, .42, .5, .16), .10, .5), (kal(84, .7), .11, .5), (kal(88, .7), .17, .4)), .7, .30)
@am(-17)
def nhat_do(i): return rev(mix((drum(120, .3, .4), 0, .5), (tok(72, .5), 0, .8), (tok(76, .5), .07, .8), (tok(79, .5), .14, .8), (tok(84, .8, 1.3), .21, 1), (kal(96, .9), .22, .35), (grains(.4, 10, lambda: clink(U(96, 108), .2), 2), .24, .10)), .7, .28)
@am(-15)
def do_tui(i):  # trút bao về kho: gỗ đá lộp độp rồi chốt bằng cú nện
    L = [((wood_hit(U(190, 330), .5, .18) if N.rng.random() < .55 else stone_hit(U(1300, 2300), .1)), k * .052 + U(0, .02), U(.3, .6)) for k in range(9)]
    return rev(mix(*L, (drum(78, .45, .35), .50, 1.1), (tok(72, .6), .50, .6), (tok(79, .7), .57, .6), (pebbles(.3, 10), .52, .22)), .5, .18)
@am(-19)
def tui_day(i): return mix((drum(150, .18, .3), 0, .7), (tok(64, .28, .5, .4), 0, .8), (drum(130, .22, .3), .13, .7), (tok(60, .34, .5, .4), .13, .8))
# ---- góp đồ và xây nhà
@am(-19, n=2)
def gop_go(i): return mix((tok(60, .32, .6), 0, 1), (wood_hit(250 + 30 * i, .5, .14), 0, .40))
@am(-19, n=2)
def gop_da(i): return mix((tok(60, .22, .4), 0, .6), (clink(72, .26, .9), 0, .5), (stone_hit(1500 + 200 * i, .1), 0, .45))
@am(-17, n=4)
def bua(i): return rev(mix((wood_hit([300, 345, 270, 380][i], 1.1, .2), 0, 1), (tok([67, 69, 64, 72][i], .22, .35), 0, .30), (stone_hit(1900, .05, .5, .3), 0, .22)), .35, .12)
@am(-17)
def dung_gian(i):  # dựng giàn: dây rít, gỗ chống xuống
    c = norm(voice(.30, lambda t: 150 + 90 * t, lambda T: [(700, .3, 1), (1500, .25, .6)], .2, .10, .15)); return rev(mix((c * env(.30, .05, .12), 0, .22), (wood_hit(210, .8), .10, .7), (wood_hit(250, .8), .23, .7), (wood_hit(180, .9), .36, .9), (chips(.2, 8), .37, .2)), .4, .14)
@am(-14)
def xay_xong(i):  # chốt nhà: trống lăn, nện mạnh, đàn gỗ chạy lên, vỏ sò rung
    L = [(drum(150 - 8 * k, .2, .5), k * .045, .28 + .10 * k) for k in range(5)]; h = .24
    L += [(drum(62, .8, .45, .9), h, 1.5), (drum(94, .5, .5), h, .8), (wood_hit(170, 1.1), h, .7)]
    L += [(tok(m, .9, 1.2), h + k * .062, .62) for k, m in enumerate([60, 64, 67, 72, 76, 79, 84])] + [(kal(m, 1.4), h + .40, .30) for m in (84, 88, 91)]
    return rev(mix(*L, (grains(.8, 22, lambda: clink(U(98, 110), .2), 2), h + .30, .16), (chips(.4, 14), h + .02, .22)), .9, .26)
@am(-14)
def ren_xong(i):  # búa nện đe đá, lửa phụt
    a = lambda f: mix((stone_hit(f, .3, 3.2), 0, 1), (modal(.9, f * .62, [(1, .6, .8), (2.76, .5, .5), (5.4, .3, .3)], .002), 0, .5)); return rev(mix((a(1500), 0, .8), (a(1700), .16, .9), (fire(.55), .30, .45), (drum(74, .6, .4), .32, 1.0), (tok(76, .6), .34, .5), (tok(79, .6), .40, .5), (tok(84, .8, 1.3), .46, .7), (kal(96, 1.0), .47, .3)), .8, .24)
@am(-14)
def rao_vo(i): return rev(mix((crackle(.20, 46), 0, .8), (wood_hit(150, 1.2), 0, 1), (wood_hit(200, 1.2), .05, .9), (wood_hit(120, 1.0), .11, .9), (drum(58, .6, .3), .03, 1.1), (chips(.6, 34), .05, .5)), .5, .16)
# ---- bắn, ném
@am(-20, n=3)
def nem_vut(i): return whoosh([.21, .24, .19][i], [620, 540, 720][i], [2300, 2000, 2700][i])
@am(-18, n=3)
def ban_na(i): f = [196, 220, 175][i]; return mix((pluck(f, .20, .7, .10), 0, .7), (tok(64 + i, .1, .2), 0, .25), (whoosh(.18, 900, 3200, .5, .3), .01, .55))
@am(-17, n=3)
def ban_cung(i): f = [147, 165, 131][i]; return mix((pluck(f, .34, .8, .20), 0, .9), (thump(150, .07, .5), 0, .5), (click(.003, 1500, 6000), 0, .35), (whoosh(.20, 1400, 4800, .45, .28), .012, .55))
@am(-16, n=2)
def ban_no(i): return mix((wood_hit(330 + 30 * i, 1.2, .14), 0, .9), (pluck(110, .24, .9, .12), .004, .8), (thump(95, .12, .8), 0, .7), (whoosh(.18, 1700, 5200, .4, .25), .012, .5))
@am(-18)
def thoi_ten(i): d = .16; return mix((norm(shape(white(d) * env(d, .008, .1) ** 1.6, lambda t, f: band(f, 850, .55) + .5 * band(f, 2300, .3))), 0, 1), (tok(57, .1, .2, .6), 0, .4), (whoosh(.18, 2200, 6000, .35, .3), .03, .3))
@am(-17)
def quay_day(i): return mix(*[(whoosh(.17, 420, 1300 + 250 * k, .5), k * .105, .5 + .2 * k) for k in range(3)])
@am(-17)
def ti_lua(i): return mix((fire(.42, .015), 0, 1), (whoosh(.26, 500, 1900, .6, .3), 0, .6))
@am(-15)
def vut_lon(i): return mix((whoosh(.42, 260, 1500, .7, .42), 0, 1), (whoosh(.34, 1200, 4200, .4, .45), .03, .4), (thump(80, .3, .6), .05, .35))
# ---- trúng đòn
@am(-16, n=4)
def da_trung_nguoi(i):  # đòn thường: gọn, có đáy, da thịt
    f = [118, 104, 130, 96][i]; return sat(mix((thump(f, .15, 1.6, .016), 0, 1.1), (norm(bp(white(.07) * dec(.07, .04), 500, 2600)), 0, .55), (click(.003, 1500, 7000), 0, .6), (wood_hit(260 + 25 * i, .6, .1), 0, .25)), 1.9)
@am(-14)
def chi_mang(i): return rev(sat(mix((thump(88, .26, 2.0, .02), 0, 1.3), (stone_hit(1500, .2, 1.8), 0, .7), (norm(bp(white(.12) * dec(.12, .07), 600, 5200)), 0, .6), (clink(96, .35, 1.6), .012, .30)), 1.8), .5, .18)
@am(-15, n=3)
def quai_guc(i): f = [230, 190, 270][i]; v = voice(.26, lambda t: f * np.exp(-t * 4.2), lambda T: [(780 - 900 * T, .35, 1), (1900 - 1500 * T, .25, .5)], .5, .04, .3) * env(.26, .008, .17); return rev(mix((v, 0, .5), (thump(120, .18, 1.8), 0, 1), (norm(bp(white(.16) * dec(.16, .1), 300, 1800)), .02, .4), (pebbles(.2, 6), .05, .15)), .4, .14)
@am(-14)
def bi_trung(i): return sat(mix((thump(92, .22, 1.2), 0, 1.2), (drum(135, .2, .5), 0, .5), (norm(bp(white(.09) * dec(.09, .05), 300, 1600)), 0, .5)), 1.7)
@am(-14)
def ha_guc(i): return rev(mix((drum(82, .6, .4), 0, 1), (drum(66, .7, .3), .24, 1), (drum(50, 1.0, .25), .54, 1.2), (flute(69, .30, 0, .2), 0, .35), (flute(67, .30, 0, .2), .24, .35), (flute(64, .95, 1, .2, .4), .52, .45)), .9, .30)
@am(-15, n=2)
def bang_vo(i): return rev(mix((norm(modal(.35, 2600 + 300 * i, [(1, 1, .25), (1.34, .8, .22), (1.9, .7, .16), (2.7, .5, .10)], .02)), 0, .5), (grains(.38, 34, lambda: norm(modal(.08, U(2800, 7800), [(1, 1, .06), (1.5, .5, .04)])), 2.6), 0, .6), (thump(110, .16, 1.4), 0, .8), (click(.004, 2500, 12000), 0, .5)), .6, .22)
@am(-15, n=2)
def set_danh(i): d = .7; z = norm(shape(white(d) * dec(d, .55), lambda t, f: 1 / (1 + (f / (350 + 9000 * np.exp(-t / .03))) ** 2))); return rev(sat(mix((crackle(.09, 40), 0, .9), (z, 0, .9), (thump(64, .4, 2.2), .01, 1.0), (crackle(.25, 24), .06, .35)), 2.2), .7, .22)
@am(-17)
def no_doc(i):  # nước độc bắn: bụp, sủi bọt
    b = lambda: (lambda d, f: np.sin(2 * np.pi * (f * tt(d) + f * 2.2 * tt(d) ** 2 / d / 2)) * env(d, .004, d * .7))(U(.03, .07), U(260, 800)); return mix((thump(140, .16, 1.0), 0, .8), (norm(bp(white(.14) * dec(.14, .09), 350, 1900)), 0, .7), (grains(.5, 20, b, 1.8), .04, .55), (norm(bp(white(.6) * env(.6, .08, .5), 2600, 7000)), .03, .10))
@am(-17)
def nuoc_ban(i): b = lambda: (lambda d, f: np.sin(2 * np.pi * (f * tt(d) + f * 1.8 * tt(d) ** 2 / d / 2)) * env(d, .003, d * .7))(U(.02, .05), U(500, 1500)); return mix((norm(shape(white(.32) * dec(.32, .26), lambda t, f: band(f, 1900 - 2800 * t, .8))), 0, .8), (thump(120, .13, 1.0), 0, .7), (grains(.3, 16, b, 2.4), .03, .4))
@am(-19, n=2)
def da_roi(i): return mix((stone_hit(1150 + 200 * i, .14), 0, 1), (stone_hit(1500, .1), .085, .4), (stone_hit(1700, .08), .14, .2), (pebbles(.2, 8), .02, .25))
@am(-14, n=3)
def bom_no(i): return rev(boom([.85, .9, .8][i], [58, 52, 64][i], [5200, 4400, 6000][i]), .6, .14)
@am(-12)
def bom_no_to(i): return rev(boom(1.7, 42, 6800, 1.3), 1.1, .22)
# ---- kỹ năng
@am(-15)
def gai_moc(i): return rev(mix((crackle(.3, 40), 0, .5), *[(wood_hit(150 + 45 * k, .8, .2), .05 * k, .6) for k in range(5)], (leaves(.6, .08), 0, .45), (thump(70, .3, 1.0), 0, .8)), .5, .16)
@am(-16)
def khien_xuong(i): return rev(mix(*[(tok(m, .4, .5), .045 * k, .6) for k, m in enumerate([60, 67, 72, 76])], (stone_hit(1300, .2, 1.5), .18, .5), (drum(90, .4, .3), .18, .8), (kal(84, 1.0), .2, .3)), .7, .25)
# ---- thú, trùm
@am(-15)
def canh_bao_bo(i): d = .75; return rev(voice(d, lambda t: 92 + 34 * np.sin(np.pi * t / d) - 16 * t, lambda T: [(420 + 240 * np.sin(np.pi * np.clip(T / d, 0, 1)), .35, 1), (1150, .3, .5), (2400, .3, .16)], .8, .06, .35) * env(d, .05, .35), .6, .18)
@am(-14)
def boss_xuat_hien(i): d = 1.7; v = voice(d, lambda t: 60 + 40 * np.sin(np.pi * np.clip(t / d, 0, 1) ** .7), lambda T: [(330 + 330 * np.sin(np.pi * np.clip(T / d, 0, 1)), .4, 1), (980, .35, .6), (2300, .4, .22)], 1.0, .08, .5) * env(d, .10, .8); return rev(mix((drum(48, 1.0, .3), 0, 1.2), (sat(v, 1.6), .12, .8), (horn(38, 1.5), .12, .30), (drum(48, .9, .3), .62, .9)), 1.4, .30)
@am(-14)
def boss_ha(i): d = 1.0; v = voice(d, lambda t: 120 * np.exp(-t * 1.1), lambda T: [(700 - 420 * T, .4, 1), (1500 - 700 * T, .3, .5)], .9, .08, .4) * env(d, .03, .6); return rev(mix((sat(v, 1.5), 0, .55), (boom(1.4, 44, 4200, 1.4), .55, 1.0), (pebbles(1.0, 50, 700, 2800), .6, .3), *[(tok(m, 1.0, 1.4), 1.05 + .07 * k, .45) for k, m in enumerate([60, 67, 72, 76, 79, 84])]), 1.2, .26)
@am(-14)
def rua_buoc(i): return rev(mix((thump(38, .6, 1.4, .05), 0, 1.4), (drum(56, .6, .15), 0, .8), (pebbles(.4, 14, 700, 2200), .04, .22), (norm(bp(white(.4) * dec(.4, .3), 120, 700)), 0, .35)), .6, .16)
@am(-18, n=2)
def pet_khi_keu(i):
    c = lambda f, d: voice(d, lambda t: f * (1 + .5 * np.sin(np.pi * t / d)), lambda T: [(1150, .3, 1), (2500, .25, .6)], .25, .03, .2) * env(d, .012, d * .5); return mix((c(430 + 50 * i, .10), 0, .7), (c(520, .11), .13, .85), (c(610 - 40 * i, .16), .27, 1))
@am(-15)
def chim(i): c = lambda f, d: voice(d, lambda t: f * (1.25 - .55 * t / d), lambda T: [(1900, .4, 1), (3400, .3, .7)], .7, .06, .35) * env(d, .015, d * .5); return rev(mix((c(760, .34), 0, 1), (c(700, .40), .42, .8), (whoosh(.30, 250, 800, .6), .25, .35), (whoosh(.30, 250, 800, .6), .60, .30)), 1.0, .28)
@am(-17)
def chuong(i):  # chuông rùa: đá và đồng, kèm tù và gọi về
    b = lambda d: modal(d, 196, [(.5, .6, 3.6), (1, 1, 3.0), (1.2, .55, 2.2), (1.5, .4, 1.9), (2.01, .55, 1.6), (2.68, .35, 1.0), (3.02, .3, .8), (4.1, .22, .5), (5.4, .14, .3)], .001); return rev(mix((b(3.4), 0, .8), (click(.004, 800, 5000), 0, .4), (b(2.9), .85, .75), (click(.004, 800, 5000), .85, .35), (horn(55, 1.3), .10, .28), (horn(60, 1.6), 1.0, .34)), 1.5, .28)
@am(-18)
def dem_toi(i): return rev(mix((horn(45, 1.5, .2), 0, .6), (horn(52, 1.3, .2), .35, .35), *[(drum(56, .7, .3), .1 + .55 * k, .8 + .15 * k) for k in range(3)], (drum(84, .3, .4), 1.48, .5), (drum(84, .3, .4), 1.62, .6)), 1.5, .32)
@am(-25, n=4)
def buoc_co(i): d = .10; return mix((norm(shape(white(d) * env(d, .008, .08) ** 1.5, lambda t, f: band(f, [2600, 3000, 2300, 2800][i], .8))), 0, .6), (thump(95 + 8 * i, .07, .5), 0, .7))
# ---- giao diện
@am(-22, n=2)
def ui_bam(i): return mix((tok(76 - 2 * i, .13, .22), 0, 1), (click(.002, 1500, 6000), 0, .25))
@am(-19)
def ui_mua(i): return rev(mix((tok(72, .3, .5), 0, .8), (tok(79, .4, .6), .06, .8), (clink(91, .35, 1.2), .065, .5), (clink(96, .4, 1.4), .12, .5), (drum(140, .16, .3), 0, .35)), .5, .18)
@am(-20)
def ui_khong_duoc(i): return mix((tok(55, .16, .35, .3), 0, 1), (drum(130, .12, .3), 0, .4), (tok(52, .22, .4, .3), .105, 1), (drum(115, .15, .3), .105, .4))
@am(-17)
def len_do(i): return rev(mix((drum(100, .35, .5), 0, .9), (stone_hit(1600, .15, 1.6), 0, .5), (tok(67, .4), .02, .7), (tok(74, .4), .08, .7), (tok(79, .6, 1.2), .14, .9), (clink(98, .5, 2.0), .15, .3)), .6, .22)
# ---- nhạc hiệu
@am(-15)
def jingle_mo_khoa(i): return rev(mix((drum(96, .4, .4), 0, .7), *[(tok(m, .8, 1.1), .075 * k, .75) for k, m in enumerate([67, 72, 76])], (tok(79, 1.0, 1.4), .245, .95), (kal(91, 1.2), .25, .4), (grains(.6, 14, lambda: clink(U(98, 108), .2), 2), .27, .12)), .9, .28)
@am(-14)
def jingle_len_cap(i): return rev(mix(*[(drum(120 + 6 * k, .22, .5), .06 * k, .35 + .08 * k) for k in range(4)], (drum(70, .7, .45), .26, 1.2), *[(tok(m, .9, 1.2), .26 + .07 * k, .75) for k, m in enumerate([60, 67, 72, 76, 79])], (flute(84, .75, 1, .12, -1.0), .60, .32), (tok(84, 1.0, 1.4), .61, .9), (kal(88, 1.2), .62, .35), (kal(91, 1.2), .62, .35)), 1.0, .30)
@am(-13)
def jingle_thang(i):
    q = .20; L = [(drum(64, .7, .45), 0, 1.2), (drum(64, .7, .45), 3 * q, 1.0), (drum(100, .3, .6), 4 * q, .7), (drum(100, .3, .6), 5 * q, .8), (drum(58, 1.0, .5), 6 * q, 1.4)] + [(drum(180, .15, .7), k * q + q / 2, .35) for k in range(6)]
    M = [(67, 0, 1), (72, 1, 1), (76, 2, 1), (74, 3, .5), (76, 3.5, .5), (79, 4, 2), (84, 6, 4)]; L += [(tok(m, .9, 1.3), b * q, .8) for m, b, _ in M] + [(horn(m - 12, l * q * .95 + .08, .05), b * q, .34) for m, b, l in M] + [(kal(m, 1.6), 6 * q, .35) for m in (84, 88, 91)] + [(tok(m, 1.2, 1.4), 6 * q, .5) for m in (60, 67, 76)]
    return rev(mix(*L, (grains(.9, 24, lambda: clink(U(98, 110), .2), 2), 6 * q + .03, .14)), 1.2, .28)
@am(-15)
def jingle_thua(i): return rev(mix((drum(70, .7, .3), 0, 1), (drum(60, .8, .3), .8, 1), (drum(48, 1.2, .25), 1.6, 1.1), (flute(76, .38, .5, .15), 0, .5), (flute(74, .38, .5, .15), .4, .5), (flute(72, .75, 1, .15), .8, .5), (flute(69, 1.3, 1.2, .16, .5), 1.6, .55), (tok(57, 1.0, 1.4, .5), 1.6, .6), (tok(52, 1.0, 1.4, .5), 1.6, .5)), 1.3, .34)

if __name__ == "__main__":
    from concurrent.futures import ThreadPoolExecutor
    want = sys.argv[1:]; J = []
    for k, (f, i, db) in T.items():
        if want and f.__name__ not in want: continue
        N.seed(zlib.crc32(k.encode())); x = level(trim(f(i)), db); J.append((k, x)); print("%-18s %.2fs to %.1f dB đỉnh %.2f" % (k, len(x) / SR, loud(x), abs(x).max()))
    with ThreadPoolExecutor(3) as p: list(p.map(lambda j: save(j[1], os.path.join(OUT, j[0] + ".ogg")), J))
    print(len(J), "tiếng")
