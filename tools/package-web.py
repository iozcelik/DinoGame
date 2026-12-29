"""Pack a single-threaded Godot 4.7.2 Web export as a self-contained HTML file."""

import base64
import gzip
import json
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT / "build/web"
AUDIO_FILES = ["audio.position.worklet.js", "audio.worklet.js"]


def encoded(data):
    return base64.b64encode(data).decode("ascii")


def replace_once(source, marker, replacement):
    if source.count(marker) != 1:
        raise SystemExit(f"Unrecognized Web template. Expected exactly one {marker!r}.")
    return source.replace(marker, replacement, 1)


def web_engine():
    # Point the Godot loader at the embedded resources. The page's own fetch
    # implementation stays untouched. Worklets need object URLs, not a file:// path.
    js = (EXPORT / "index.js").read_text(encoding="utf-8")
    if "</script" in js.lower():
        raise SystemExit("This JavaScript file cannot be embedded inline")
    js = replace_once(
        js, "return fetch(file).then(function (response) {",
        "return localResource(file).then(function (response) {",
    )
    for name in AUDIO_FILES:
        js = replace_once(
            js, 'return `${loadPath}.' + name + '`;',
            "return localWorklet('index." + name + "');",
        )
    return js


def cover_image():
    # Reuse the exact full-resolution WebP stored by the Godot importer.
    meta = (ROOT / "art/valley.png.import").read_text(encoding="utf-8")
    path = re.search(r'^path="res://(.*?\.ctex)"$', meta, re.M)
    if not path:
        raise SystemExit("Import art/valley.png with Godot first")
    texture = (ROOT / path[1]).read_bytes()
    start = texture.find(b"RIFF")
    size = int.from_bytes(texture[start + 4:start + 8], "little") + 8
    image = texture[start:start + size]
    if start < 0 or len(image) != size or image[8:12] != b"WEBP":
        raise SystemExit("The title screen texture has no embedded WebP")
    return encoded(image)


def build_html():
    if not (EXPORT / "index.html").exists():
        raise SystemExit("Run godot --headless --export-release Web build/web/index.html first")
    source = (EXPORT / "index.html").read_text(encoding="utf-8")
    config = re.search(r"^const GODOT_CONFIG = (.*);$", source, re.M)
    if not config or "const GODOT_THREADS_ENABLED = false;" not in source:
        raise SystemExit("A single-threaded Web export is required")
    settings = json.loads(config[1])
    if settings["executable"] != "index" or settings.get("gdextensionLibs"):
        raise SystemExit("Export as index.html with no Web extensions")

    data = []
    for suffix in AUDIO_FILES + ["wasm", "pck"]:
        name = f"index.{suffix}"
        raw = (EXPORT / name).read_bytes()
        if suffix in ("pck", "wasm"):
            if len(raw) != settings["fileSizes"][name]:
                raise SystemExit(f"Size mismatch in Web export for {name}")
            raw = gzip.compress(raw, compresslevel=8, mtime=0)
        data.append(f'<script type="application/octet-stream" id="{name}">{encoded(raw)}</script>')

    page = (ROOT / "tools/portable-web.html.in").read_text(encoding="utf-8")
    fonts = ROOT / "art/fonts"
    for symbol, font in [("TITLE", "BarlowCondensed-Bold.ttf"), ("UI", "Nunito800.ttf")]:
        page = replace_once(page, f"<!--{symbol}-->", encoded((fonts / font).read_bytes()))
    notices = "\n".join(
        (fonts / name).read_text(encoding="utf-8")
        for name in ["OFL.txt", "OFL-BarlowCondensed.txt"]
    )
    page = replace_once(page, "/*FONT_NOTICES*/", "/*\n" + notices + "\n*/")
    page = replace_once(page, "<!--COVER-->", cover_image())
    page = replace_once(page, "/*GODOT_ENGINE*/", web_engine())
    page = replace_once(page, "/*GAME_CONFIG*/", json.dumps(settings))
    return replace_once(page, "<!--PACK-->", "\n".join(data)).encode("utf-8")


def main():
    page = build_html()
    out = ROOT / "build/portable"
    out.mkdir(parents=True, exist_ok=True)
    html = out / "Dino-Kesif.html"
    html.write_bytes(page)
    bundle = out / "Dino-Kesif-web.zip"
    with ZipFile(bundle, "w", compression=ZIP_DEFLATED) as archive:
        archive.write(html, arcname=html.name)
    with ZipFile(bundle) as archive:
        if archive.namelist() != [html.name] or archive.read(html.name) != page:
            raise SystemExit("Web archive differs from the generated page")
    print(f"{html} ({len(page)} bytes)")
    print(f"{bundle} ({bundle.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
