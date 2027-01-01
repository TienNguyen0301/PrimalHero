"""Bake ảnh chuỗi bằng mô phỏng khí Mantaflow của Blender, vẽ bằng Cycles. Ảnh tự tạo, không dính bản quyền.
Dùng: blender -b --factory-startup -P bake_blender.py -- <bui|no|lua> <thư mục ra> [độ phân giải lưới]
Ra từng khung PNG nền trong; gom thành tấm bằng gom_tam.py."""
import bpy, sys, os, math
a = sys.argv[sys.argv.index('--') + 1:]; loai, ra = a[0], a[1]; luoi = int(a[2]) if len(a) > 2 else 64
os.makedirs(ra, exist_ok=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene; khung = {'bui': 36, 'no': 40, 'lua': 90}[loai]; sc.frame_start = 1; sc.frame_end = khung; sc.render.fps = 24

def them(op, **k): op(**k); return bpy.context.object
def nguon(loc, r, sx, v, kieu, het, nhiet=1.0, dac=1.0, nhien=1.0):
    o = them(bpy.ops.mesh.primitive_ico_sphere_add, subdivisions=3, radius=r, location=loc); o.scale = sx; o.hide_render = True
    t = bpy.data.textures.new('n', 'CLOUDS'); t.noise_scale = .22; dm = o.modifiers.new('d', 'DISPLACE'); dm.texture = t; dm.strength = r * .9; dm.texture_coords = 'GLOBAL'
    f = o.modifiers.new('f', 'FLUID'); f.fluid_type = 'FLOW'; s = f.flow_settings; s.flow_type = kieu; s.flow_behavior = 'INFLOW'; s.temperature = nhiet; s.density = dac; s.fuel_amount = nhien
    s.use_initial_velocity = True; s.velocity_coord = v; s.surface_distance = .5; s.use_inflow = True; s.keyframe_insert('use_inflow', frame=1)
    if het: s.use_inflow = False; s.keyframe_insert('use_inflow', frame=het)
    return o
if loai == 'bui':  # đất bị nện: bụi phụt ra quanh rồi cuộn lên
    for i in range(7):
        g = i * 2 * math.pi / 7 + .3 * math.sin(i * 5.); k = 1 + .35 * math.sin(i * 3.7); nguon((math.cos(g) * .35, math.sin(g) * .35, .22), .22, (1, 1, .8), (math.cos(g) * 4.2 * k, math.sin(g) * 3.4 * k, 1.9 * k), 'SMOKE', 5, .2, 1.6)
elif loai == 'no':
    nguon((0, 0, .9), .42, (1, 1, 1), (0, 0, 1.0), 'BOTH', 5, 2.2, 1.2, 1.9)
    for i in range(5): g = i * 1.2566; nguon((math.cos(g) * .3, math.sin(g) * .3, .9 + .2 * math.sin(i * 4.)), .2, (1, 1, 1), (math.cos(g) * 4, math.sin(g) * 4, 1.5 + 2 * math.sin(i * 2.3)), 'BOTH', 4, 2.0, 1.0, 1.6)
else: nguon((0, 0, .2), .42, (1, 1, .35), (0, 0, .7), 'FIRE', 0, 1.6, .2, 1.2)
# miền dựng sau cùng: dựng trước thì mỗi lần thêm nguồn Blender lại chạy thử mô phỏng khi bộ đệm chưa có
mien = them(bpy.ops.mesh.primitive_cube_add, size=1, location=(0, 0, {'bui': 1.0, 'no': 1.6, 'lua': 1.9}[loai]))
mien.scale = {'bui': (4.4, 4.4, 2.0), 'no': (3.6, 3.6, 3.6), 'lua': (2.2, 2.2, 4.0)}[loai]; bpy.ops.object.transform_apply(scale=True)
m = mien.modifiers.new('f', 'FLUID'); m.fluid_type = 'DOMAIN'; d = m.domain_settings
d.domain_type = 'GAS'; d.resolution_max = luoi; d.cache_directory = os.path.join(ra, 'cache'); d.cache_type = 'ALL'; d.cache_frame_start = 1; d.cache_frame_end = khung
d.use_adaptive_domain = False; d.use_noise = luoi >= 80; d.noise_scale = 2; d.noise_strength = 1.2; d.vorticity = {'bui': .25, 'no': .35, 'lua': .12}[loai]
d.alpha = {'bui': .05, 'no': .6, 'lua': 1.0}[loai]; d.beta = {'bui': .1, 'no': 1.6, 'lua': 2.2}[loai]
d.use_dissolve_smoke = True; d.dissolve_speed = {'bui': 26, 'no': 30, 'lua': 12}[loai]; d.use_dissolve_smoke_log = True
d.burning_rate = {'bui': .75, 'no': 1.1, 'lua': 1.3}[loai]; d.flame_smoke = {'bui': 1, 'no': 1.6, 'lua': .15}[loai]; d.flame_vorticity = .6; d.flame_max_temp = 2.6; d.flame_ignition = 1.3
d.use_collision_border_bottom = loai != 'lua'
bpy.context.view_layer.objects.active = mien
with bpy.context.temp_override(active_object=mien, object=mien): bpy.ops.fluid.bake_all()

mat = bpy.data.materials.new('v'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); out = nt.nodes.new('ShaderNodeOutputMaterial'); pv = nt.nodes.new('ShaderNodeVolumePrincipled'); nt.links.new(pv.outputs[0], out.inputs['Volume'])
pv.inputs['Color'].default_value = (.82, .82, .82, 1) if loai == 'bui' else (.16, .13, .12, 1); pv.inputs['Density'].default_value = {'bui': 11.0, 'no': 9.0, 'lua': .6}[loai]; pv.inputs['Anisotropy'].default_value = .25
if loai != 'bui':
    at = nt.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'flame'; cr = nt.nodes.new('ShaderNodeValToRGB'); e = cr.color_ramp.elements; e[0].position = .0; e[0].color = (.25, .01, .0, 1); e[1].position = 1.; e[1].color = (1, .78, .30, 1); q = cr.color_ramp.elements.new(.35); q.color = (1, .12, .01, 1); q = cr.color_ramp.elements.new(.7); q.color = (1, .36, .04, 1)
    nh = nt.nodes.new('ShaderNodeMath'); nh.operation = 'MULTIPLY'; nh.inputs[1].default_value = {'no': 9., 'lua': 9.}[loai]; nt.links.new(at.outputs['Fac'], cr.inputs[0]); nt.links.new(at.outputs['Fac'], nh.inputs[0]); nt.links.new(nh.outputs[0], pv.inputs['Emission Strength']); nt.links.new(cr.outputs[0], pv.inputs['Emission Color'])
mien.data.materials.append(mat)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'; goc = math.radians({'bui': 38, 'no': 30, 'lua': 12}[loai]); tam = {'bui': .75, 'no': 1.5, 'lua': 1.75}[loai]
cam.data.ortho_scale = {'bui': 3.1, 'no': 3.9, 'lua': 3.9}[loai]; cam.location = (0, -12 * math.cos(goc), tam + 12 * math.sin(goc)); cam.rotation_euler = (math.pi / 2 - goc, 0, 0)
den = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(den); den.data.energy = 5.5; den.data.angle = .2; den.rotation_euler = (math.radians(38), math.radians(-32), 0)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.55, .6, .72, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .55
r = sc.render; r.engine = 'CYCLES'; sc.cycles.samples = 14; sc.cycles.use_denoising = True; sc.cycles.volume_bounces = 2; sc.cycles.max_bounces = 3; sc.cycles.volume_step_rate = 2; r.film_transparent = True; r.resolution_x = r.resolution_y = 160; r.threads_mode = 'FIXED'; r.threads = 2; r.image_settings.color_mode = 'RGBA'; sc.view_settings.view_transform = 'Standard'
dau, n = {'bui': (2, 25), 'no': (2, 25), 'lua': (42, 32)}[loai]  # chỉ vẽ đúng số khung cần: bụi, nổ dày ở đầu; lửa đều nhau
for i in range(n):
    u = i / (n - 1.); sc.frame_set(int(round(dau + (khung - dau) * (u if loai == 'lua' else u ** 1.35)))); r.filepath = os.path.join(ra, 'k_%03d.png' % i); bpy.ops.render.render(write_still=True)
print('XONG', loai, n)
