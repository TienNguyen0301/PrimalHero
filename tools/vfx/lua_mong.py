"""Ngọn lửa trong miền MỎNG (rộng x dày x cao) để dồn ô lưới vào mặt nhìn thấy. blender -b --factory-startup -P lua_mong.py -- <ra> <lưới theo chiều cao> <kịch bản a|b|c> [số khung]
Ghi lưới lửa từng khung ra <ra>/g_###.npz; chieu_lua.py chiếu thành ảnh bằng numpy (lửa chỉ phát sáng nên không cần Cycles)."""
import bpy, sys, os, math, random, numpy as np
a = sys.argv[sys.argv.index('--') + 1:]; ra, luoi, kb = os.path.abspath(a[0]), int(a[1]), a[2]; n = int(a[3]) if len(a) > 3 else 100
os.makedirs(ra, exist_ok=True); random.seed(11); R = random.uniform
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene; sc.render.fps = 24; sc.frame_start = 1; sc.frame_end = n; W, D, H = (1.7, .46, 2.8) if kb != 'khoi' else (2.0, .5, 3.8)
#          nổi nhiệt, xoáy, xoáy lửa, cháy nhanh, rối, nguồn: (x, rộng, nhiên liệu, vận tốc lên, vận tốc ngang)
KB = {'khoi': (1.15, .05, .0, .5, 4.0, [(-.08, .13, 1.0, .9, .1), (.10, .11, .8, .7, -.1)]),
      'a': (4.0, .04, .08, .55, 2.5, [(-.30, .11, 1.0, 1.2, .5), (-.06, .15, 1.6, 1.8, .1), (.20, .13, 1.3, 1.5, -.3), (.36, .08, .7, 1.0, -.6)]),
      'b': (6.0, .0, .0, .42, 5.0, [(-.34, .09, .9, .8, .7), (-.14, .11, 1.5, 1.2, .3), (.06, .13, 1.9, 1.4, 0.), (.26, .10, 1.2, 1.0, -.4), (.40, .07, .7, .6, -.8)]),
      'c': (5.0, .08, .25, .48, 8.0, [(-.32, .12, 1.2, .6, .6), (.02, .17, 1.9, .8, .0), (.32, .11, 1.1, .6, -.6)])}[kb]
be, xo, xl, chay, roi, ng = KB
for i, (x, r, nl, vz, vx) in enumerate(ng):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=r, location=(x, R(-.05, .05), .10)); o = bpy.context.object; o.scale = (1, .9, .55); t = bpy.data.textures.new('n', 'CLOUDS'); t.noise_scale = r * 1.3; dm = o.modifiers.new('d', 'DISPLACE'); dm.texture = t; dm.strength = r * .9; dm.texture_coords = 'OBJECT'
    e = bpy.data.objects.new('e', None); sc.collection.objects.link(e); dm.texture_coords_object = e; e.location = (R(0, 5), R(0, 5), 0); e.keyframe_insert('location', frame=1); e.location = (R(0, 5), R(0, 5), 9); e.keyframe_insert('location', frame=n)
    f = o.modifiers.new('f', 'FLUID'); f.fluid_type = 'FLOW'; s = f.flow_settings; s.flow_type = 'SMOKE' if kb == 'khoi' else 'FIRE'; s.density = .9; s.flow_behavior = 'INFLOW'; s.surface_distance = .5; s.subframes = 2; s.use_initial_velocity = True; s.velocity_coord = (vx, 0, vz); s.temperature = 1.6
    fr = 1; ph = R(0, 8); nhip = R(8.5, 11.5)  # mỗi nguồn đập một nhịp riêng khoảng 2-3 lần/giây: ngọn lửa mới có lúc vọt lúc tụt, mảng lửa mới đứt rời
    while fr <= n: k = .5 + .5 * math.sin(6.2832 * (fr + ph) / nhip); s.fuel_amount = nl * (.55 + .6 * k); s.density = .35 + .75 * k; s.keyframe_insert('density', frame=fr); s.keyframe_insert('fuel_amount', frame=fr); fr += 2
    for ob in (o, e):
        for fc in ob.animation_data.action.fcurves if ob.animation_data else []:
            for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
bpy.ops.object.effector_add(type='TURBULENCE', location=(0, 0, 1.2)); q = bpy.context.object; q.field.strength = roi * .8; q.field.size = .55; q.field.flow = .0; q.field.noise = .0; q.keyframe_insert('location', frame=1); q.location = (.0, 2.5, 5.0); q.keyframe_insert('location', frame=n)
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, H / 2)); m = bpy.context.object; m.scale = (W, D, H); bpy.ops.object.transform_apply(scale=True); md = m.modifiers.new('f', 'FLUID'); md.fluid_type = 'DOMAIN'; d = md.domain_settings
d.domain_type = 'GAS'; d.resolution_max = luoi; d.cache_directory = os.path.join(ra, 'cache'); d.cache_type = 'ALL'; d.cache_frame_end = n; d.use_adaptive_domain = False; d.alpha = .0; d.beta = be; d.vorticity = xo; d.use_dissolve_smoke = True; d.dissolve_speed = 70 if kb == 'khoi' else 6
d.cfl_condition = 3; d.timesteps_max = 3; d.burning_rate = chay; d.flame_smoke = .05; d.flame_vorticity = xl; d.flame_max_temp = 2.6; d.flame_ignition = 1.3
for c in ('front', 'back', 'left', 'right', 'top', 'bottom'): setattr(d, 'use_collision_border_' + c, False)
bpy.context.view_layer.objects.active = m; bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ra, 'scene.blend')); bpy.ops.fluid.bake_all()
for f in range(1, n + 1):
    sc.frame_set(f); e = m.evaluated_get(bpy.context.evaluated_depsgraph_get()).modifiers['f'].domain_settings; r = tuple(e.domain_resolution); np.savez_compressed(os.path.join(ra, 'g_%03d.npz' % f), f=np.array(e.density_grid if kb == 'khoi' else e.flame_grid, np.float32).reshape(r[::-1]).astype(np.float16))
print('XONG_LUA', kb, r)
