# Vat the V3 co xuong (pet, boss, Linh Hat): ke thua Prop, moi khoi gan vao xuong dang chon, clip khai bao bang moc goc.
# Dung:  p = Creature("pet_x"); p.bone("Hips", "", dau, duoi) ...; p.on("Head"); p.rock(...); p.clip("Idle", 2.0, {...}); return p
#   p.on("A")            : khoi sau do theo cung 1 xuong
#   p.on("A", "B", ...)  : tron muot giua cac xuong theo khoang cach (than, duoi, co)
#   p.clip(ten, giay, {xuong: [(t 0..1, (rx, ry, rz) do[, (dx, dy, dz) met[, ti_le]])]}, loop=True)
#       goc quanh truc THE GIOI (X phai, Y ra sau, Z len; mat truoc la -Y), thu tu XYZ; rx > 0 = nga ra truoc xuong duoi voi vat huong -Y
#   p.pose = (ten_clip, t) truoc khi goi shots de chup tu the; prop_build co --poses=Idle:0.5,Run:0.25
import bpy, math
import numpy as np
from mathutils import Vector, Quaternion, Euler
from prop_lib import Prop

FPS = 30


class Creature(Prop):
    def __init__(self, name, tex=1024, **kw):
        super().__init__(name, tex, **kw)
        self.bones, self.clips, self.cur, self.wg = [], {}, ("Root",), []

    def bone(self, name, parent, head, tail, deform=True):
        self.bones.append((name, parent, Vector(head), Vector(tail), deform))

    def on(self, *names):
        self.cur = names

    def put(self, bm, *a, **k):
        n = len(self.V)
        super().put(bm, *a, **k)
        self.wg.append((n, len(self.V), self.cur))

    def clip(self, name, sec, keys, loop=True):
        self.clips[name] = (sec, keys, loop)

    def hook(self, ob):
        seg = {b[0]: (np.array(b[2]), np.array(b[3])) for b in self.bones}
        for _, _, c in self.wg:
            for n in c:
                assert n in seg, "chua khai bao xuong " + n
        G = {n: ob.vertex_groups.new(name=n) for n in seg}
        P = np.array([tuple(v) for v in self.V])
        for a, b, c in self.wg:
            if len(c) == 1:
                G[c[0]].add(list(range(a, b)), 1.0, "REPLACE")
                continue
            D = []
            for n in c:
                h, t = seg[n]
                d = t - h
                k = np.clip(((P[a:b] - h) @ d) / (d @ d + 1e-9), 0, 1)
                D.append(np.linalg.norm(P[a:b] - (h + k[:, None] * d), axis=1))
            W = 1 / (np.array(D) + 1e-3) ** 4
            if getattr(self, "wfix", None):  # con vat tu han che vung keo cua 1 xuong
                W *= np.array([[self.wfix(n, q) for q in P[a:b]] for n in c]) + 1e-9
            W /= W.sum(0); W[W < .05] = 0; W /= W.sum(0)
            for n, row in zip(c, W):
                for i, w in enumerate(row):
                    if w > 0:
                        G[n].add([a + i], float(w), "REPLACE")

    def done(self):
        arm = bpy.data.armatures.new(self.name + "_rig")
        rig = bpy.data.objects.new("Armature", arm)
        bpy.context.scene.collection.objects.link(rig)
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.mode_set(mode="EDIT")
        for n, p, h, t, d in self.bones:
            b = arm.edit_bones.new(n)
            b.head, b.tail, b.use_deform = h, t, d
            if p:
                b.parent = arm.edit_bones[p]
        bpy.ops.object.mode_set(mode="OBJECT")
        self.ob.parent = rig
        self.ob.modifiers.new("rig", "ARMATURE").object = rig
        self.rig = rig
        rig.animation_data_create()
        rest = {b.name: b.matrix_local.to_quaternion() for b in arm.bones}
        for n, (sec, keys, loop) in self.clips.items():
            act = bpy.data.actions.new(n)
            rig.animation_data.action = act
            N = max(2, round(sec * FPS))
            for bn, K in keys.items():
                pb = rig.pose.bones[bn]
                pb.rotation_mode = "QUATERNION"
                K = [(k[0], k[1], k[2] if len(k) > 2 else (0, 0, 0), k[3] if len(k) > 3 else 1) for k in K]
                q0 = None
                for f in range(N + 1):
                    r, l, s = self._at(K, f / N, loop)
                    R = rest[bn]
                    q = R.inverted() @ Euler([math.radians(v) for v in r], "XYZ").to_quaternion() @ R
                    if q0 and q.dot(q0) < 0:
                        q = -q
                    q0 = q
                    pb.rotation_quaternion = q
                    pb.location = R.inverted() @ Vector(l)
                    pb.scale = (s, s, s)
                    pb.keyframe_insert("rotation_quaternion", frame=f)
                    if any(any(k[2]) for k in K):
                        pb.keyframe_insert("location", frame=f)
                    if any(k[3] != 1 for k in K):
                        pb.keyframe_insert("scale", frame=f)
            tr = rig.animation_data.nla_tracks.new()
            tr.name = n
            tr.strips.new(n, 0, act)
            tr.mute = True
            self._reset()
        rig.animation_data.action = None

    @staticmethod
    def _at(K, t, loop):
        # noi suy em (cosin) giua 2 moc; loop: moc cuoi noi ve moc dau
        T = [k[0] for k in K]
        if loop and T[-1] < 1:
            K = K + [(1.0, *K[0][1:])]
            T = T + [1.0]
        if t <= T[0]:
            return K[0][1:]
        for a, b in zip(K, K[1:]):
            if t <= b[0]:
                u = (t - a[0]) / (b[0] - a[0] + 1e-9)
                u = u * u * (3 - 2 * u)
                m = lambda p, q: tuple(x + (y - x) * u for x, y in zip(p, q))
                return m(a[1], b[1]), m(a[2], b[2]), a[3] + (b[3] - a[3]) * u
        return K[-1][1:]

    def _reset(self):
        for b in self.rig.pose.bones:
            b.rotation_quaternion = (1, 0, 0, 0); b.location = (0, 0, 0); b.scale = (1, 1, 1)

    def set_pose(self, clip, t):
        self._reset()
        self.rig.animation_data.action = bpy.data.actions[clip] if clip else None
        bpy.context.scene.frame_set(round(self.clips[clip][0] * FPS * t) if clip else 0)

    def shots(self, out, res=260, poses=""):
        super().shots(out, res)
        cam = bpy.context.scene.camera
        import os
        cam.data.ortho_scale *= 1.25
        for q in [q for q in poses.split(",") if q]:
            c, t = q.split(":")
            self.set_pose(c, float(t))
            bpy.context.scene.render.filepath = os.path.join(out, "%s__pose_%s_%s.png" % (self.name, c, t))
            bpy.ops.render.render(write_still=True)
        self.set_pose(None, 0)

    def export(self, path):
        import os
        for a in [a.name for a in self.me.attributes if a.name.startswith("d_") or a.name in ("col", "glow", "node", "flat")]:
            self.me.attributes.remove(self.me.attributes[a])
        self.set_pose(None, 0)
        bpy.context.scene.render.fps = FPS  # khong dat thi Blender xuat 24 fps: clip cham 1,25 lan
        for o in bpy.context.scene.objects:
            o.select_set(o in (self.ob, self.rig))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_image_format="JPEG", export_image_quality=90, export_animation_mode="NLA_TRACKS",
            export_force_sampling=True, export_optimize_animation_size=True, export_def_bones=False, export_attributes=False, export_vertex_color="NONE")
        print("GLB %s %d KB" % (os.path.basename(path), os.path.getsize(path) // 1024))
