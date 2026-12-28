# Bo tam giac dau, ham va chan cu khoi turtle_elder.glb (giu nguyen luoi con lai, UV va anh de cac mau mai van khop); dau va chan moi gan trong turtle.gd
# python3 turtle_parts.py <vao.glb> <ra.glb>
import sys, json, struct
import numpy as np
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; J = json.loads(b[20:20 + n]); o = 20 + n; m = struct.unpack('<I', b[o:o + 4])[0]; B = bytearray(b[o + 8:o + 8 + m])
T = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; K = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
def acc(i):
    a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]; assert not v.get('byteStride'); f = v.get('byteOffset', 0) + a.get('byteOffset', 0); k = K[a['type']]; return np.frombuffer(bytes(B), T[a['componentType']], a['count'] * k, f).reshape(-1, k), f, a
DROP = lambda s: s in ('Head', 'Jaw') or s.split('_')[0] in ('FL', 'FR', 'BL', 'BR')
nd = next(q for q in J['nodes'] if 'mesh' in q and 'skin' in q); jn = [DROP(J['nodes'][i]['name']) for i in J['skins'][nd['skin']]['joints']]
for p in J['meshes'][nd['mesh']]['primitives']:
    bn = acc(p['attributes']['JOINTS_0'])[0]; w = acc(p['attributes']['WEIGHTS_0'])[0]; d = np.array(jn)[bn[np.arange(len(bn)), w.argmax(1)]]; ix, f, a = acc(p['indices']); t = ix.reshape(-1, 3); k = t[~d[t].all(1)]; print(len(t), '->', len(k), 'tam giac'); r = k.ravel().tobytes(); B[f:f + len(r)] = r; a['count'] = k.size; a.pop('min', 0); a.pop('max', 0)
j = json.dumps(J, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
open(sys.argv[2], 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(B)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(B), b'BIN\0') + bytes(B))
