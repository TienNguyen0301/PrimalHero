# Dat model vao dung cho, dung co. BOX: (tam x, tam y, day z, rong, sau, cao) theo truc Blender (mat truoc -Y); None = theo ti le be rong.
import math, bpy, os
import numpy as np
import thu_rig
from mathutils import Matrix, Vector
KW = {}
BOX = {
    "gr_hat_1": (.06, .02, 1.385, .45, .40, .28), "gr_hat_2": (.02, .02, 1.375, .64, .44, .54), "gr_hat_3": (.02, .0, 1.42, 0.62, .46, 0.56), "gr_hat_4": (.02, .0, 1.42, 0.72, .46, 0.6), "gr_hat_5": (.02, .0, 1.42, 0.6, .46, 0.6), "gr_hat_6": (.02, .0, 1.42, 0.64, .46, 0.54), "gr_hat_7": (.02, .0, 1.42, 0.74, .46, 0.6), "gr_hat_8": (.02, .0, 1.42, 0.78, .46, 0.6),
    "gr_armor_1": (0, -.01, .87, .88, .46, .42), "gr_armor_2": (0, -.01, .80, .78, .46, .52), "gr_armor_3": (0, -.01, .80, 0.9, .48, 0.6), "gr_armor_4": (0, -.01, .80, 0.98, .48, 0.6), "gr_armor_5": (0, -.01, .80, 1.0, .48, 0.58), "gr_armor_6": (0, -.01, .80, 1.0, .48, 0.62), "gr_armor_7": (0, -.01, .80, 1.02, .48, 0.6), "gr_armor_8": (0, -.01, .80, 1.04, .48, 0.62),
    "gr_boots_1": (.04, -.075, -.262, .27, .50, .43), "gr_boots_2": (.04, -.075, -.262, .27, .50, .45), "gr_boots_3": (.04, -.10, -.262, 0.33, .58, .52), "gr_boots_4": (.04, -.10, -.262, 0.34, .58, .52), "gr_boots_5": (.04, -.10, -.262, 0.36, .58, .52), "gr_boots_6": (.04, -.10, -.262, 0.36, .58, .52), "gr_boots_7": (.04, -.10, -.262, 0.34, .58, .52), "gr_boots_8": (.04, -.10, -.262, 0.37, .58, .52),
    "tg_crown": (0, -.14, -.05, 2.9, None, None), "tg_horn": (0, -.2, -1.7, 4.6, None, None), "tg_cuff_stone": (0, -.1, -1.12, 3.3, 3.4, 2.5),
    "shell": (0, -.17, -.69, 1.7, None, None), "tgem": (0, -.15, -1.02, 1.8, None, None), "ch_wood": (0, 0, 0, 1.72, 1.2, 1.35), "shop": (.1, -.1, 0, 2.5, 1.7, 2.3),
}
RING = {"gr_charm_1": .30, "gr_charm_2": .36, "gr_charm_3": .42, "gr_charm_4": .42, "gr_charm_5": .42, "gr_charm_6": .42, "gr_charm_7": .42, "gr_charm_8": .42}  # vong co: phan day vong nam o dau trong chieu cao
HINGE = .62  # nap ruong: phan chieu cao


def verts(ob): return np.array([v.co for v in ob.data.vertices])


def fit(name, C, ob, dim):
    co = verts(ob); lo, hi = co.min(0), co.max(0); c = (lo + hi) / 2; s = hi - lo
    if name in RING:
        q = RING[name]; k = .42 / s[0]; x = (co[:, 0] - c[0]) * k; y = (co[:, 1] - c[1]) * k; zr = (co[:, 2] - lo[2]) / s[2]; t = np.clip((zr - q) / (1 - q), 0, 1); H = s[2] * k
        Y = -.235 + t * .40 + y * (1 - .6 * t); Z = np.where(zr < q, 1.075 + (zr - q) * H, 1.075 + t * .17) - y * .9 * np.minimum(1, t * 4); put(ob, np.stack([x + .02, Y, Z], 1)); return
    if name in thu_rig.T: return thu_rig.rig(name, C, ob)
    if name.startswith("mt_"): return rig(name, C, ob)
    if name not in BOX:
        k = C.get("h", 1.0) / s[2]; put(ob, (co - [c[0], c[1], lo[2]]) * k); return
    cx, cy, z0, w, d, h = BOX[name]; k = w / s[0]; K = np.array([k, (d / s[1]) if d else k, (h / s[2]) if h else k]); P = (co - [c[0], c[1], lo[2]]) * K
    if name.startswith("gr_boots"): a = math.radians(15); P = np.stack([P[:, 0] * math.cos(a) - P[:, 1] * math.sin(a), P[:, 0] * math.sin(a) + P[:, 1] * math.cos(a), P[:, 2]], 1)
    put(ob, P + [cx, cy, z0])
    if name == "ch_wood": lid(ob)


def put(ob, P): ob.data.vertices.foreach_set("co", P.astype(np.float32).ravel()); ob.data.update()


def cut(name, ob):  # ruong: cat roi nap truoc khi trai UV, bit kin hai mat cat
    if name != "ch_wood": return
    co = verts(ob); z = co[:, 2].min() + HINGE * np.ptp(co[:, 2]); import bmesh
    parts = []
    for up in (0, 1):
        bm = bmesh.new(); bm.from_mesh(ob.data); r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, z), plane_no=(0, 0, -1 if up else 1), clear_outer=True); e = [x for x in r["geom_cut"] if isinstance(x, bmesh.types.BMEdge)]; bmesh.ops.holes_fill(bm, edges=e, sides=0); bmesh.ops.triangulate(bm, faces=bm.faces); m = bpy.data.meshes.new("p%d" % up); bm.to_mesh(m); bm.free(); parts.append(m)
    bm = bmesh.new(); L = bm.faces.layers.int.new("lid"); n = 0
    for i, m in enumerate(parts):
        bm.from_mesh(m); bm.faces.ensure_lookup_table()
        for f in bm.faces[n:]: f[L] = i
        n = len(bm.faces)
    bm.to_mesh(ob.data); bm.free()


