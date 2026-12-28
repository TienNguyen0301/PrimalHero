# Dan bay cua vu khi co dai (V0.5): mui ten, phi tieu, manh xuong. Dau mui theo +Z (vao game la +Y), goc o giua than.
from ph_lib import *
DIR = WPN
ALL = {}


def prop(f):
    def g():
        p = PProp(f.__name__, 128, bevel=.012, ao=.15); f(p); return p
    ALL[f.__name__] = g; return f


def arrow(p, tip, cols, x=0, tilt=0, L=.92, w=.10, glow=.0, fl=BONE, fl2=BONE2, r=.026):
    T = lambda z: V((x + math.sin(tilt) * z, 0, math.cos(tilt) * z))
    p.log(T(-L * .55), T(L * .34), r, seg=6); d = V((math.sin(tilt), 0, math.cos(tilt)))
    p.crystal(T(L * .30), T(L * .30 + tip), w, cols, seg=4, sh=.30, glow=glow); p.bind(T(L * .29), d, r * 1.5, 2, .022)
    for i in range(3):
        a = i * 2 * pi / 3; o = V((math.cos(a), math.sin(a), 0))
        p.put(p.hull([T(-L * .56) + o * .02, T(-L * .56) + o * .11, T(-L * .40) + o * .13, T(-L * .27) + o * .02, T(-L * .56) + o * .02 + V((-o.y, o.x, 0)) * .012, T(-L * .27) + o * .02 + V((-o.y, o.x, 0)) * .012, T(-L * .40) + o * .13 + V((-o.y, o.x, 0)) * .012], 3), lambda q, m, t: mix(fl2, fl, .7), edge=0, var=.06)


@prop
def pr_arrow_ice(p): arrow(p, .30, ("#4fb8ec", "#d9f6ff"), w=.10, glow=.25)
@prop
def pr_arrow_thunder(p): arrow(p, .30, ("#e0a018", "#fff08a"), w=.10, glow=.7, fl=TEAL, fl2=TEALD)
@prop
def pr_bolt(p): arrow(p, .36, ("#6f686c", "#c3bcbc"), w=.17, r=.050, L=.86)
@prop
def pr_arrow_fire(p):
    for x, t in ((-.17, -.16), (0, 0), (.17, .16)): arrow(p, .24, ("#e8501a", "#ffc23a"), x=x, tilt=t, w=.085, glow=.9, L=.74, fl=TEAL, fl2=TEALD)
@prop
def pr_dart(p): arrow(p, .22, ("#5f9a1c", "#c8ff4a"), w=.055, glow=.5, L=.46, r=.018)
@prop
def pr_shard(p): p.fang((0, 0, -.20), (0, 0, .24), .085, (.07, 0, 0)); p.bind((0, 0, -.08), (0, 0, 1), .075, 2, .022)
