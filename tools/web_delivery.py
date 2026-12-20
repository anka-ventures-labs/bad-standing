"""python tools/web_delivery.py EXPORT_DIR WEB_ROOT. Run after web_export.py."""

import sys, re, json, gzip, hashlib, shutil
from pathlib import Path

src, dest = map(Path, sys.argv[1:])
tools = Path(__file__).resolve().parent
parts = dest / "parts"
parts.mkdir(exist_ok=True, parents=True)


def write(data, ext):
    key = hashlib.sha256(data).hexdigest()
    (parts / (key + ext)).write_bytes(data)
    return key


def pack(filename):
    raw = (src / filename).read_bytes()
    zipped = gzip.compress(raw, compresslevel=6, mtime=0)
    step = 950000
    blocks = [zipped[i : i + step] for i in range(0, len(zipped), step)]
    print(filename, len(raw), len(zipped), len(blocks), flush=True)
    return dict(size=len(raw), parts=[[write(b, ".bin"), len(b)] for b in blocks])


manifest = {
    key: pack(name)
    for key, name in [
        ("engine", "index.wasm"),
        ("party", "party.pck"),
        ("lab", "index.pck"),
    ]
}
html = (src / "index.html").read_text()
config = json.loads(re.search(r"const GODOT_CONFIG = (.*);", html)[1])
js = (src / "index.js").read_text()
# Only override the Godot bootstrap's two fetches. Leave audio, other networking and Three.js alone.
assert js.count("return fetch(file).then") == 1
js = js.replace("return fetch(file).then", "return window.bootResource(file).then")
engine = write(js.encode(), ".js")
for path in src.glob("index.*.js"):
    shutil.copyfile(path, dest / path.name)
shutil.copyfile(src / "index.icon.png", dest / "index.icon.png")
for name in [
    "art/GODOT_LICENSE.txt",
    "art/FONT_LICENSE.txt",
    "cast/LICENSE.md",
    "motion/CREDITS.txt",
    "NOTICE.md",
]:
    shutil.copyfile(tools.parent / name, dest / Path(name).name)
page = (
    (tools / "web_shell.html")
    .read_text()
    .replace("__ASSETS__", json.dumps(manifest, separators=(",", ":")))
    .replace("__GODOT_CONFIG__", json.dumps(config))
    .replace("__ENGINE__", engine)
)
(dest / "launch.tmp").write_text(page)
(dest / "launch.tmp").replace(dest / "index.html")
