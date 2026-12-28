# Buoc 2: rut gon luoi, trai UV, phu net ve cua tung goc len model, xuat GLB. blender -b -P turn3d_bl.py -- <vao.npz> <ten> <out.glb>
import bpy, bmesh, sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from turn_cfg import CFG
import turn_fit, thu_mat
A = sys.argv[sys.argv.index("--") + 1:]; Z = np.load(A[0]); NAME, OUT = A[1], A[2]; C = CFG[NAME]; nx, ny, nz = [int(a) for a in Z["dim"]]; occ = Z["occ"]; IM = os.path.basename(OUT)[:-4]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
me = bpy.data.meshes.new(IM); me.from_pydata(Z["v"].tolist(), [], Z["q"].tolist()); me.validate(); ob = bpy.data.objects.new(IM, me); sc.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bm = bmesh.new(); bm.from_mesh(me)
seen = set(); isl = []  # bo manh vun
for s0 in bm.verts:
    if s0 in seen: continue
    st = [s0]; seen.add(s0); g = []
    while st:
        x = st.pop(); g.append(x)
        for e in x.link_edges:
            y = e.other_vert(x)
            if y not in seen: seen.add(y); st.append(y)
    isl.append(g)
big = max(len(g) for g in isl); bmesh.ops.delete(bm, geom=[x for g in isl if len(g) < big * .02 for x in g], context="VERTS"); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
def mod(t, **k):
    m = ob.modifiers.new("m", t)
    for a, b in k.items(): setattr(m, a, b)
    bpy.ops.object.modifier_apply(modifier=m.name)
mod("SMOOTH", factor=.5, iterations=2); mod("TRIANGULATE"); mod("DECIMATE", ratio=min(1.0, C["tris"] / len(me.polygons)))
turn_fit.cut(NAME, ob)
bpy.ops.object.shade_smooth(); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.012, area_weight=.3); bpy.ops.object.mode_set(mode="OBJECT"); me = ob.data
R = C["tex"]; me.calc_loop_triangles(); co = np.array([v.co for v in me.vertices]); no = np.array([v.normal for v in me.vertices]); uv = np.array([l.uv for l in me.uv_layers[0].data])
pos = np.zeros((R, R, 3)); nor = np.zeros((R, R, 3)); hit = np.zeros((R, R), bool)
for t in me.loop_triangles:
    q = uv[list(t.loops)] * R; a, b = np.floor(q.min(0) - 1).astype(int), np.ceil(q.max(0) + 1).astype(int); a = np.clip(a, 0, R - 1); b = np.clip(b, 1, R); X, Y = np.meshgrid(np.arange(a[0], b[0]) + .5, np.arange(a[1], b[1]) + .5); d = (q[1][0] - q[0][0]) * (q[2][1] - q[0][1]) - (q[2][0] - q[0][0]) * (q[1][1] - q[0][1])
    if abs(d) < 1e-9: continue
    w1 = ((X - q[0][0]) * (q[2][1] - q[0][1]) - (q[2][0] - q[0][0]) * (Y - q[0][1])) / d; w2 = ((q[1][0] - q[0][0]) * (Y - q[0][1]) - (X - q[0][0]) * (q[1][1] - q[0][1])) / d; w0 = 1 - w1 - w2; m = (w0 > -.02) & (w1 > -.02) & (w2 > -.02)
    if not m.any(): continue
    i = list(t.vertices); fn = np.array(t.normal); yy, xx = np.nonzero(m); W = np.stack([w0[m], w1[m], w2[m]], 1); pos[yy + a[1], xx + a[0]] = W @ co[i]; nor[yy + a[1], xx + a[0]] = (W @ no[i]) * .6 + fn * .4; hit[yy + a[1], xx + a[0]] = True
P = pos[hit]; Nn = nor[hit]; Nn /= np.linalg.norm(Nn, axis=1)[:, None] + 1e-9; dim = np.array([nx, ny, nz]); U = np.clip(P / dim, 0, .9999); I = np.clip(P.astype(int), 0, dim - 1)
def first(o, ax, rev):  # vi tri voxel dac dau tien nhin tu mot phia
    o = np.flip(o, ax) if rev else o; k = np.where(o.any(ax), o.argmax(ax), 999); return np.where(k < 999, o.shape[ax] - 1 - k, k) if rev else k
def samp(im, u, v):  # u sang phai, v xuong duoi
    h, w = im.shape[:2]; x = np.clip(u * w - .5, 0, w - 1.001); y = np.clip(v * h - .5, 0, h - 1.001); s = max(1, int(round(max(w, h) / 420)))
    a, b = x.astype(int), y.astype(int); fx, fy = (x - a)[:, None], (y - b)[:, None]; im = im.astype(float); return (im[b, a] * (1 - fx) + im[b, np.minimum(a + 1, w - 1)] * fx) * (1 - fy) + (im[np.minimum(b + 1, h - 1), a] * (1 - fx) + im[np.minimum(b + 1, h - 1), np.minimum(a + 1, w - 1)] * fx) * fy
