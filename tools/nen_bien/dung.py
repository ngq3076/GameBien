"""Gộp ảnh cho đáy biển: shader chỉ được dùng nhiều nhất bảy ảnh (L-029), nên ảnh nhỏ phải ở chung.

    python tools/nen_bien/dung.py

- game/art/water/ground.png: bốn bản đồ xếp chồng từ trên xuống, mỗi cái 960 × 540.
  Dòng nước (flow), đất loại một (cát, rạn, rừng tảo), đất loại hai (hang, nước mở, máng nước), vũng và lối đi.
  Lớp cuối tính từ chỗ đứng và lối nối trong zone_1.json: vũng và lối thì sáng, vách đá quanh đó thì tối.
- game/art/water/dust.png: đỏ là bụi biển, lục là gợn cát.
"""
import json
import pathlib

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = pathlib.Path(__file__).resolve().parent
GAME = HERE.parents[1] / "game"
WIDE, HIGH = 960, 540


def glades():
    """Vũng và lối đi: vẽ vòng tròn và đường nối, rồi làm nhòe hai cỡ cho mép tan vào bóng tối."""
    board = json.loads((GAME / "data" / "zone_1.json").read_text(encoding="utf-8"))
    k = WIDE / board["size"][0]
    spots = {area["id"]: area for area in board["areas"]}
    image = Image.new("L", (WIDE, HIGH))
    pen = ImageDraw.Draw(image)
    at = {name: (area["at"][0] * k, area["at"][1] * k) for name, area in spots.items()}
    for name, area in spots.items():
        for other in area["links"]:
            pen.line([at[name], at[other]], fill=130, width=34)
    for name, area in spots.items():
        (x, y), r = at[name], area["radius"] * k * 1.05
        pen.ellipse([x - r, y - r, x + r, y + r], fill=235)
    near, wide = (image.filter(ImageFilter.GaussianBlur(size)).point(lambda v: round(v * 0.6)) for size in (26, 60))
    return ImageChops.add(near, wide)


ground = Image.new("RGB", (WIDE, HIGH * 4))
for i, name in enumerate(("flow.png", "terrain_a.webp", "terrain_b.webp")):
    ground.paste(Image.open(HERE / name).convert("RGB"), (0, HIGH * i))
ground.paste(Image.merge("RGB", [glades()] * 3), (0, HIGH * 3))
ground.save(GAME / "art" / "water" / "ground.png")

dust = Image.open(HERE / "dust.png").convert("L")
ripple = Image.open(HERE / "sand_ripple.webp").convert("RGB").getchannel(0)
tiled = Image.new("L", dust.size)
for x in range(0, dust.width, ripple.width):
    for y in range(0, dust.height, ripple.height):
        tiled.paste(ripple, (x, y))
Image.merge("RGB", (dust, tiled, Image.new("L", dust.size))).save(GAME / "art" / "water" / "dust.png")
