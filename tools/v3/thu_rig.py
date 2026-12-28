# Bộ xương tự dựng cho 18 thú cưỡi mới: đo chân, bụng, yên ngay trên lưới vừa đẽo rồi đặt xương, chia trọng số, đặt khoá idle + run.
# Trục Blender: mặt trước -Y, trên +Z. Sau bước này yên nằm đúng y = 0 nên trong mounts.json "back" luôn là 0; dòng RIG in ra chiều cao yên để ghi vào "seat".
import bpy, math
import numpy as np
from mathutils import Vector
from thu_rig_so import SY
# seat: chiều cao mặt yên (m). sy: vị trí yên theo chiều dài 0 mũi .. 1 đuôi (None = tự tìm chỗ trũng). legs: 4 chân hoặc 2 chân. amp: biên độ chân (độ). neck/head: khớp cổ, tâm đầu theo (dài, cao). tail: chỗ bắt đầu đuôi theo chiều dài.
B = dict(seat=1.16, sy=None, legs=4, amp=30, neck=None, head=None, tail=None, wag=7, nod=4, wide=1.0, long=1.0, zy=None)  # zy: chỗ đo cao mặt yên khi có sừng, gạc vươn ngang trên yên
T = {
    "mt_goat": dict(B), "mt_leafbird": dict(B, legs=2, amp=34, nod=5, seat=1.24), "mt_hyena": dict(B), "mt_skullbird": dict(B, legs=2, amp=32, seat=1.20),
    "mt_icebear": dict(B, seat=1.26, amp=26), "mt_axolotl": dict(B, seat=1.08, amp=28, wag=12), "mt_antelope": dict(B, seat=1.24, amp=36), "mt_zebra": dict(B, seat=1.24, amp=36),
    "mt_emberfox": dict(B, seat=1.16, amp=36, wag=9), "mt_phoenix": dict(B, legs=2, amp=36, seat=1.24), "mt_lavabuffalo": dict(B, seat=1.28, amp=26), "mt_ankylo": dict(B, seat=1.0, amp=26, wag=10, long=.82),
    "mt_nghe": dict(B, seat=1.06), "mt_jaguar": dict(B, seat=1.16, amp=36, wag=10), "mt_peacock": dict(B, legs=2, amp=32, seat=1.14, wag=4), "mt_mammoth": dict(B, seat=1.20, amp=24), "mt_deer": dict(B, zy=.73, seat=1.12, amp=36), "mt_tricera": dict(B, seat=1.05, long=.93, amp=26),
}


