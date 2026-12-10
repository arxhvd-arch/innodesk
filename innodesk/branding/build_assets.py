"""Generate InnoDesk brand assets from one geometric definition.

Outputs (in innodesk/branding/):
  vector/ SVG masters (icon, small icon, status icons, logos, monochrome)
  raster/ PNG renders of the icon at 16..1024 px and of the logos
  ico/   Windows ICO files (app icon, tray icons)

Usage (from the repository root):
  python innodesk/branding/build_assets.py

Rendering uses headless Chrome or Edge (already on Windows PCs) so the PNGs come from the very SVG
masters that are committed. Pillow packs the ICO files.

The wordmark uses Roboto Medium outlines (Apache License 2.0, from the Flutter SDK's
material_fonts). The glyphs are converted to paths, so the SVGs need no font at all.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
SVG = HERE / "vector"
PNG = HERE / "raster"
ICO = HERE / "ico"

# Brand palette (InnoDesk spec, section 8)
NAVY = "#14213D"
BLUE = "#245BEB"
BLUE_DARK_MODE = "#5B8CFF"
WHITE = "#FFFFFF"
TEXT_DARK_BG = "#F1F5F9"
SECONDARY = "#64748B"
SECONDARY_DARK = "#94A3B8"
SUCCESS = "#16A34A"
NEUTRAL = "#64748B"

TAGLINE = "Remote Support. Simplified."

FONT_CANDIDATES = [
    Path(os.environ.get("FLUTTER_ROOT", r"C:\flutter")) / "bin/cache/artifacts/material_fonts/roboto-medium.ttf",
]
FONT_REGULAR_CANDIDATES = [
    Path(os.environ.get("FLUTTER_ROOT", r"C:\flutter")) / "bin/cache/artifacts/material_fonts/roboto-regular.ttf",
]

# --------------------------------------------------------------------------------------------
# Icon geometry on a 1024 x 1024 grid
# --------------------------------------------------------------------------------------------
# Plate: a squircle-like rounded square, like Windows 11 app icons.
PLATE = '<rect x="0" y="0" width="1024" height="1024" rx="232" fill="{plate}"/>'

# Monitor frame with the screen cut out (even-odd), plus neck and base.
MONITOR = (
    '<path fill="{fg}" fill-rule="evenodd" d="'
    "M256 224h512a80 80 0 0 1 80 80v296a80 80 0 0 1-80 80H256a80 80 0 0 1-80-80V304a80 80 0 0 1 80-80Z"
    "M264 288a24 24 0 0 0-24 24v280a24 24 0 0 0 24 24h496a24 24 0 0 0 24-24V312a24 24 0 0 0-24-24Z"
    '"/>'
    '<rect x="476" y="680" width="72" height="80" fill="{fg}"/>'
    '<rect x="352" y="748" width="320" height="60" rx="30" fill="{fg}"/>'
)

# Connectivity mark inside the screen: a local node (solid) linked to a remote node (ring).
LINK = (
    '<circle cx="396" cy="452" r="58" fill="{fg}"/>'
    '<rect x="396" y="432" width="160" height="40" fill="{fg}"/>'
    '<circle cx="628" cy="452" r="54" fill="none" stroke="{fg}" stroke-width="40"/>'
)

# Small sizes (16-24 px): heavier frame, filled screen, link in the plate colour.
MONITOR_SMALL = (
    '<rect x="152" y="208" width="720" height="496" rx="88" fill="{fg}"/>'
    '<rect x="452" y="704" width="120" height="72" fill="{fg}"/>'
    '<rect x="312" y="752" width="400" height="88" rx="44" fill="{fg}"/>'
)
LINK_SMALL = (
    '<circle cx="372" cy="456" r="88" fill="{plate}"/>'
    '<rect x="372" y="420" width="280" height="72" fill="{plate}"/>'
    '<circle cx="652" cy="456" r="88" fill="{plate}"/>'
)

BADGE = '<circle cx="824" cy="824" r="200" fill="{ring}"/><circle cx="824" cy="824" r="148" fill="{badge}"/>'


def svg_doc(body: str, w: int, h: int, title: str) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
        f'role="img" aria-label="{title}">\n<title>{title}</title>\n{body}\n</svg>\n'
    )


def icon_body(plate=BLUE, fg=WHITE, small=False, badge=None) -> str:
    if small:
        body = PLATE.format(plate=plate) + MONITOR_SMALL.format(fg=fg) + LINK_SMALL.format(plate=plate)
    else:
        body = PLATE.format(plate=plate) + MONITOR.format(fg=fg) + LINK.format(fg=fg)
    if badge:
        body += BADGE.format(badge=badge, ring=WHITE)
    return body


def mono_icon_body(color: str) -> str:
    """Single colour: plate in `color`, glyph knocked out (transparent) using a mask."""
    glyph = MONITOR.format(fg="#000") + LINK.format(fg="#000")
    return (
        '<defs><mask id="m"><rect width="1024" height="1024" fill="#fff"/>'
        f"{glyph}</mask></defs>"
        f'<rect width="1024" height="1024" rx="232" fill="{color}" mask="url(#m)"/>'
    )


# --------------------------------------------------------------------------------------------
# Wordmark from font outlines
# --------------------------------------------------------------------------------------------
def _font(paths):
    for p in paths:
        if p.is_file():
            return p
    sys.exit(f"Font not found; tried: {', '.join(map(str, paths))}. Set FLUTTER_ROOT.")


def text_path(text: str, font_path: Path, size: float, tracking: float = 0.0):
    """Return (svg path data, width, ascent) for `text` at `size` px, baseline at y=0."""
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    font = TTFont(str(font_path))
    upm = font["head"].unitsPerEm
    scale = size / upm
    cmap = font.getBestCmap()
    gs = font.getGlyphSet()
    hmtx = font["hmtx"]
    kern = _kerning_pairs(font)
    pen = SVGPathPen(gs)
    x = 0.0
    prev = None
    for ch in text:
        gname = cmap[ord(ch)]
        if prev is not None:
            x += kern.get((prev, gname), 0)
        tpen = TransformPen(pen, (scale, 0, 0, -scale, x * scale, 0))
        gs[gname].draw(tpen)
        x += hmtx[gname][0] + tracking * upm
        prev = gname
    ascent = font["hhea"].ascent * scale
    return pen.getCommands(), x * scale, ascent


def _kerning_pairs(font):
    """Pair kerning from GPOS PairPos format 1 (enough for a short wordmark)."""
    pairs = {}
    if "GPOS" not in font:
        return pairs
    gpos = font["GPOS"].table
    for lookup in gpos.LookupList.Lookup:
        if lookup.LookupType != 2:
            continue
        for st in lookup.SubTable:
            if getattr(st, "Format", None) != 1:
                continue
            firsts = st.Coverage.glyphs
            for i, ps in enumerate(st.PairSet):
                for rec in ps.PairValueRecord:
                    v = getattr(rec.Value1, "XAdvance", 0) or 0
                    if v:
                        pairs[(firsts[i], rec.SecondGlyph)] = v
    return pairs


def logo_svg(text_color: str, tag_color: str | None, title: str) -> str:
    """Horizontal logo: icon + wordmark (+ tagline). Height 128 units."""
    icon_h = 128
    gap = 32
    word_size = 68
    word_d, word_w, _ = text_path("InnoDesk", _font(FONT_CANDIDATES), word_size, tracking=-0.01)
    parts = [f'<g transform="scale({icon_h / 1024})">{icon_body()}</g>']
    x0 = icon_h + gap
    if tag_color:
        tag_d, tag_w, _ = text_path(TAGLINE, _font(FONT_REGULAR_CANDIDATES), 24, tracking=0.01)
        parts.append(f'<path transform="translate({x0} 72)" fill="{text_color}" d="{word_d}"/>')
        parts.append(f'<path transform="translate({x0 + 2} 110)" fill="{tag_color}" d="{tag_d}"/>')
        width = x0 + max(word_w, tag_w) + 8
    else:
        parts.append(f'<path transform="translate({x0} 89)" fill="{text_color}" d="{word_d}"/>')
        width = x0 + word_w + 8
    return svg_doc("\n".join(parts), round(width), icon_h, title)


# --------------------------------------------------------------------------------------------
# Rendering
# --------------------------------------------------------------------------------------------
def find_browser() -> str:
    for p in [
        os.environ.get("CHROME_PATH", ""),
        r"C:\Program Files\Google\Chrome\Application\chrome.exe",
        r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
        r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
        shutil.which("google-chrome") or "",
        shutil.which("chromium") or "",
    ]:
        if p and Path(p).is_file():
            return p
    sys.exit("Chrome or Edge is needed to render SVG to PNG (set CHROME_PATH).")


def render(svg_file: Path, out_png: Path, w: int, h: int, browser: str):
    """Render an SVG at w x h CSS px with a transparent background."""
    html = (
        "<!DOCTYPE html><html><head><style>html,body{margin:0;background:transparent}"
        f"img{{display:block;width:{w}px;height:{h}px}}</style></head>"
        f'<body><img src="{svg_file.as_uri()}"></body></html>'
    )
    with tempfile.TemporaryDirectory() as td:
        page = Path(td) / "p.html"
        page.write_text(html, encoding="utf-8")
        shot = Path(td) / "s.png"
        subprocess.run(
            [
                browser, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                "--force-device-scale-factor=1", "--default-background-color=00000000",
                f"--window-size={w},{h}", f"--screenshot={shot}", page.as_uri(),
            ],
            check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60,
        )
        img = Image.open(shot).convert("RGBA").crop((0, 0, w, h))
        img.save(out_png, optimize=True)


def write(path: Path, text: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def main():
    for d in (SVG, PNG, ICO):
        d.mkdir(parents=True, exist_ok=True)

    # ---- SVG masters
    masters = {
        "innodesk-icon.svg": svg_doc(icon_body(), 1024, 1024, "InnoDesk"),
        "innodesk-icon-small.svg": svg_doc(icon_body(small=True), 1024, 1024, "InnoDesk"),
        "innodesk-icon-dark-mode.svg": svg_doc(icon_body(plate=BLUE_DARK_MODE), 1024, 1024, "InnoDesk"),
        "innodesk-icon-mono-black.svg": svg_doc(mono_icon_body("#000000"), 1024, 1024, "InnoDesk"),
        "innodesk-icon-mono-white.svg": svg_doc(mono_icon_body("#FFFFFF"), 1024, 1024, "InnoDesk"),
        "status-connected.svg": svg_doc(icon_body(small=True, badge=SUCCESS), 1024, 1024, "InnoDesk: session active"),
        "status-disconnected.svg": svg_doc(icon_body(plate=NEUTRAL, small=True), 1024, 1024, "InnoDesk: not connected"),
        "logo-horizontal-light.svg": logo_svg(NAVY, SECONDARY, "InnoDesk: Remote Support. Simplified."),
        "logo-horizontal-dark.svg": logo_svg(TEXT_DARK_BG, SECONDARY_DARK, "InnoDesk: Remote Support. Simplified."),
        "logo-compact-light.svg": logo_svg(NAVY, None, "InnoDesk"),
        "logo-compact-dark.svg": logo_svg(TEXT_DARK_BG, None, "InnoDesk"),
    }
    for name, text in masters.items():
        write(SVG / name, text)
    print(f"SVG masters: {len(masters)}")

    browser = find_browser()

    # ---- Icon PNGs: small master below 32 px, full master from 32 px up
    sizes = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256, 512, 1024]
    for s in sizes:
        src = SVG / ("innodesk-icon-small.svg" if s < 32 else "innodesk-icon.svg")
        render(src, PNG / f"icon-{s}.png", s, s, browser)
    for name in ("status-connected", "status-disconnected"):
        for s in (16, 20, 24, 32, 48):
            render(SVG / f"{name}.svg", PNG / f"{name}-{s}.png", s, s, browser)

    # ---- Logo PNGs at 1x and 2x of a 48 px tall header
    for name in ("logo-horizontal-light", "logo-horizontal-dark", "logo-compact-light", "logo-compact-dark"):
        svgp = SVG / f"{name}.svg"
        txt = svgp.read_text(encoding="utf-8")
        w0 = int(txt.split('width="', 1)[1].split('"', 1)[0])
        for scale, suffix in ((48 / 128, ""), (96 / 128, "@2x")):
            render(svgp, PNG / f"{name}{suffix}.png", round(w0 * scale), round(128 * scale), browser)

    # ---- ICO files (each frame rendered at its own size, not downscaled)
    def ico(out: Path, prefix: str, frame_sizes):
        frames = [Image.open(PNG / f"{prefix}-{s}.png") for s in frame_sizes]
        big = frames[-1]
        big.save(out, format="ICO", sizes=[(s, s) for s in frame_sizes], append_images=frames[:-1])

    ico(ICO / "innodesk.ico", "icon", [16, 20, 24, 32, 40, 48, 64, 96, 128, 256])
    ico(ICO / "tray-connected.ico", "status-connected", [16, 20, 24, 32, 48])
    ico(ICO / "tray-disconnected.ico", "status-disconnected", [16, 20, 24, 32, 48])
    # Default tray icon = app icon at tray sizes
    ico(ICO / "tray.ico", "icon", [16, 20, 24, 32, 48])
    print("PNG and ICO done")


if __name__ == "__main__":
    main()
