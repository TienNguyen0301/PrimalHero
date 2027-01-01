"""Mô phỏng khí (Mantaflow) cho ảnh chuỗi VFX. blender -b --factory-startup -P mo_phong.py -- <tên> <thư mục cache> <lưới> [noise 0|1]
Tên: no_a (cầu lửa bung tròn) · no_b (nổ hất lên khỏi đất) · bui_a (vành bụi sát đất) · bui_b (bụi phụt một hướng) · lua (ngọn lửa cháy đều) · khoi (một cụm khói bốc)
Lưu scene.blend cạnh cache để ve_khung.py vẽ nhiều kiểu mà không phải mô phỏng lại."""
import bpy, sys, os, math, random
a = sys.argv[sys.argv.index('--') + 1:]; ten, ra, luoi = a[0], os.path.abspath(a[1]), int(a[2]); noise = len(a) > 3 and a[3] == '1'
os.makedirs(ra, exist_ok=True); random.seed(7)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene; sc.render.fps = 24
CAU = {  # kích thước miền, tâm z, số khung, lực nổi của khói, của nhiệt, xoáy, tan (khung)
    'no_a': ((5.2, 5.2, 4.6), 2.3, 40, .12, 1.3, .30, 90), 'no_b': ((4.6, 4.6, 5.4), 2.7, 40, .1, 1.1, .28, 90),
    'bui_a': ((6.4, 6.4, 2.0), 1.0, 34, .0, .35, .30, 80), 'bui_b': ((6.0, 4.4, 2.8), 1.4, 34, .0, .4, .30, 80),
    'lua': ((2.0, 2.0, 3.6), 1.8, 110, .6, 3.0, .22, 8), 'khoi': ((2.6, 2.6, 4.2), 2.1, 60, .15, 1.1, .12, 46)}[ten]
kt, tam, n, al, be, xo, tan = CAU; sc.frame_start = 1; sc.frame_end = n

def nguon(loc, r, sc3=(1, 1, 1), v=(0, 0, 0), phap=0., loai='SMOKE', tu=1, den=5, nhiet=1., dac=1., nhien=1., rung=.8):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=r, location=loc); o = bpy.context.object; o.scale = sc3; o.hide_render = True
    t = bpy.data.textures.new('n', 'CLOUDS'); t.noise_scale = r * .9; t.noise_depth = 2; dm = o.modifiers.new('d', 'DISPLACE'); dm.texture = t; dm.strength = r * rung; dm.texture_coords = 'GLOBAL'
    f = o.modifiers.new('f', 'FLUID'); f.fluid_type = 'FLOW'; s = f.flow_settings; s.flow_type = loai; s.flow_behavior = 'INFLOW'; s.temperature = nhiet; s.density = dac; s.fuel_amount = nhien; s.surface_distance = .6; s.subframes = 2
    s.use_initial_velocity = True; s.velocity_coord = v; s.velocity_normal = phap
    if tu > 1: s.use_inflow = False; s.keyframe_insert('use_inflow', frame=1); s.use_inflow = True; s.keyframe_insert('use_inflow', frame=tu)
    else: s.use_inflow = True; s.keyframe_insert('use_inflow', frame=1)
    if den: s.use_inflow = False; s.keyframe_insert('use_inflow', frame=den)
    for fc in o.animation_data.action.fcurves:
        for k in fc.keyframe_points: k.interpolation = 'CONSTANT'
    return o
R = random.uniform
if ten == 'no_a':
    nguon((0, 0, .75), .50, v=(0, 0, 2.5), phap=5., loai='BOTH', den=5, nhiet=1.6, dac=1.3, nhien=1.7)
    for i in range(15): g = i * 2.4 + R(-.3, .3); e = R(.15, 1.1); k = R(6., 10.5); nguon((math.cos(g) * .4, math.sin(g) * .4, .7 + .4 * math.sin(e)), R(.16, .27), v=(math.cos(g) * math.cos(e) * k, math.sin(g) * math.cos(e) * k, math.sin(e) * k), loai='BOTH' if i % 3 else 'SMOKE', den=random.choice([4, 5, 6]), nhiet=1.5 if i % 3 else .5, dac=1.3 if i % 3 else 1.8, nhien=R(.7, 2.6))
elif ten == 'no_b':
    nguon((0, 0, .45), .48, (1.1, 1.1, .8), v=(0, 0, 9.), phap=3., loai='BOTH', den=6, nhiet=1.5, dac=1.3, nhien=1.8)
    for i in range(11): g = i * .571 + R(-.2, .2); k = R(7., 12.); nguon((math.cos(g) * .3, math.sin(g) * .3, .5), R(.14, .24), v=(math.cos(g) * k * .5, math.sin(g) * k * .5, k), loai='BOTH' if i % 3 else 'SMOKE', den=random.choice([4, 5, 6]), nhiet=1.4 if i % 3 else .5, dac=1.2 if i % 3 else 1.8, nhien=R(.7, 2.6))
    for i in range(12): g = i * .5236 + R(-.15, .15); k = R(5., 8.); nguon((math.cos(g) * .5, math.sin(g) * .5, .2), R(.13, .2), (1, 1, .7), v=(math.cos(g) * k, math.sin(g) * k, 1.), den=5, nhiet=.2, dac=1.3)