x, y, z = U.T; ix, iy, iz = I.T; TOL = 3.2
VW = [((0, -1, 0), "front", x, 1 - z, first(occ, 1, False)[iz, ix], iy, 1, 1.5), ((0, 1, 0), "back", 1 - x, 1 - z, first(occ, 1, True)[iz, ix], iy, -1, 1.0), ((1, 0, 0), "xp", y, 1 - z, first(occ, 2, True)[iz, iy], ix, -1, 1.0), ((-1, 0, 0), "xn", 1 - y, 1 - z, first(occ, 2, False)[iz, iy], ix, 1, 1.0), ((0, 0, 1), "top", x, 1 - y, first(occ, 0, True)[iy, ix], iz, -1, C.get("topw", .8))]
num = np.zeros((len(P), 3)); den = np.zeros(len(P)); n2 = np.zeros_like(num); d2 = np.zeros(len(P))
for d, k, u, v, fst, at, sg, kk in VW:
    if k == "top" and not C["top"]: continue
    c = samp(Z[k], turn_fit.uv(NAME, k, u, v), v); dt = Nn @ np.array(d); vis = np.where((at - fst) * sg < TOL, 1.0, 0.0); zz = turn_fit.view(NAME, k, P / dim, Nn); w = np.maximum(dt, 0) ** (4 if k != "top" else 8) * kk * vis * zz; num += c * w[:, None]; den += w; w = (zz + 1e-3) * (np.maximum(dt, 0) + .03) * (vis + .05) * (1 if k != "top" else .3); n2 += c * w[:, None]; d2 += w
k = np.clip(den / .05, 0, 1)[:, None]; col = num / np.maximum(den, 1e-6)[:, None] * k + n2 / d2[:, None] * (1 - k); col *= (1 - .28 * np.clip(-Nn[:, 2] - .3, 0, 1))[:, None]; col = thu_mat.put(NAME, Z, turn_fit.paint(NAME, P / dim, Nn, col), P, Nn, dim, occ, samp)
if C.get("alpha"):  # thú cưỡi mới: ghi lại mỗi điểm ảnh nằm ở đâu trên thân để thu_yen.py chỉ nhuộm đúng khăn yên
    pm = np.full((R, R, 3), -1, np.float32); pm[hit] = P / dim; np.save(OUT[:-4] + "_pos.npy", pm[::-1])
img = np.zeros((R, R, 3)); img[hit] = np.clip(col, 0, 255) / 255; done = hit.copy()
for _ in range(10):  # noi mau ra ngoai vien UV
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
        r = np.roll(done, s, ax); q = r & ~done; img[q] = np.roll(img, s, ax)[q]; done |= q
def save(a, n):
    im = bpy.data.images.new(n, a.shape[1], a.shape[0]); im.pixels.foreach_set(np.concatenate([a, np.ones(a.shape[:2] + (1,))], 2).astype(np.float32).ravel()); im.pack(); return im
mat = bpy.data.materials.new(IM); mat.use_nodes = True; nt = mat.node_tree; bs = nt.nodes["Principled BSDF"]; bs.inputs["Roughness"].default_value = .9; ti = nt.nodes.new("ShaderNodeTexImage"); ti.image = save(img, IM + "_albedo"); nt.links.new(ti.outputs[0], bs.inputs["Base Color"])
if C["glow"]:
    import colorsys
    mx = img.max(-1); mn = img.min(-1); s = (mx - mn) / np.maximum(mx, 1e-6); r, g, b = img[..., 0], img[..., 1], img[..., 2]
    m = {"hot": (r > .85) & (s > .72) & (g > .30), "ice": (b > .72) & (b > r * 1.18) & (s > .15), "green": (g > .62) & (g > b * 2.0) & (g > r * 1.12), "gem": ((r > .7) & (b > .55) & (g < .5)) | ((g > .55) & (g > r * 1.7))}[C["glow"]].astype(float)
    m = (m + np.roll(m, 1, 0) + np.roll(m, -1, 0) + np.roll(m, 1, 1) + np.roll(m, -1, 1)) / 5; gl = img * m[..., None] * .8; gl = (gl[::2, ::2] + gl[1::2, ::2] + gl[::2, 1::2] + gl[1::2, 1::2]) / 4; tg = nt.nodes.new("ShaderNodeTexImage"); tg.image = save(gl, IM + "_glow"); nt.links.new(tg.outputs[0], bs.inputs["Emission Color"]); bs.inputs["Emission Strength"].default_value = 1
me.materials.clear(); me.materials.append(mat); turn_fit.fit(NAME, C, ob, dim); os.makedirs(os.path.dirname(OUT), exist_ok=True)
nt.nodes.active = ti; bpy.ops.object.select_all(action="SELECT"); bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_yup=True, export_animations=True, export_image_format="JPEG", export_image_quality=90, export_attributes=False, export_vertex_color="NONE", **turn_fit.KW.get(NAME, {}))
co = np.array([ob.matrix_world @ v.co for v in ob.data.vertices]); print("XONG", NAME, len(ob.data.polygons), "tam giac", co.min(0).round(3).tolist(), co.max(0).round(3).tolist(), os.path.getsize(OUT) // 1024, "KB", flush=True)
