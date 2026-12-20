from pathlib import Path
import gzip, base64, json

base = Path("builds/Web/motion")


def data(path):
    return (base / path).read_bytes()


def enc(b):
    return base64.b64encode(b).decode("ascii")


page = data("index.html").decode()
for filename in ("index.png", "index.apple-touch-icon.png", "index.icon.png"):
    page = page.replace(
        '"' + filename + '"', '"data:image/png;base64,' + enc(data(filename)) + '"'
    )
js = data("index.js").decode()
for suffix in [".audio.worklet.js", ".audio.position.worklet.js"]:
    js = js.replace(
        "return `${loadPath}" + suffix + "`;",
        'return URL.createObjectURL(new Blob([atob("'
        + enc(data("index" + suffix))
        + '")],{type:"application/javascript"}));',
    )
assert "</script" not in js
files = {
    f: enc(gzip.compress(data(f), compresslevel=5)) for f in ["index.wasm", "index.pck"]
}
shim = (
    """
const localGameAssets = """
    + json.dumps(files)
    + """;
async function getGameFile(path){
 const raw = atob(localGameAssets[path]);
 const bytes = new Uint8Array(raw.length);
 for(let i=0;i<raw.length;++i) bytes[i]=raw.charCodeAt(i);
 const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
 return new Response(stream,{headers:{"Content-Type":path.endsWith(".wasm")?"application/wasm":"application/octet-stream"}});
}
"""
)
assert "return fetch(file).then" in js
js = js.replace("return fetch(file).then", "return getGameFile(file).then")
page = page.replace(
    '<script src="index.js"></script>', "<script>" + shim + js + "</script>"
)
page = page.replace(
    "</body>",
    '<template id="notices">'
    + (
        data("GODOT_LICENSE.txt")
        + data("FONT_LICENSE.txt")
        + data("CREDITS.txt")
        + data("LICENSE.md")
        + data("NOTICE.md")
    )
    .decode()
    .replace("&", "&amp;")
    .replace("<", "&lt;")
    + "</template></body>",
)
Path("Motion-Studies-Offline.html").write_text(page)
