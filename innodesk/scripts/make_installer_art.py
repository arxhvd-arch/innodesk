# Builds the MSI dialog (493x312) and banner (493x58) art from the brand kit (PNG; convert to
# 24-bit BMP for WiX). Usage: python make_installer_art.py <branding/kit> <out dir>
# Interim art: to be redone from the updated brand assets.
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

kit = Path(sys.argv[1]); out = Path(sys.argv[2]); S = 3  # supersample

def grad(w, h, stops):
    im = Image.new('RGB', (w, h)); px = im.load()
    for y in range(h):
        for x in range(w):
            t = (x / w * 0.45 + y / h * 0.55)
            for i in range(len(stops) - 1):
                (t0, c0), (t1, c1) = stops[i], stops[i + 1]
                if t0 <= t <= t1:
                    k = (t - t0) / (t1 - t0); px[x, y] = tuple(int(c0[j] + (c1[j] - c0[j]) * k) for j in range(3)); break
    return im

def fit(img, w):
    return img.resize((w, int(img.height * w / img.width)), Image.LANCZOS)

# Dialog: cobalt brand panel on the left (WiX draws its text from x~180 px on the right).
W, H, P = 493, 312, 164
dlg = Image.new('RGB', (W * S, H * S), (255, 255, 255))
panel = grad(P * S // 3, H * S // 3, [(0, (22, 58, 170)), (0.6, (36, 91, 235)), (1.0, (91, 140, 255))]).resize((P * S, H * S), Image.BICUBIC)
# soft light orbs
glow = Image.new('L', (P * S, H * S), 0); g = ImageDraw.Draw(glow)
g.ellipse((-60 * S, 200 * S, 140 * S, 400 * S), fill=70); g.ellipse((90 * S, -70 * S, 260 * S, 100 * S), fill=55)
glow = glow.filter(ImageFilter.GaussianBlur(28 * S))
panel = Image.composite(Image.new('RGB', panel.size, (255, 255, 255)), panel, glow.point(lambda v: v // 3))
# faint mark outline, large, bleeding off the panel
sym = Image.open(kit / '02_App_Icons/master/symbol_white.png').convert('RGBA')
big = fit(sym, 230 * S); a = big.split()[3].point(lambda v: int(v * 0.10)); big.putalpha(a)
panel.paste(big, (P * S - 150 * S, H * S - 190 * S), big)
dlg.paste(panel, (0, 0))
icon = fit(Image.open(kit / '02_App_Icons/master/app.png').convert('RGBA'), 64 * S)
# icon on a white tile with shadow
tile = Image.new('RGBA', (84 * S, 84 * S), (0, 0, 0, 0)); td = ImageDraw.Draw(tile)
sh = Image.new('L', tile.size, 0); ImageDraw.Draw(sh).rounded_rectangle((8 * S, 12 * S, 76 * S, 80 * S), 20 * S, fill=90)
sh = sh.filter(ImageFilter.GaussianBlur(6 * S))
dlg.paste((10, 30, 90), ((P // 2 - 42) * S, 58 * S), sh)
dlg.paste(icon, ((P // 2 - 32) * S, 66 * S), icon)
hw = Image.open(kit / '01_Logos/horizontal_mono_white.png').convert('RGBA')
alpha = hw.split()[3]; bb = alpha.crop((360, 0, hw.width, hw.height)).getbbox()
wm = hw.crop((360 + bb[0], bb[1], 360 + bb[2], bb[3]))
wm = fit(wm, 104 * S)
dlg.paste(wm, ((P * S - wm.width) // 2, 152 * S), wm)
ed = Image.open(kit / '01_Logos/editions/support_dark.png').convert('RGBA')
lab = ed.crop((365, 215, 590, 270)); a = lab.split()[3]; bb = a.getbbox(); lab = lab.crop(bb)
white = Image.new('RGBA', lab.size, (255, 255, 255, 0)); white.putalpha(lab.split()[3].point(lambda v: int(v * 0.78)))
white = fit(white, 52 * S)
dlg.paste(white, ((P * S - white.width) // 2, 152 * S + wm.height + 9 * S), white)
dlg = dlg.resize((W, H), Image.LANCZOS)
dlg.save(out / 'dialog.png')

# Banner: white, brand icon on the right (WiX draws title + description on the left).
BW, BH = 493, 58
ban = Image.new('RGB', (BW * S, BH * S), (255, 255, 255))
fade = grad(BW, BH, [(0, (255, 255, 255)), (0.55, (255, 255, 255)), (1.0, (232, 239, 255))]).resize((BW * S, BH * S), Image.BICUBIC)
ban.paste(fade, (0, 0))
ic = fit(Image.open(kit / '02_App_Icons/master/app.png').convert('RGBA'), 40 * S)
ban.paste(ic, ((BW - 54) * S, 9 * S), ic)
ban = ban.resize((BW, BH), Image.LANCZOS)
ban.save(out / 'banner.png')
