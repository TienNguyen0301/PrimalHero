"""Dựng bếp củi: củi chẻ xếp chụm, than, tro, vòng đá; bake albedo và mặt nạ than hồng. blender -b --factory-startup -P mo_bep.py -- <thư mục ra> [cỡ texture] [xem=1]
Ra: bep_cui.glb (một lưới, một vật liệu), bep_cui_mau.png (albedo), bep_cui_than.png (mặt nạ cháy đỏ), bep_xem.png."""
import bpy, bmesh, sys, os, math, random
from mathutils import Vector, Matrix, noise
a = sys.argv[sys.argv.index('--') + 1:]; ra = os.path.abspath(a[0]); px = int(a[1]) if len(a) > 1 else 1024; os.makedirs(ra, exist_ok=True); random.seed(11); R = random.uniform
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene; obs = []
def xong(bm, ten, loai, smooth=35):
    me = bpy.data.meshes.new(ten); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(ten, me); sc.collection.objects.link(o)
    at = me.attributes.new('loai', 'FLOAT', 'POINT'); [at.data.__getitem__(i).__setattr__('value', loai) for i in range(len(me.vertices))]
    me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(smooth)); obs.append(o); return o
def cui(goc_ngoai, goc_trong, r, che, sid):  # khúc củi từ đầu ngoài tới đầu chụm; che: củi chẻ (tiết diện nêm) hay tròn
    d = goc_trong - goc_ngoai; l = d.length; bm = bmesh.new(); n = 9; ds = []
    g = [i / n * math.tau for i in range(n)]
    if che: tiet = [Vector((math.cos(t) * r, math.sin(t) * r)) for t in [math.radians(q) for q in (20, 55, 90, 125, 160)]] + [Vector((-r * .55, -r * .25)), Vector((0, -r * .55)), Vector((r * .55, -r * .25))]
    else: tiet = [Vector((math.cos(t) * r, math.sin(t) * r)) * (1 + .12 * noise.noise(Vector((math.cos(t) * 2, math.sin(t) * 2, sid)))) for t in g]
    k = 9
    for j in range(k + 1):
        u = j / k; cong = Vector((math.sin(u * 3 + sid) * .035, math.cos(u * 2.3 + sid * 2) * .03)); teo = 1. - .34 * max(0, (u - .72) / .28) ** 1.5  # đầu trong cháy teo lại
        ds.append([bm.verts.new((*(q * teo * (1 + .10 * noise.noise(Vector((q.x * 9, q.y * 9, u * 5 + sid * 7)))) + cong), u * l)) for q in tiet])
    m = len(tiet)
    for j in range(k):
        for i in range(m): bm.faces.new((ds[j][i], ds[j][(i + 1) % m], ds[j + 1][(i + 1) % m], ds[j + 1][i]))
    for vs, s in ((ds[0], -1), (ds[-1], 1)): c = bm.verts.new(sum((v.co for v in vs), Vector()) / m + Vector((0, 0, s * R(-.01, .03)))); [bm.faces.new((vs[i], vs[(i + 1) % m], c) if s > 0 else (vs[(i + 1) % m], vs[i], c)) for i in range(m)]
    bm.normal_update(); q = Vector((0, 0, 1)).rotation_difference(d.normalized()); lat = Matrix.Rotation(R(0, math.tau) if not che else R(-.5, .5), 4, 'Z')
    bm.transform(Matrix.Translation(goc_ngoai) @ q.to_matrix().to_4x4() @ lat); return xong(bm, 'cui', 0. if not che else .25)
for i in range(6):  # lớp nằm
    g = i * math.tau / 6 + R(-.14, .14); cui(Vector((math.cos(g) * R(.92, 1.08), math.sin(g) * R(.92, 1.08), .10)), Vector((math.cos(g) * .10, math.sin(g) * .10, .17 + .02 * i)), R(.085, .115), i % 2 == 0, i + 1.)
