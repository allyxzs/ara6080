#!/usr/bin/env python3
"""Generate assets/print.png, assets/demo.gif and assets/logo.svg (PIL)."""
import json, os
from PIL import Image, ImageDraw, ImageFont
CFG = json.loads(open(os.path.join(os.path.dirname(__file__), "config.json")).read())
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def font(sz, bold=False):
    p = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    return ImageFont.truetype(p, sz) if os.path.exists(p) else ImageFont.load_default()
def hx(c): return tuple(int(c[i:i+2], 16) for i in (1, 3, 5))
ACC, BG, CARD, MUT = hx(CFG["palette"]), (11, 15, 20), (24, 30, 38), (167, 179, 192)
def deco(d, W, H, lay):
    if lay == "mapgrid":
        for x in range(60, W, 90):
            for y in range(190, H - 60, 90): d.ellipse([x, y, x + 8, y + 8], fill=ACC + (90,))
    elif lay == "calendar":
        for i in range(7):
            for j in range(3): d.rounded_rectangle([W - 330 + i * 42, 52 + j * 34, W - 298 + i * 42, 78 + j * 34], 6, outline=ACC + (130,))
    elif lay == "timeline":
        d.line([52, 180, 52, H - 70], fill=ACC, width=5)
        for y in range(220, H - 90, 110): d.ellipse([40, y, 64, y + 24], outline=ACC, width=5)
    elif lay == "directory":
        for j in range(5): d.rounded_rectangle([W - 300, 46 + j * 24, W - 70, 60 + j * 24], 7, fill=ACC + (70 + j * 30,))
    elif lay == "shelf":
        for j in range(3): d.rectangle([W - 320, 96 + j * 26, W - 60, 102 + j * 26], fill=ACC + (160,))
    elif lay == "board":
        for i in range(4): d.rounded_rectangle([W - 380 + i * 82, 44, W - 312 + i * 82, 140], 12, outline=ACC + (150,), width=3)
    elif lay == "pipeline":
        for i in range(4):
            x = W - 380 + i * 86
            d.rounded_rectangle([x, 66, x + 58, 116], 10, outline=ACC + (170,), width=3)
            if i < 3: d.polygon([(x + 62, 84), (x + 80, 91), (x + 62, 98)], fill=ACC)
    elif lay == "ledger":
        for y in range(200, H - 60, 44): d.line([40, y, W - 40, y], fill=ACC + (60,), width=2)
    elif lay == "catalog":
        for i in range(3): d.rounded_rectangle([W - 330 + i * 92, 44, W - 252 + i * 92, 138], 14, outline=ACC + (150,), width=3)
    elif lay == "wallet":
        d.rounded_rectangle([W - 330, 40, W - 60, 142], 22, outline=ACC, width=4)
        d.ellipse([W - 120, 82, W - 92, 110], fill=ACC)
def frame(W, H, frac):
    im = Image.new("RGB", (W, H), BG); d = ImageDraw.Draw(im, "RGBA")
    lay = CFG["layout"]
    for k in range(22):
        r = 30 + k * 28
        d.ellipse([W - r, -r // 2, W + r, r], outline=ACC + (22,))
    deco(d, W, H, lay)
    x0 = 84 if lay == "timeline" else 36
    d.rounded_rectangle([x0, 32, W - 36, 158], 26, fill=CARD)
    d.text((x0 + 24, 48), "ARA %d - CRYSTAL" % CFG["n"], font=font(20, True), fill=ACC)
    d.text((x0 + 24, 78), CFG["name"][:42], font=font(36, True), fill=(244, 246, 248))
    d.text((x0 + 24, 124), CFG["function"][:72], font=font(18), fill=MUT)
    vals, outs = CFG["result"], CFG["outputs"]
    big = vals[0] * frac
    d.rounded_rectangle([x0, 178, W - 36, 330], 26, fill=CARD)
    s = ("%.2f" % big).rstrip("0").rstrip(".")
    d.text((x0 + 28, 198), outs[0][:52], font=font(20), fill=MUT)
    d.text((x0 + 28, 230), s, font=font(72, True), fill=ACC)
    cols = 2 if lay in ("mapgrid", "directory", "pipeline", "catalog", "wallet") else 4
    if lay in ("timeline", "ledger"): cols = 1
    rows = 4 // cols
    area_w = W - 36 - x0
    cw = (area_w - (cols - 1) * 12) // cols
    ch = min(118, (H - 48 - 352 - (rows - 1) * 12) // rows)
    mx = max(abs(v) for v in vals) or 1
    for j in range(4):
        x = x0 + (j % cols) * (cw + 12); y = 352 + (j // cols) * (ch + 12)
        if y + ch > H - 48: ch = H - 48 - y
        d.rounded_rectangle([x, y, x + cw, y + ch], 18, fill=CARD)
        d.text((x + 16, y + 12), outs[j][:30], font=font(15), fill=MUT)
        d.text((x + 16, y + (26 if ch < 80 else 38)), "%.2f" % (vals[j] * frac), font=font(22 if ch < 80 else 28, True), fill=(244, 246, 248))
        by = y + ch - 9 if ch < 80 else y + ch - 24
        d.rounded_rectangle([x + 16, by, x + cw - 16, by + (5 if ch < 80 else 10)], 5, fill=(50, 58, 68))
        w = int((cw - 32) * min(abs(vals[j]) / mx, 1) * frac)
        d.rounded_rectangle([x + 16, by, x + 16 + max(w, 4), by + (5 if ch < 80 else 10)], 5, fill=ACC)
    d.text((x0, H - 36), "127.0.0.1:%d - EN/PT/ES - local-first" % CFG["port"], font=font(17), fill=MUT)
    return im
os.makedirs(os.path.join(ROOT, "assets"), exist_ok=True)
frame(1200, 675, 1.0).resize((820, 460)).save(os.path.join(ROOT, "assets/print.png"))
frames = [frame(1200, 675, 0.15 + 0.85 * k / 7).resize((640, 360)) for k in range(8)]
frames[0].save(os.path.join(ROOT, "assets/demo.gif"), save_all=True, append_images=frames[1:], duration=180, loop=0)
open(os.path.join(ROOT, "assets/logo.svg"), "w").write(CFG["logo_svg"])
print("assets ok", CFG["n"])
