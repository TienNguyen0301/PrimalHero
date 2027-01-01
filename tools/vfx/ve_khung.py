"""Vẽ khung từ cảnh đã mô phỏng. blender -b <cache>/scene.blend -P ve_khung.py -- <ten> <kiểu> <thư mục ra> <cỡ px> <mẫu> <khung: a-b:số  hoặc  danh sách a,b,c> [góc cúi]
Kiểu: mem (bán thực) · dam (khối dày, tương phản mạnh). Máy quay trực giao cúi đúng góc game, nắng đúng hướng đèn trong game."""
import bpy, sys, os, math
a = sys.argv[sys.argv.index('--') + 1:]; ten, kieu, ra, co, mau, ks = a[0], a[1], os.path.abspath(a[2]), int(a[3]), int(a[4]), a[5]; cui = math.radians(float(a[6]) if len(a) > 6 else {'lua': 30, 'khoi': 40}.get(ten, 50))
os.makedirs(ra, exist_ok=True); sc = bpy.context.scene; mien = bpy.data.objects['mien']; d = mien.modifiers['f'].domain_settings; d.cache_directory = os.path.join(os.path.dirname(bpy.data.filepath), 'cache')
mat = bpy.data.materials.new('v'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear(); N = nt.nodes.new; L = nt.links.new
out = N('ShaderNodeOutputMaterial'); pv = N('ShaderNodeVolumePrincipled'); L(pv.outputs[0], out.inputs['Volume']); pv.inputs['Density Attribute'].default_value = ''; pv.inputs['Temperature Attribute'].default_value = ''
def at(n): q = N('ShaderNodeAttribute'); q.attribute_name = n; return q.outputs['Fac']
def doi(vao, a0, a1, b0, b1, kieu='SMOOTHSTEP'): q = N('ShaderNodeMapRange'); q.interpolation_type = kieu; [q.inputs[i].__setattr__('default_value', v) for i, v in zip((1, 2, 3, 4), (a0, a1, b0, b1))]; L(vao, q.inputs[0]); return q.outputs[0]
def dai(vao, ds):
    q = N('ShaderNodeValToRGB'); e = q.color_ramp.elements; e[0].position, e[0].color = ds[0][0], (*ds[0][1], 1); e[1].position, e[1].color = ds[-1][0], (*ds[-1][1], 1)
    for p, c in ds[1:-1]: x = e.new(p); x.color = (*c, 1)
    L(vao, q.inputs[0]); return q.outputs[0]
bui = ten.startswith('bui'); no = ten.startswith('no'); dam = kieu == 'dam'
if ten == 'lua': pv.inputs['Density'].default_value = 0.; md = None
else: dac = {True: 26., False: 10.}[dam] * (.35 if ten == 'khoi' else 1.); md = doi(at('density'), .03, .4, 0., dac); L(md, pv.inputs['Density']); md = md.node
pv.inputs['Color'].default_value = (*([.86] * 3 if bui or ten == 'khoi' else [.72] * 3), 1); pv.inputs['Anisotropy'].default_value = .1
# Vẽ tách kênh: ĐỎ = nắng chính, LỤC = nhiệt của lửa (kể cả phần hắt lên khói), LAM = sáng trời và viền. Phối màu ở to_mau.py, khỏi vẽ lại.
if no or ten == 'lua':
    fl = at('flame'); pv.inputs['Emission Color'].default_value = (0, 1, 0, 1)
    L(doi(fl, .02 if ten == 'lua' else .16, 1., 0., {'lua': 5.}.get(ten, 20. if dam else 13.), 'LINEAR' if ten == 'lua' else 'SMOOTHSTEP'), pv.inputs['Emission Strength'])
mien.data.materials.clear(); mien.data.materials.append(mat)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'
tam, rong = {'no_a': (1.55, 5.6), 'no_b': (1.9, 5.6), 'bui_a': (.35, 6.4), 'bui_b': (.5, 5.2), 'lua': (1.35, 3.0), 'khoi': (2.0, 4.2)}[ten]
cam.data.ortho_scale = rong; cam.location = (0, -14 * math.cos(cui), tam + 14 * math.sin(cui)); cam.rotation_euler = (math.pi / 2 - cui, 0, 0); cam.data.clip_end = 60
def den(mau3, luc, rx, rz, goc): o = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(o); o.data.energy = luc; o.data.color = mau3; o.data.angle = goc; o.rotation_euler = (math.radians(rx), 0, math.radians(rz))
den((1, 0, 0), 5., 38, -38, .15); den((0, 0, 1), 2.2, 66, 150, .5)  # nắng ấm trên trái, viền trời xanh từ sau phải
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (0, 0, 1, 1); b.inputs[1].default_value = .45
r = sc.render; r.engine = 'CYCLES'; cy = sc.cycles; cy.samples = mau; cy.use_denoising = True; cy.denoiser = 'OPENIMAGEDENOISE'; cy.volume_bounces = 2; cy.max_bounces = 3; cy.volume_step_rate = 1.6; cy.volume_max_steps = 160; r.film_transparent = True; r.resolution_x = co; r.resolution_y = co; r.threads_mode = 'FIXED'; r.threads = 2
r.image_settings.file_format = 'OPEN_EXR'; r.image_settings.color_mode = 'RGBA'; r.image_settings.color_depth = '16'  # giữ dải sáng thật, chỉnh màu sau ở gom_chuoi.py
if ':' in ks: kh, so = ks.split(':'); x, y = map(int, kh.split('-')); so = int(so); mu = 1. if ten in ('lua',) else 1.25; fs = [round(x + (y - x) * (i / (so - 1.)) ** mu) for i in range(so)]
else: fs = [int(q) for q in ks.split(',')]
import numpy as np
def chuan(f):  # độ đặc loãng dần khi khói nở: lấy ngưỡng theo chính khung đó để khối luôn rõ; về cuối nâng ngưỡng cho khói thủng lỗ rồi rách thành mảnh, không mờ đều
    if md is None: return
    dg = bpy.context.evaluated_depsgraph_get(); g = np.array(mien.evaluated_get(dg).modifiers['f'].domain_settings.density_grid); g = g[g > .004]
    if not g.size: return
    dinh = float(np.percentile(g, 96)); u = (f - fs[0]) / max(1., KT - fs[0]); mon = max(0., (u - .30) / .70)
    md.inputs[1].default_value = dinh * (.08 + .80 * mon ** 1.4); md.inputs[2].default_value = dinh * ((.38 if dam else .85) + .95 * mon ** 1.3); md.inputs[4].default_value = dac * (1. - .55 * mon)
KT = sc.frame_end
PHAN = os.environ.get('PHAN', '0/1').split('/')  # chia khung cho nhiều tiến trình: PHAN=0/2, 1/2
for i, f in enumerate(fs):
    if i % int(PHAN[1]) != int(PHAN[0]) or os.path.exists(os.path.join(ra, 'k_%03d.exr' % i)): continue
    sc.frame_set(f); chuan(f); r.filepath = os.path.join(ra, 'k_%03d.exr' % i); bpy.ops.render.render(write_still=True)
print('XONG_VE', ten, kieu, len(fs))
