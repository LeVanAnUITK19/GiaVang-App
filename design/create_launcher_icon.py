from pathlib import Path
import json
import re
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'mobile' / 'assets' / 'icons'
RES = ROOT / 'mobile' / 'android' / 'app' / 'src' / 'main' / 'res'
OUT.mkdir(parents=True, exist_ok=True)
SCALE = 3
SIZE = 512
N = SIZE * SCALE

def foreground() -> Image.Image:
    image = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    shadow = Image.new('RGBA', image.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    # A compact stack of gold bars, kept within the adaptive-icon safe zone.
    bars = [
        ([(104, 301), (193, 256), (276, 286), (183, 334)], (193, 112, 0, 255)),
        ([(175, 331), (275, 282), (378, 317), (274, 371)], (232, 160, 15, 255)),
        ([(136, 259), (226, 215), (323, 250), (226, 299)], (255, 206, 60, 255)),
    ]
    for points, _ in bars:
        sd.polygon([(x*SCALE, (y+12)*SCALE) for x, y in points], fill=(51, 30, 0, 100))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14*SCALE))
    image.alpha_composite(shadow)
    draw = ImageDraw.Draw(image)
    # Rising price columns behind the bullion mark.
    for x, y, w in [(104, 210, 39), (159, 184, 39), (214, 151, 39), (269, 119, 39)]:
        draw.rounded_rectangle((x*SCALE, y*SCALE, (x+w)*SCALE, 319*SCALE), radius=7*SCALE, fill=(255, 224, 132, 220), outline=(255, 247, 205, 255), width=3*SCALE)
    for points, color in bars:
        pts = [(x*SCALE, y*SCALE) for x, y in points]
        draw.polygon(pts, fill=color, outline=(255, 231, 151, 255), width=3*SCALE)
        # A small highlight on the top face gives the mark a polished, metallic read.
        top = points[:3]
        draw.line([(x*SCALE, y*SCALE) for x, y in top], fill=(255, 247, 199, 255), width=4*SCALE)
    # Upward trend arrow.
    curve = [(104, 211), (143, 196), (183, 177), (222, 154), (260, 129), (296, 100)]
    draw.line([(x*SCALE, y*SCALE) for x, y in curve], fill=(255, 235, 166, 255), width=13*SCALE, joint='curve')
    draw.polygon([(296*SCALE, 100*SCALE), (272*SCALE, 106*SCALE), (292*SCALE, 127*SCALE)], fill=(255, 242, 190, 255))
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)

def full_icon(mark: Image.Image) -> Image.Image:
    image = Image.new('RGBA', (N, N), (120, 60, 0, 255))
    px = image.load()
    for y in range(N):
        for x in range(N):
            glow = max(0, 1 - (((x-N*.28)/(N*.75))**2 + ((y-N*.18)/(N*.78))**2) ** .5)
            t = y / N
            base = (int(179 - 35*t + 34*glow), int(99 - 40*t + 27*glow), int(0 + 6*glow), 255)
            px[x, y] = base
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((15*SCALE, 15*SCALE, (SIZE-15)*SCALE, (SIZE-15)*SCALE), radius=104*SCALE, outline=(255, 223, 134, 210), width=5*SCALE)
    mark = mark.resize((SIZE*SCALE, SIZE*SCALE), Image.Resampling.LANCZOS)
    image.alpha_composite(mark)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)

mark = foreground()
full = full_icon(mark)
(RES / 'drawable-nodpi').mkdir(parents=True, exist_ok=True)
full.save(OUT / 'vang_viet_512.png', optimize=True)
mark.save(RES / 'drawable-nodpi' / 'ic_launcher_foreground.png', optimize=True)
for density, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    folder = RES / f'mipmap-{density}'
    folder.mkdir(parents=True, exist_ok=True)
    full.resize((px, px), Image.Resampling.LANCZOS).save(folder / 'ic_launcher.png', optimize=True)

ios_assets = ROOT / 'mobile' / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
contents = json.loads((ios_assets / 'Contents.json').read_text(encoding='utf-8'))
for item in contents['images']:
    filename = item.get('filename')
    if not filename:
        continue
    match = re.match(r'Icon-App-(\d+(?:\.\d+)?)x\1@([123])x\.png$', filename)
    if match:
        pixels = round(float(match.group(1)) * int(match.group(2)))
    else:
        marketing = re.match(r'Icon-App-(\d+)x\1@1x\.png$', filename)
        if not marketing:
            continue
        pixels = int(marketing.group(1))
    full.resize((pixels, pixels), Image.Resampling.LANCZOS).save(ios_assets / filename, optimize=True)
