"""Render the Navy Desktop kit's app mark (assets/innodesk.svg, 32-unit grid of rectangles) at
1024 px and write the macOS AppIcon.icns and a 1024 px PNG. Pure Pillow: the mark is simple
shapes, so no SVG renderer is needed.

  python innodesk/scripts/make_mac_icon.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "innodesk" / "branding" / "navy-kit" / "assets"
SIZE, SS = 1024, 4                 # output size, supersampling
PAD = 0.10                         # macOS icons leave a margin around the artwork


def render() -> Image.Image:
    big = SIZE * SS
    s = big * (1 - 2 * PAD) / 32   # one SVG unit in pixels
    o = big * PAD
    im = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    P = lambda x, y: (o + x * s, o + y * s)
    def rect(x0, y0, x1, y1, fill, r=0, outline=None, width=0):
        d.rounded_rectangle([P(x0, y0), P(x1, y1)], radius=r * s, fill=fill,
                            outline=outline, width=int(width * s))
    rect(2, 4, 25, 22, "#315B93", r=3)                 # back screen
    rect(5, 7, 22, 18, "#EDF5FF")
    rect(8, 10, 19, 12, "#6282A8"); rect(8, 14, 14, 15, "#6282A8")
    d.polygon([P(8, 23), P(12, 23), P(12, 25), P(6, 25), P(6, 24)], fill="#53687D")
    # front screen with a white 1.4-unit stroke (drawn as a slightly larger white shape)
    rect(13 - 0.7, 13 - 0.7, 31 + 0.7, 28 + 0.7, "#FFFFFF", r=3.2)
    rect(13 + 0.7, 13 + 0.7, 31 - 0.7, 28 - 0.7, "#1E477C", r=1.8)
    rect(16, 16, 28, 24, "#DBEAF9")
    rect(19, 28, 25, 30, "#53687D")
    return im.resize((SIZE, SIZE), Image.LANCZOS)


if __name__ == "__main__":
    im = render()
    (OUT / "png").mkdir(exist_ok=True)
    im.save(OUT / "png" / "icon_1024.png")
    im.save(OUT / "AppIcon.icns", format="ICNS")
    print("wrote", OUT / "AppIcon.icns", OUT / "png" / "icon_1024.png")