def S(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def ray(ob, x, y, up, z0=-1e3):  # bắn tia tìm mặt trên (up=False) hoặc mặt dưới (up=True); lưới đã rút gọn nên không dò theo đỉnh được
    ok, p, *_ = ob.ray_cast(Vector((x, y, z0 if up else 1e3)), Vector((0, 0, 1 if up else -1))); return p.z if ok else None


def rig(name, C, ob):
    q = dict(T[name], sy=SY[name]); bpy.context.view_layer.update(); P = np.array([v.co for v in ob.data.vertices]); lo, hi = P.min(0), P.max(0); sz = hi - lo; tp = lambda y, up=False, xs=(-.03, 0, .03): [a - lo[2] for a in (ray(ob, (lo[0] + hi[0]) / 2 + i * sz[1], lo[1] + y, up, lo[2] + .10 * sz[2]) for i in xs) if a is not None]; P = P - [(lo[0] + hi[0]) / 2, lo[1], lo[2]]; L, H = sz[1], sz[2]
    ys = np.linspace(.32, .74, 43) * L; top = np.array([max(tp(y), default=9e9) for y in ys])
    y0 = q["sy"] * L if q["sy"] else ys[int(np.argmin(top))]; zs = float(np.percentile([a for i in (-.02, 0, .02, .04) for a in tp((q["zy"] * L if q["zy"] else y0) + i * L)], 30)); L0 = L; k = q["seat"] / zs; P = (P - [0, y0, 0]) * k; L *= k; H *= k; st = q["seat"]; P[:, 0] *= q["wide"]; P[:, 1] *= q["long"]; L *= q["long"]
    f = P[P[:, 2] < .10 * st]; X = []  # bàn chân
    if q["legs"] == 4:
        yy = np.sort(f[:, 1]); g = np.diff(yy); i = int(np.argmax(g)); cut = (yy[i] + yy[i + 1]) / 2
        for n, sx, fr in (("FL", 1, 1), ("FR", -1, 1), ("BL", 1, 0), ("BR", -1, 0)): a = f[(f[:, 0] * sx > 0) & ((f[:, 1] < cut) == bool(fr))]; X.append((n, (a.min(0) + a.max(0)) / 2, np.ptp(a, 0) / 2))
    else:
        for n, sx in (("FL", 1), ("FR", -1)): a = f[f[:, 0] * sx > 0]; X.append((n, (a.min(0) + a.max(0)) / 2, np.ptp(a, 0) / 2))
        cut = X[0][1][1]
    belly = float(np.median(tp(cut / k / q["long"] + y0, True))) * k; hip = belly + .22 * (st - belly) if q["legs"] == 4 else belly + .10; r = float(np.mean([max(a[2][0], a[2][1]) for a in X])); fy = min(a[1][1] for a in X); by = max(a[1][1] for a in X)
    x, y, z = P.T; y1 = y.min(); ye = y.max(); W = {"Body": np.ones(len(P))}
    N = np.array([q["neck"][0] * L + y1, q["neck"][1] * H]) if q["neck"] else np.array([fy - .02 if q["legs"] == 4 else -.22, st * .80]); a = P[y < y1 + .16 * L]; a = a[a[:, 2] > belly]; D = np.array([q["head"][0] * L + y1, q["head"][1] * H]) if q["head"] else np.array([a[:, 1].mean(), a[:, 2].mean()])
    d = D - N; ln = np.linalg.norm(d); d /= ln; t = (y - N[0]) * d[0] + (z - N[1]) * d[1]; up = S(belly * .55, belly * .95, z); wn = S(-.06, .30 * ln + .08, t) * up; wh = S(.45 * ln, .85 * ln, t) * up
    yt = q["tail"] * L + y1 if q["tail"] else by + r * .9; lt = max(.15, ye - yt); ut = np.maximum(S(belly * .35, belly * .7, z), S(by + r, by + 1.3 * r, y)); w1 = S(0, .30 * lt, y - yt) * ut; w2 = S(.35 * lt, .75 * lt, y - yt) * ut
    W["Neck"] = wn * (1 - wh); W["Head"] = wn * wh; W["Tail1"] = w1 * (1 - w2); W["Tail2"] = w1 * w2; W["Body"] = (1 - wn) * (1 - w1); ls = np.zeros(len(P)); kn = hip * .50
    for n, c, e in X:
        side = (x * np.sign(c[0]) > -.01) & ((y < cut) == (c[1] < cut) if q["legs"] == 4 else True); dist = np.hypot(x - c[0], y - c[1]) / r; wz = 1 - S(belly - .03, hip + .10, z) if q["legs"] == 4 else 1 - S(belly - .06, belly + .10, z); wr = np.where(z < belly * .8, 1 - S(1.9, 2.5, dist), 1 - S(1.5, 2.3, dist)) * np.where((y > yt) & (y > c[1] + 1.25 * r), 0, 1); w = wz * wr * side; lw = 1 - S(kn - .06, kn + .06, z); W[n + "_Up"] = w * (1 - lw); W[n + "_Low"] = w * lw; ls = np.maximum(ls, w)
    for b in ("Body", "Neck", "Head", "Tail1", "Tail2"): W[b] = W[b] * (1 - ls)
    ob.data.vertices.foreach_set("co", P.astype(np.float32).ravel()); ob.data.update()
    arm = bpy.data.armatures.new("Armature"); ao = bpy.data.objects.new("Armature", arm); bpy.context.scene.collection.objects.link(ao); bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = ao; ao.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    J = [("Root", (0, 0, 0), None), ("Body", (0, 0, st * .72), "Root"), ("Neck", (0, N[0], N[1]), "Body"), ("Head", (0, *(N + d * ln * .62)), "Neck"), ("Tail1", (0, yt, float(np.median(z[(y > yt) & (y < yt + .1 * L)])) if ((y > yt) & (y < yt + .1 * L)).any() else st * .8), "Body"), ("Tail2", (0, yt + lt * .5, float(np.median(z[y > yt + lt * .5]))), "Tail1")]
    for n, c, e in X: J += [(n + "_Up", (c[0], c[1], hip), "Body"), (n + "_Low", (c[0], c[1], kn), n + "_Up")]
    for n, h, p in J: b = arm.edit_bones.new(n); b.head = h; b.tail = Vector(h) + Vector((0, 0, .1)); b.roll = 0; b.parent = arm.edit_bones[p] if p else None
    bpy.ops.object.mode_set(mode="OBJECT"); tot = sum(W.values())
    for n, w in W.items():
        g = ob.vertex_groups.new(name=n); w = w / np.maximum(tot, 1e-6)
        for i in np.flatnonzero(w > .02): g.add([int(i)], float(w[i]), "REPLACE")
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False); ob.parent = ao; ob.modifiers.new("a", "ARMATURE").object = ao
    move(name, q, ao, hip); print("RIG", name, "yên %.2f" % st, "dài %.2f cao %.2f rộng %.2f" % (np.ptp(y), z.max(), np.ptp(x)), "bụng %.2f" % belly, "yên ở %.2f" % ((-y1) / np.ptp(y)), "chân", [(a[0], a[1].round(2).tolist()[:2]) for a in X], "r %.2f" % r, "cổ", N.round(2).tolist(), "đầu", D.round(2).tolist(), "đuôi %.2f" % yt, "sau lưng cao %.2f" % P[(y > .20) & (y < .60)][:, 2].max())


