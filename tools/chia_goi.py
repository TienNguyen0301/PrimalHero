"""Chia game/build/web/primalhero.pck thành gói đầu (đủ để vào làng ngày 1) và primalhero.them.pck (phần còn lại, tải ngầm).
Danh sách gói đầu: tools/goi_dau.txt. Thêm model, ảnh vào lúc mở game thì chạy lại: python3 tools/chia_goi.py --do (tự dò bằng Godot).
Dùng: python3 tools/chia_goi.py <build/web>. tools/web.sh build tự gọi."""
import json, os, re, struct, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); G = os.path.join(HERE, "..", "game"); LIST = os.path.join(HERE, "goi_dau.txt")

def sources():  # file đã nhập trong .godot/imported -> file gốc
    m = {}
    for r, _, fs in os.walk(os.path.join(G, "assets")):
        for f in fs:
            if f.endswith(".import"):
                p = os.path.relpath(os.path.join(r, f), G)[:-7]
                for q in re.findall(r'"res://(\.godot/imported/[^"]+)"', open(os.path.join(r, f), encoding="utf-8").read()): m[q] = p
    return m

def read(p):
    f = open(p, "rb"); assert f.read(4) == b"GDPC", "không phải file pck"
    head = struct.unpack("<4I", f.read(16)); flags, base, diro = struct.unpack("<IQQ", f.read(20)); rest = f.read(64)
    assert head[0] == 4 or head[0] == 3, "phiên bản pck lạ: %d" % head[0]
    assert flags & 1 == 0, "pck bị mã hóa"
    f.seek(diro); n = struct.unpack("<I", f.read(4))[0]; L = []
    for _ in range(n):
        k = struct.unpack("<I", f.read(4))[0]; name = f.read(k); o, s = struct.unpack("<QQ", f.read(16)); md5 = f.read(16); fl = struct.unpack("<I", f.read(4))[0]
        L.append([name, o, s, md5, fl])
    for e in L: f.seek(e[1] + (base if flags & 2 else 0)); e.append(f.read(e[2])); assert len(e[5]) == e[2]
    return head, flags, rest, L

def write(p, head, flags, rest, L):
    base = 112  # đầu file 4 + 16 + 20 + 64, làm tròn 16
    with open(p + ".tmp", "wb") as f:
        f.write(b"\0" * base); D = []
        for name, _, s, md5, fl, data in L:
            f.write(b"\0" * (-f.tell() % 32)); D.append((name, f.tell() - (base if flags & 2 else 0), s, md5, fl)); f.write(data)
        f.write(b"\0" * (-f.tell() % 32)); diro = f.tell(); f.write(struct.pack("<I", len(D)))
        for name, o, s, md5, fl in D: f.write(struct.pack("<I", len(name)) + name + struct.pack("<QQ", o, s) + md5 + struct.pack("<I", fl))
        f.seek(0); f.write(b"GDPC" + struct.pack("<4I", *head) + struct.pack("<IQQ", flags, base, diro) + rest)
    os.replace(p + ".tmp", p)

def split(web):
    p = os.path.join(web, "primalhero.pck"); src = sources(); keep = set(open(LIST, encoding="utf-8").read().split("\n")); head, flags, rest, L = read(p); a, b = [], []
    for e in L:
        n = e[0].rstrip(b"\0").decode(); s = src.get(n, n[:-7] if n.endswith(".import") else n)
        (b if s.startswith("assets/") and not s.startswith(("assets/licenses", "assets/ui/lobby")) and s not in keep else a).append(e)
    assert len(b) > 100, "gói đã chia rồi?"
    write(p, head, flags, rest, a); q = os.path.join(web, "primalhero.them.pck"); write(q, head, flags, rest, b)
    for h in ("primalhero.html", "index.html"):
        t = open(os.path.join(web, h), encoding="utf-8").read(); assert t.count('const GOI_THEM = "";') == 1
        t = t.replace('const GOI_THEM = "";', 'const GOI_THEM = "primalhero.them.pck";'); t, k = re.subn(r'"primalhero\.pck":\d+', '"primalhero.pck":%d' % os.path.getsize(p), t); assert k == 1
        open(os.path.join(web, h), "w", encoding="utf-8").write(t)
    print("gói đầu %d file %.1f MB, gói thêm %d file %.1f MB" % (len(a), os.path.getsize(p) / 1e6, len(b), os.path.getsize(q) / 1e6))

def find():  # mở game thật với làng mới, ghi lại mọi file nó nạp
    godot = os.environ.get("GODOT", os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64"))
    with tempfile.TemporaryDirectory() as d:
        o = subprocess.run([godot, "--verbose", "--path", G, "--rendering-method", "gl_compatibility", "--resolution", "540x960", "--audio-driver", "Dummy", *os.environ.get("GODOT_ARGS", "").split(), "res://tests/do_goi.tscn"], capture_output=True, text=True, errors="replace", timeout=90, env={**os.environ, "XDG_DATA_HOME": d}).stdout
    assert "GOI xong" in o, o[-2000:]
    u = {m[6:] for l in o.splitlines() if "Loading resource" in l for m in re.findall(r"res://assets/[^ ]+", l)} | {x[6:] for x in json.load(open(os.path.join(G, "data/vao_lang.json"))) if "/assets/" in x}
    u = {x for x in u if "/eteru/" not in x or x.endswith("/hit.webp")}
    for r, _, fs in os.walk(os.path.join(G, "assets")):
        for f in fs:
            x = os.path.relpath(os.path.join(r, f), G)
            if f.endswith((".json", ".gdshader")) or x.startswith(("assets/audio/sfx", "assets/fonts")) and not f.endswith(".import"): u.add(x)
    open(LIST, "w", encoding="utf-8").write("\n".join(sorted(u)) + "\n"); print("goi_dau.txt:", len(u), "file")

if __name__ == "__main__": find() if sys.argv[1] == "--do" else split(sys.argv[1])
