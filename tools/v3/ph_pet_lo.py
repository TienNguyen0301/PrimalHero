# (chinh tu pet_lo.py cho Primal Hero) Ban nhe cua thu cung cho trong tran (~6k tam giac, anh 512): cung xuong + clip, chi giam luoi. Ban net giu cho sanh / man thu cung.
# blender -b -P tools/v3/pet_lo.py -- <id> [so_tam_giac]
import bpy, sys, os
a = sys.argv[sys.argv.index("--") + 1:]
pid = a[0]; want = int(a[1]) if len(a) > 1 else 6500
R = os.path.dirname(os.path.abspath(__file__)); D = os.path.join(R, "_hd")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(D, pid + ".glb"))
ms = [o for o in bpy.data.objects if o.type == "MESH" and any(m.type == "ARMATURE" for m in o.modifiers)]
for o in [o for o in bpy.data.objects if o.type == "MESH" and o not in ms and o.name.startswith("Icosphere")]:
    bpy.data.objects.remove(o)
tris = sum(len(p.vertices) - 2 for o in ms for p in o.data.polygons)
for o in ms:
    bpy.context.view_layer.objects.active = o
    # han dinh trung vi tri (glTF tach dinh o duong noi UV) roi moi giam, khong thi ho duong noi
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=1e-5); bpy.ops.object.mode_set(mode="OBJECT")
    m = o.modifiers.new("lo", "DECIMATE"); m.ratio = min(1.0, want / tris)
    o.modifiers.move(len(o.modifiers) - 1, 0)
    bpy.ops.object.modifier_apply(modifier="lo")
    for p in o.data.polygons: p.use_smooth = True
for im in bpy.data.images:
    if im.size[0] > 512: im.scale(512, 512)
REN = {"Idle": "idle", "Run": "run", "Collect": "pickup", "React": "happy"}
for ac in list(bpy.data.actions):
    k = ac.name.split("_")[0]
    if k in REN: ac.name = REN[k]
    else: bpy.data.actions.remove(ac)
for o in bpy.data.objects:
    if o.animation_data:
        for t in list(o.animation_data.nla_tracks): o.animation_data.nla_tracks.remove(t)
out = os.path.join(R, "../../game/assets/models/creatures", pid + ".glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_image_format="JPEG", export_jpeg_quality=88, export_animations=True, export_animation_mode="ACTIONS", export_skins=True, export_yup=True)
print("PETLO", pid, tris, "->", sum(len(p.vertices) - 2 for o in ms for p in o.data.polygons), "clip", len(bpy.data.actions), os.path.getsize(out) // 1024, "KB")
