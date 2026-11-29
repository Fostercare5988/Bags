"""The Bags icon: a sack, its neck tied.

Run from the addon folder: python -B .dev/make_icon.py media/Bags-Icon.tga [preview folder]
(Pillow). It writes a 64x64 32-bit TGA, as the 1.12 client reads; with a
preview folder, two enlarged PNGs to look at. The look is the family's
(ActionBars' first): a dark round backdrop, the addons' orange, the part that
matters lit."""
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 256
ORANGE, ORANGE_HI, ORANGE_LO = (255, 158, 56), (255, 214, 150), (178, 110, 39)
DIM, DIM_HI, DIM_LO = (120, 92, 66), (170, 140, 110), (84, 64, 46)
BLACK = (0, 0, 0, 255)


def bag(d, g):  # a sack, its neck tied and the top flared
    d.ellipse((44, 92, 212, 222), fill=BLACK)
    d.ellipse((50, 98, 206, 216), fill=ORANGE)
    d.chord((50, 98, 206, 216), 20, 160, fill=ORANGE_LO)     # shade at the bottom
    d.ellipse((74, 118, 112, 150), fill=ORANGE_HI)            # shine
    g.ellipse((50, 98, 206, 216), fill=(255, 158, 56, 110))
    d.polygon([(100, 104), (106, 78), (150, 78), (156, 104)], fill=BLACK)   # neck
    d.polygon([(106, 102), (110, 82), (146, 82), (150, 102)], fill=ORANGE_LO)
    d.polygon([(76, 40), (112, 76), (144, 76), (180, 40), (150, 54), (128, 38), (106, 54)], fill=BLACK)  # top flare
    d.polygon([(86, 48), (114, 72), (142, 72), (170, 48), (148, 60), (128, 46), (108, 60)], fill=ORANGE)
    d.rounded_rectangle((90, 72, 166, 90), radius=8, fill=BLACK)          # the tie
    d.rounded_rectangle((94, 75, 162, 87), radius=6, fill=DIM_HI)


def render(draw):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(img).ellipse((6, 6, S - 6, S - 6), fill=(12, 10, 8, 235))
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw(ImageDraw.Draw(layer), ImageDraw.Draw(glow))
    out = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(10)))
    out = Image.alpha_composite(out, layer)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse((6, 6, S - 6, S - 6), fill=255)
    out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", (S, S), 0), mask))
    return out.resize((64, 64), Image.LANCZOS)


small = render(bag)
small.save(sys.argv[1])
if len(sys.argv) < 3:
    sys.exit()
from pathlib import Path
out_dir = Path(sys.argv[2])
small.resize((256, 256), Image.NEAREST).save(out_dir / "preview_big.png")
# What the minimap shows: 20x20 on a green map.
bg = Image.new("RGBA", (40, 40), (90, 110, 80, 255))
bg.alpha_composite(small.resize((20, 20), Image.LANCZOS), (10, 10))
bg.resize((160, 160), Image.NEAREST).save(out_dir / "preview_minimap.png")
