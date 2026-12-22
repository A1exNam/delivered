"""Turn one single-thread Godot 4.8 Web export into a self-contained local file."""
import argparse
import base64
import gzip
import json
from pathlib import Path


def pack(folder, destination):
    def b64(name, compress=False):
        data = (folder / name).read_bytes()
        if compress:
            data = gzip.compress(data, compresslevel=6, mtime=0)
        return base64.b64encode(data).decode("ascii")

    def replace(src, before, after):
        if src.count(before) != 1:
            raise ValueError(f"Unexpected Godot shell, missing unique {before}")
        return src.replace(before, after)

    page = (folder / "index.html").read_text()
    script = (folder / "index.js").read_text()
    for icon in ("index.icon.png", "index.apple-touch-icon.png"):
        page = replace(page, 'href="'+icon+'"', 'href="data:image/png;base64,'+b64(icon)+'"')
    assets = {}
    for ext in ("wasm", "pck"):
        assets["index."+ext] = b64("index."+ext, True)
    for suffix in ("audio.worklet.js", "audio.position.worklet.js"):
        assets["index."+suffix] = b64("index."+suffix)
        script = replace(script, 'return `'+'${loadPath}.'+suffix+'`;', 'return embeddedModule("index.'+suffix+'");')
    # Limit the substitution to the two file reads in the loader. Audio
    # worklets need blob URLs, while Wasm can consume the decompression stream.
    script = replace(script, "return fetch(file).then(", "return embeddedRead(file).then(")
    helper = """
const attached = JSON.parse(document.getElementById("bundle").textContent);
document.getElementById("bundle").remove();
function takeBytes(name) {
    const bytes = atob(attached[name]);
    const buffer = new Uint8Array(bytes.length);
    for(let i=0; i<bytes.length; i++) buffer[i]=bytes.charCodeAt(i);
    return buffer;
}
function embeddedModule(name) {
    return URL.createObjectURL(new Blob([takeBytes(name)], {type:"text/javascript"}));
}
async function embeddedRead(name) {
    const data = new Blob([takeBytes(name)]).stream().pipeThrough(new DecompressionStream("gzip"));
    return new Response(data,{headers:{"Content-Type":name.endsWith(".wasm")?"application/wasm":"application/octet-stream"}});
}
"""
    bundle = '<script type="application/json" id="bundle">'+json.dumps(assets)+'</script>'
    page = replace(page, '<script src="index.js"></script>', bundle+'<script>'+helper+script+'</script>')
    destination.write_text(page, encoding="utf-8")
    print(destination, destination.stat().st_size)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("web", type=Path)
    parser.add_argument("output", type=Path)
    args=parser.parse_args()
    pack(args.web, args.output)
