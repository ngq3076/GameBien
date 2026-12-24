"""Vẽ bản đồ Vùng 1 có tên ô và hướng nước chảy, để người thiết kế xem: docs/features/ban-do/vung-1.jpg

    python art/zone_1/draw_map.py
"""
import json, math, pathlib
from PIL import Image, ImageDraw, ImageEnhance, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
zone = json.loads((ROOT / "game/data/zone_1.json").read_text(encoding="utf-8")); areas = {a["id"]: a for a in zone["areas"]}
K = 1920 / zone["size"][0]
image = Image.open(ROOT / "game/art/zone_1/floor_light.webp").convert("RGB").resize((1920, round(zone["size"][1] * K)), Image.LANCZOS)
image = ImageEnhance.Brightness(image).enhance(1.55); draw = ImageDraw.Draw(image, "RGBA")
font = ImageFont.truetype(str(ROOT / "game/art/fonts/BeVietnamPro-Regular.ttf"), 25)


def path(p, q, n=40):
    """Cùng công thức đường cong với game/ui/water.gd."""
    a, b = sorted((p, q)); bend = ((sum(map(ord, a + b)) % 7) - 3) / 3 * .13
    (ax, ay), (bx, by) = areas[a]["at"], areas[b]["at"]; mx, my = (ax + bx) / 2 - (by - ay) * bend, (ay + by) / 2 + (bx - ax) * bend
    pts = [((1 - t) ** 2 * ax + 2 * (1 - t) * t * mx + t * t * bx, (1 - t) ** 2 * ay + 2 * (1 - t) * t * my + t * t * by) for t in (i / n for i in range(n + 1))]
    return [(x * K, y * K) for x, y in (pts if a == p else pts[::-1])]


for a in areas.values():
    for b in a["links"]:
        if a["id"] < b and areas[b]["flows_to"] != a["id"] and a["flows_to"] != b:
            line = path(a["id"], b)
            for i in range(4, 36, 3): draw.line(line[i:i + 2], fill=(200, 235, 240, 120), width=2)
for a in areas.values():
    if not a["flows_to"]: continue
    line = path(a["id"], a["flows_to"])[9:31]; draw.line(line, fill=(110, 225, 255, 235), width=5, joint="curve")
    (x0, y0), (x1, y1) = line[-4], line[-1]; ang = math.atan2(y1 - y0, x1 - x0)
    draw.polygon([(x1 + 17 * math.cos(ang), y1 + 17 * math.sin(ang))] + [(x1 + 15 * math.cos(ang + s), y1 + 15 * math.sin(ang + s)) for s in (2.3, -2.3)], fill=(110, 225, 255, 245))
packs = {h["home"]: h["size"] for h in zone["hunters"]}
for a in areas.values():
    x, y = a["at"][0] * K, a["at"][1] * K; text = a["name"]; w = draw.textlength(text, font=font)
    draw.rounded_rectangle((x - w / 2 - 12, y - 19, x + w / 2 + 12, y + 19), 9, fill=(3, 16, 24, 205)); draw.text((x, y), text, font=font, fill=(255, 205, 125) if a["id"] in (zone["start"], zone["nest"]) else (235, 248, 250), anchor="mm")
    for i in range(a["prey"]): draw.ellipse((x - 9 * a["prey"] + 20 * i, y + 25, x - 9 * a["prey"] + 20 * i + 13, y + 38), fill=(110, 255, 170))
    if a["id"] in packs: draw.text((x, y + 36), f"Bầy Mút {packs[a['id']]} con", font=font.font_variant(size=20), fill=(255, 120, 110), anchor="mm", stroke_width=3, stroke_fill=(20, 4, 6))
    if a["id"] in zone["locked"]: draw.text((x, y + 36), "khóa", font=font.font_variant(size=20), fill=(255, 190, 120), anchor="mm", stroke_width=3, stroke_fill=(10, 8, 4))
image.save(ROOT / "docs/features/ban-do/vung-1.jpg", quality=86); print("xong")