elif ten == 'bui_a':
    for i in range(34): g = i * .1848 + R(-.1, .1); k = R(8., 15.); nguon((math.cos(g) * .55, math.sin(g) * .55, .2), R(.10, .23), (1, 1, .8), rung=1.3, v=(math.cos(g) * k, math.sin(g) * k, R(.5, 3.0)), den=random.choice([4, 5, 6]), nhiet=R(.1, .5), dac=R(.9, 1.6))
    nguon((0, 0, .3), .36, (1, 1, .7), v=(0, 0, 3.2), phap=1.5, den=5, nhiet=.5, dac=1.2)
elif ten == 'bui_b':
    for i in range(24): g = R(-.8, .8); k = R(4.5, 11.); nguon((-1.6 + R(0, .3), math.sin(g) * .35, .22), R(.09, .24), (1, 1, .8), rung=1.3, v=(math.cos(g) * k, math.sin(g) * k, R(.8, 4.5)), den=random.choice([4, 5, 6]), nhiet=R(.1, .5), dac=R(.9, 1.6))
    for i in range(6): g = math.pi + R(-1.3, 1.3); k = R(1.5, 3.5); nguon((-1.7, math.sin(g) * .3, .2), R(.12, .18), (1, 1, .7), v=(math.cos(g) * k, math.sin(g) * k, 1.2), den=4, nhiet=.2, dac=1.)
elif ten == 'lua':
    for i in range(6): g = i * 1.0472; nguon((math.cos(g) * .26, math.sin(g) * .26, .12), R(.10, .17), (1, 1, .5), v=(-math.cos(g) * .6, -math.sin(g) * .6, 1.6), loai='FIRE', den=0, nhiet=R(1.2, 2.2), nhien=R(.6, 1.5), rung=1.8)
    nguon((0, 0, .14), .20, (1, 1, .5), v=(0, 0, 2.2), loai='FIRE', den=0, nhiet=1.8, nhien=1.3, rung=1.4)
else: nguon((0, 0, .35), .30, v=(.1, 0, 1.2), phap=.4, den=9, nhiet=1., dac=.8)
if ten == 'lua':  # nguồn cháy không đều: hoạ tiết bề mặt trượt theo thời gian nên lưỡi lửa luôn đổi chỗ
    for o in bpy.data.objects:
        e = bpy.data.objects.new('e', None); sc.collection.objects.link(e); dm = o.modifiers['d']; dm.texture_coords = 'OBJECT'; dm.texture_coords_object = e
        e.location = (R(0, 5), R(0, 5), 0); e.keyframe_insert('location', frame=1); e.location = (R(0, 5), R(0, 5), 14); e.keyframe_insert('location', frame=n)
        for fc in e.animation_data.action.fcurves:
            for k in fc.keyframe_points: k.interpolation = 'LINEAR'
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, tam)); mien = bpy.context.object; mien.name = 'mien'; mien.scale = kt; bpy.ops.object.transform_apply(scale=True)
m = mien.modifiers.new('f', 'FLUID'); m.fluid_type = 'DOMAIN'; d = m.domain_settings
d.domain_type = 'GAS'; d.resolution_max = luoi; d.cache_directory = os.path.join(ra, 'cache'); d.cache_type = 'ALL'; d.cache_frame_start = 1; d.cache_frame_end = n; d.use_adaptive_domain = False
d.alpha = al; d.beta = be; d.vorticity = xo; d.use_dissolve_smoke = True; d.dissolve_speed = tan; d.use_dissolve_smoke_log = True; d.cfl_condition = 4; d.timesteps_max = 2
d.burning_rate = {'lua': .75}.get(ten, .34); d.flame_smoke = 0.1 if ten == 'lua' else 1.1; d.flame_vorticity = .35; d.flame_max_temp = 2.4; d.flame_ignition = 1.2; d.flame_smoke_color = (.3, .3, .3)
for c in ('front', 'back', 'left', 'right', 'top'): setattr(d, 'use_collision_border_' + c, False)
d.use_collision_border_bottom = ten not in ('lua', 'khoi'); d.use_noise = noise
if noise: d.noise_scale = 2; d.noise_strength = 1.1; d.noise_pos_scale = 2.2; d.noise_time_anim = .12
bpy.context.view_layer.objects.active = mien; bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ra, 'scene.blend')); bpy.ops.fluid.bake_all(); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ra, 'scene.blend')); print('XONG_MO_PHONG', ten)