def move(name, q, ao, hip):
    sc = bpy.context.scene; sc.render.fps = 24; ao.animation_data_create(); A = math.radians(q["amp"]); r = math.radians; pb = ao.pose.bones; two = q["legs"] == 2
    PH = {"FL": 0, "BR": 0, "FR": math.pi, "BL": math.pi}; ACT = []
    for b in pb: b.rotation_mode = "XYZ"
    for nm, n, step in (("idle", 56, 7), ("run", 14, 1)):
        ac = bpy.data.actions.new(nm); ao.animation_data.action = ac; ACT.append(ac)
        for f in range(0, n + 1, step):
            t = 2 * math.pi * f / n; R = {}; bz = 0.0
            if nm == "idle":
                R = {"Neck": (r(1.6) * math.sin(t), 0, 0), "Head": (r(1.5) * math.sin(t - .6), r(2.5) * math.sin(t), 0), "Tail1": (r(1.5) * math.sin(t), 0, 0), "Body": (0, 0, 0)}; bz = .006 * math.sin(t)
            else:
                th = A * math.sin(t); bz = -hip * (1 - math.cos(th)) + .012
                for g in ("FL", "FR") + (() if two else ("BL", "BR")): p = t + PH[g]; R[g + "_Up"] = (A * math.sin(p) - (A * .15 if two else 0), 0, 0); R[g + "_Low"] = (A * 1.25 * max(0.0, -math.cos(p)) ** 1.2, 0, 0)  # đưa chân ra trước thì co gối
                R.update({"Body": (r(1.8) * math.sin(2 * t), 0, 0), "Neck": (r(q["nod"]) * math.sin(2 * t + .8), 0, 0), "Head": (-r(q["nod"]) * .8 * math.sin(2 * t + .8), 0, 0)})
            W = q["wag"] * (.8 if nm == "idle" else 1); R["Tail1"] = (R.get("Tail1", (0, 0, 0))[0] + (r(2.5) * math.sin(2 * t) if nm == "run" else 0), 0, r(W) * .6 * math.sin(t)); R["Tail2"] = (0, 0, r(W) * math.sin(t - .9))
            for b in pb:
                x, up, yw = R.get(b.name, (0, 0, 0)); b.rotation_euler = (x, up + yw, 0); b.keyframe_insert("rotation_euler", frame=f)  # xương dựng đứng: trục Y của xương là trục đứng, xoay quanh nó là quay ngang
            pb["Body"].location = (0, bz, 0); pb["Body"].keyframe_insert("location", frame=f)
        for c in ac.fcurves:
            for p in c.keyframe_points: p.interpolation = "LINEAR" if nm == "run" else "BEZIER"
    ao.animation_data.action = None
    for ac in ACT: tr = ao.animation_data.nla_tracks.new(); tr.name = ac.name; tr.strips.new(ac.name, 0, ac).name = ac.name
    for b in pb: b.rotation_euler = (0, 0, 0); b.location = (0, 0, 0)