for i in range(5):  # lớp dựng chụm
    g = i * math.tau / 5 + .5 + R(-.15, .15); cui(Vector((math.cos(g) * R(.56, .66), math.sin(g) * R(.56, .66), .08)), Vector((math.cos(g + 2.6) * .10, math.sin(g + 2.6) * .10, R(.62, .76))), R(.065, .09), i % 2 == 1, i + 9.)
bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, cap_tris=True, segments=28, radius=.74); bmesh.ops.subdivide_edges(bm, edges=bm.edges, cuts=3, use_grid_fill=True)  # gò tro
for v in bm.verts: q = v.co.length / .74; v.co.z = .085 * (1 - q ** 2) + .022 * noise.noise(v.co * 7) * (1 - q) + .004
xong(bm, 'tro', .5, 80)
for i in range(34):  # than
    g, q = R(0, math.tau), R(.0, .52) ** .8; bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=R(.035, .075))
    for v in bm.verts: v.co *= 1 + .5 * noise.noise(v.co * 20 + Vector((i, 0, 0))); v.co.z *= .75
    bm.transform(Matrix.Translation((math.cos(g) * q, math.sin(g) * q, .09 * (1 - (q / .74) ** 2) + .025)) @ Matrix.Rotation(R(0, 6), 4, 'Z')); xong(bm, 'than', .75, 25)
for i in range(10):  # vòng đá
    g = i * math.tau / 10 + R(-.09, .09); r = R(.15, .225); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=r)
    cat = [(Vector((R(-1, 1), R(-1, 1), R(-.5, 1))).normalized(), R(.62, .88) * r) for _ in range(8)]
    for v in bm.verts:
        v.co *= 1 + .16 * noise.noise(v.co * 6 + Vector((i * 3, 0, 0)))
        for nn, dd in cat: h = v.co.dot(nn) - dd; v.co -= nn * max(0, h) * .92
        v.co.z *= .78
    bm.transform(Matrix.Translation((math.cos(g) * 1.02, math.sin(g) * 1.02, r * .42)) @ Matrix.Rotation(R(0, 6), 4, 'Z')); o = xong(bm, 'da', 1., 40); dm = o.modifiers.new('d', 'DECIMATE'); dm.ratio = .28
dg = bpy.context.evaluated_depsgraph_get(); bpy.ops.object.select_all(action='DESELECT')
for o in obs:
    o.select_set(True); bpy.context.view_layer.objects.active = o
    for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
for o in obs: o.select_set(True)
bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = 'bep_cui'; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
# toạ độ dọc thớ theo từng khúc đã mất sau khi gộp: vân gỗ lấy nhiễu kéo dài theo trục của mặt, đủ tốt ở cỡ nhìn trong game
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.006); bpy.ops.object.mode_set(mode='OBJECT'); print('TAM_GIAC', sum(len(p.vertices) - 2 for p in o.data.polygons))

mat = bpy.data.materials.new('bep'); mat.use_nodes = True; nt = mat.node_tree; N = nt.nodes.new; L = nt.links.new; nt.nodes.clear(); ou = N('ShaderNodeOutputMaterial'); em = N('ShaderNodeEmission'); L(em.outputs[0], ou.inputs[0])
geo = N('ShaderNodeNewGeometry'); pos = geo.outputs['Position']; loai = N('ShaderNodeAttribute'); loai.attribute_name = 'loai'; loai = loai.outputs['Fac']
def mt(op, x, y=None, z=None):
    q = N('ShaderNodeMath'); q.operation = op
    for i, v in enumerate((x, y, z)):
        if v is None: continue
        if isinstance(v, (int, float)): q.inputs[i].default_value = v
        else: L(v, q.inputs[i])
    return q.outputs[0]