def paint(name, U, N, col):  # long ruong toi, co anh vang
    if name == "ch_wood":
        m = (np.abs(U[:, 2] - HINGE) < .012) & (np.abs(N[:, 2]) > .5); r = np.maximum(np.abs(U[:, 0] - .5), np.abs(U[:, 1] - .5)) * 2; col[m] = np.where((r[m] < .78)[:, None], np.array([72, 40, 22.]) + np.array([150, 100, 20.]) * np.clip(.8 - r[m], 0, 1)[:, None] ** 1.5, np.array([120, 78, 46.]))
    return col


def lid(ob):  # tach node "lid", goc o ban le phia sau
    import bmesh
    o = ob.copy(); o.data = ob.data.copy(); o.name = "lid"; bpy.context.scene.collection.objects.link(o)
    for x, i in ((ob, 0), (o, 1)):
        bm = bmesh.new(); bm.from_mesh(x.data); L = bm.faces.layers.int["lid"]; bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[L] != i], context="FACES"); bm.to_mesh(x.data); bm.free(); x.data.attributes.remove(x.data.attributes["lid"])
    c = verts(o); p = Vector((0, c[:, 1].max() - .04, c[:, 2].min())); o.data.transform(Matrix.Translation(-p)); o.location = p; o.parent = ob


def rig(name, C, ob):  # thu cuoi: lay xuong, chuyen dong va trong so tu model cu
    old = os.environ["OLD"] + "/" + os.path.basename(C["out"]) + ".glb"; bpy.ops.import_scene.gltf(filepath=old); arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]; src = [o for o in bpy.data.objects if o.type == "MESH" and o is not ob and not o.name.startswith("Ico")][0]
    for o in list(bpy.data.objects):
        if o.name.startswith("Ico"): bpy.data.objects.remove(o)
    arm.data.pose_position = "REST"; bpy.context.view_layer.update(); A = np.array([src.matrix_world @ v.co for v in src.data.vertices]); lo, hi = A.min(0), A.max(0); co = verts(ob); a, b = co.min(0), co.max(0); k = RIGK[name] * (hi[1] - lo[1]) / (b[1] - a[1])
    P = (co - [(a[0] + b[0]) / 2, a[1], a[2]]) * [k * 1.0, k, k] + [0, lo[1] + RIGY[name], lo[2]]; q, r = LEG[name]; h0 = q * np.ptp(P[:, 2]); z = P[:, 2] - lo[2]; P[:, 2] = lo[2] + np.where(z < h0, z * r, z + h0 * (r - 1)); put(ob, P); print("RIG", name, "cu", lo.round(2), hi.round(2), "moi", P.min(0).round(2), P.max(0).round(2), "yen cao", {round(float(y), 1): round(float(P[(np.abs(P[:, 0]) < .12) & (np.abs(P[:, 1] - y) < .06), 2].max()), 2) for y in np.arange(-.4, .7, .1)})
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.context.view_layer.update()
    for g in src.vertex_groups: ob.vertex_groups.new(name=g.name)
    m = ob.modifiers.new("dt", "DATA_TRANSFER"); m.object = src; m.use_vert_data = True; m.data_types_verts = {"VGROUP_WEIGHTS"}; m.vert_mapping = "POLYINTERP_NEAREST"; m.layers_vgroup_select_src = "ALL"; m.layers_vgroup_select_dst = "NAME"; bpy.ops.object.modifier_apply(modifier=m.name)
    bpy.ops.object.mode_set(mode="WEIGHT_PAINT"); bpy.ops.object.vertex_group_smooth(group_select_mode="ALL", factor=.5, repeat=3); bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False); bpy.ops.object.mode_set(mode="OBJECT")
    bpy.data.objects.remove(src); M = ob.matrix_world.copy(); ob.parent = arm; ob.matrix_world = M; am = ob.modifiers.new("a", "ARMATURE"); am.object = arm; arm.data.pose_position = "POSE"


RIGK = {"mt_boar": .90, "mt_rhino": .88, "mt_lizard": .70}
LEG = {"mt_boar": (.27, 1.5), "mt_rhino": (.27, 1.5), "mt_lizard": (.22, 1.35)}  # keo dai chan cho khop xuong
RIGY = {"mt_boar": .04, "mt_rhino": .04, "mt_lizard": .02}


def view(name, k, u, n):  # chia vung cho tung goc ve, tranh hai ban ve cung mot con mat chong len nhau
    st = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1)
    if name == "turtle_leg": f = 1 - st(.26, .46, u[:, 1]); t = st(.93, .97, n[:, 2]); return {"front": f + 1e-4, "top": t + 1e-6}.get(k, 1 - f + 1e-4)
    if name != "turtle_head": return np.ones(len(u))
    f = 1 - st(.30, .34, u[:, 1]); t = st(.45, .52, u[:, 1]) * st(.45, .60, n[:, 2])
    return {"front": f + 1e-4, "top": (1 - f) * t + 1e-6, "back": st(.55, .65, u[:, 1]) + 1e-6}.get(k, (1 - f) * (1 - t) + 1e-5)

def uv(name, k, x, v):  # mat truoc cua dau: hai ben ma keo dai vay ma, khong lay ngoc va dai buoc o mep
    if name != "turtle_head" or k != "front": return x
    m = .34 + .16 * np.clip((.29 - v) / .05, 0, 1); return np.clip(x, .5 - m, .5 + m)
