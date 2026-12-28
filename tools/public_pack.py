"""Đóng gói game/build/web thành bản công khai: tên file kèm mã nội dung (đổi nội dung là đổi tên, nên lưu đệm lâu được)
và nén sẵn .gz. index.html thay sau cùng để người đang tải không gặp bản dở dang.
Dùng: python3 tools/public_pack.py <build/web> <build/web-public>"""
import gzip, hashlib, json, os, re, shutil, sys

src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
names = [n for n in sorted(os.listdir(src)) if n.startswith("primalhero.") and not n.endswith((".html", ".import"))]
THEM = "primalhero.them.pck"  # gói thứ hai mang mã riêng: chỉ sửa mã game thì người chơi khỏi tải lại 56 MB này
h = hashlib.sha256()
for n in names:
    if n == THEM: continue
    with open(os.path.join(src, n), "rb") as f:
        h.update(n.encode() + hashlib.file_digest(f, "sha256").digest())
tag = "primalhero-" + h.hexdigest()[:12]
new = {"index.html"}
for n in names:
    # gói .pck mang đuôi .bin vì Cloudflare tự lưu đệm .bin mà không lưu .pck
    out = tag + n[len("primalhero"):].replace(".pck", ".bin")
    if n == THEM:
        with open(os.path.join(src, n), "rb") as f: out = them = "primalhero-" + hashlib.file_digest(f, "sha256").hexdigest()[:12] + ".them.bin"
    new.add(out)
    p = os.path.join(dst, out)
    if not os.path.exists(p):
        shutil.copyfile(os.path.join(src, n), p + ".tmp"); os.replace(p + ".tmp", p)
    if n.endswith((".js", ".wasm")):
        new.add(out + ".gz")
        if not os.path.exists(p + ".gz"):
            with open(p, "rb") as a, gzip.open(p + ".gz.tmp", "wb", 9) as b:
                shutil.copyfileobj(a, b)
            os.replace(p + ".gz.tmp", p + ".gz")
page = open(os.path.join(src, "primalhero.html"), encoding="utf-8").read()
m = re.search(r"const GODOT_CONFIG = (\{.*\});", page)
c = json.loads(m[1])
c["executable"], c["mainPack"] = tag, tag + ".bin"
c["fileSizes"] = {tag + ".bin": os.path.getsize(os.path.join(src, "primalhero.pck")), tag + ".wasm": os.path.getsize(os.path.join(src, "primalhero.wasm"))}
if THEM in names: assert page.count('"%s"' % THEM) == 1; page = page.replace('"%s"' % THEM, '"%s"' % them)
page = page.replace(m[0], "const GODOT_CONFIG = %s;" % json.dumps(c))
page = re.sub(r'"primalhero(\.[a-z.\-]+)"', lambda q: '"%s%s"' % (tag, q[1]), page)
with open(os.path.join(dst, "index.html.tmp"), "w", encoding="utf-8") as f:
    f.write(page)
os.replace(os.path.join(dst, "index.html.tmp"), os.path.join(dst, "index.html"))
for n in os.listdir(dst):  # chỉ dọn bản cũ do chính script này sinh ra
    if n.startswith("primalhero-") and n not in new:
        os.remove(os.path.join(dst, n))
print(tag)