def mr(v, a0, a1, b0=0., b1=1.): q = N('ShaderNodeMapRange'); q.interpolation_type = 'SMOOTHSTEP'; q.inputs[1].default_value, q.inputs[2].default_value, q.inputs[3].default_value, q.inputs[4].default_value = a0, a1, b0, b1; L(v, q.inputs[0]); return q.outputs[0]
def tron(f, x, y):
    q = N('ShaderNodeMix'); q.data_type = 'RGBA'; q.clamp_factor = True
    if isinstance(f, (int, float)): q.inputs[0].default_value = f
    else: L(f, q.inputs[0])
    for i, v in ((6, x), (7, y)):
        if isinstance(v, tuple): q.inputs[i].default_value = (*[((c + .055) / 1.055) ** 2.4 if c > .04 else c / 12.92 for c in v], 1)
        else: L(v, q.inputs[i])
    return q.outputs[2]
def nhieu(sc_, det=4., vec=None): q = N('ShaderNodeTexNoise'); q.inputs['Scale'].default_value = sc_; q.inputs['Detail'].default_value = det; L(vec or pos, q.inputs['Vector']); return q.outputs['Fac']
sep = N('ShaderNodeSeparateXYZ'); L(pos, sep.inputs[0]); cv = N('ShaderNodeCombineXYZ'); L(sep.outputs[0], cv.inputs[0]); L(sep.outputs[1], cv.inputs[1]); ban = N('ShaderNodeVectorMath'); ban.operation = 'LENGTH'; L(cv.outputs[0], ban.inputs[0]); ban = ban.outputs['Value']
# thớ gỗ: toạ độ trụ (góc quanh bếp, bán kính) — củi nằm dọc bán kính nên thớ chạy dọc thân
goc = mt('ARCTAN2', sep.outputs[1], sep.outputs[0]); tho = N('ShaderNodeCombineXYZ'); L(mt('MULTIPLY', goc, 16.), tho.inputs[0]); L(mt('MULTIPLY', ban, 2.2), tho.inputs[1]); L(mt('MULTIPLY', sep.outputs[2], 14.), tho.inputs[2]); tho = tho.outputs[0]
g1 = nhieu(1.6, 5., tho); g2 = nhieu(3.0, 3.); ran = N('ShaderNodeTexVoronoi'); ran.feature = 'DISTANCE_TO_EDGE'; ran.inputs['Scale'].default_value = 15.; L(pos, ran.inputs['Vector']); ran = ran.outputs['Distance']
ao = N('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value = .30; ao.samples = 24; ao = ao.outputs['AO']
go = tron(mr(g1, .36, .62), (.34, .20, .12), (.66, .42, .24)); go = tron(mt('MULTIPLY', mr(loai, .15, .22), mr(g1, .30, .65)), go, (.86, .64, .40))  # vỏ sẫm, ruột củi chẻ sáng
chay = mr(mt('ADD', ban, mt('MULTIPLY', mt('SUBTRACT', g2, .5), .55)), .66, .30)
go = tron(chay, go, tron(mr(ran, .0, .10), (.05, .035, .035), (.17, .13, .12)))
tro = tron(mr(nhieu(9., 5.), .38, .62), (.24, .20, .19), (.60, .56, .53)); than = tron(mr(nhieu(14., 3.), .4, .6), (.07, .05, .05), (.22, .18, .17)); da = tron(mr(nhieu(4., 5.), .35, .66), (.40, .37, .35), (.66, .62, .57)); da = tron(mr(mt('ADD', ban, mt('MULTIPLY', g2, .2)), 1.06, .88), da, (.15, .12, .12))
c = tron(mt('GREATER_THAN', loai, .4), go, tro); c = tron(mt('GREATER_THAN', loai, .6), c, than); c = tron(mt('GREATER_THAN', loai, .9), c, da)
mau = tron(mr(ao, .15, .85), tron(.72, c, (.07, .04, .05)), c)
# than hồng: kẽ nứt và mặt trong gần tâm, than vụn đỏ nhiều, đá không đỏ
gan = mr(mt('ADD', ban, mt('MULTIPLY', mt('SUBTRACT', g2, .5), .30)), .58, .14); nut = mr(mt('ADD', ran, mt('MULTIPLY', mt('SUBTRACT', nhieu(22., 3.), .5), .07)), .075, .0)
h_go = mt('MULTIPLY', gan, mt('ADD', mt('MULTIPLY', mt('MULTIPLY', nut, mr(nhieu(5., 3.), .36, .58)), .85), mt('MULTIPLY', mr(nhieu(8., 5.), .48, .68), .80))); h_than = mt('MULTIPLY', mr(ban, .66, .22), mr(nhieu(9., 4.), .36, .60)); h_tro = mt('MULTIPLY', mr(ban, .50, .05), mt('MULTIPLY', mr(nhieu(11., 5.), .46, .64), .8))
la = lambda a0, a1: mt('MULTIPLY', mt('GREATER_THAN', loai, a0), mt('LESS_THAN', loai, a1)); hong = mt('ADD', mt('ADD', mt('MULTIPLY', h_go, la(-.1, .4)), mt('MULTIPLY', h_tro, la(.4, .6))), mt('MULTIPLY', h_than, la(.6, .9))); hong = mt('MINIMUM', hong, 1.)
o.data.materials.clear(); o.data.materials.append(mat); sc.render.engine = 'CYCLES'; sc.cycles.samples = 12; sc.render.threads_mode = 'FIXED'; sc.render.threads = 2; sc.view_settings.view_transform = 'Standard'
anh = {}
for ten, nut_ in (('mau', mau), ('than', hong)):
    im = bpy.data.images.new('bep_cui_' + ten, px, px); im.colorspace_settings.name = 'sRGB' if ten == 'mau' else 'Non-Color'; tx = N('ShaderNodeTexImage'); tx.image = im; nt.nodes.active = tx
    for l in list(em.inputs[0].links): nt.links.remove(l)
    L(nut_, em.inputs[0]); bpy.ops.object.bake(type='EMIT', margin=6); im.filepath_raw = ra + '/bep_cui_%s.png' % ten; im.file_format = 'PNG'; im.save(); anh[ten] = im
m2 = bpy.data.materials.new('bep_cui'); m2.use_nodes = True; bs = m2.node_tree.nodes['Principled BSDF']; t2 = m2.node_tree.nodes.new('ShaderNodeTexImage'); t2.image = anh['mau']; m2.node_tree.links.new(t2.outputs[0], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .95
t3 = m2.node_tree.nodes.new('ShaderNodeTexImage'); t3.image = anh['than']; o.data.materials.clear(); o.data.materials.append(m2); o.data.attributes.remove(o.data.attributes['loai'])
bpy.ops.export_scene.gltf(filepath=ra + '/bep_cui.glb', use_selection=True, export_image_format='NONE', export_yup=True)
if len(a) > 2:  # ảnh xem: góc máy như trong game, than đỏ tự phát sáng
    rp = m2.node_tree.nodes.new('ShaderNodeValToRGB'); e = rp.color_ramp.elements; e[0].color = (0, 0, 0, 1); e[1].color = (1, .55, .12, 1); q = rp.color_ramp.elements.new(.45); q.color = (.9, .06, .004, 1); m2.node_tree.links.new(t3.outputs[0], rp.inputs[0]); m2.node_tree.links.new(rp.outputs[0], bs.inputs['Emission Color']); bs.inputs['Emission Strength'].default_value = 2.2
    bpy.ops.mesh.primitive_plane_add(size=12); gm = bpy.data.materials.new('g'); gm.use_nodes = True; gm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.33, .15, .066, 1); bpy.context.object.data.materials.append(gm)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cu = math.radians(50); cam.location = (0, -6 * math.cos(cu), .25 + 6 * math.sin(cu)); cam.rotation_euler = (math.pi / 2 - cu, 0, 0); cam.data.lens = 72
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.data.energy = 3.2; s.data.angle = .1; s.rotation_euler = (math.radians(38), 0, math.radians(-38)); w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .58, .75, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .5
    sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x = sc.render.resolution_y = 560; sc.render.filepath = ra + '/bep_xem.png'; bpy.ops.render.render(write_still=True)
print('XONG_BEP')
