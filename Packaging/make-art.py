from PIL import Image, ImageDraw, ImageFont, ImageFilter
from pathlib import Path

root = Path(__file__).resolve().parent.parent
font_bold = '/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf'
font_regular = '/System/Library/Fonts/Supplemental/Arial.ttf'

size = 1024
im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
ImageDraw.Draw(shadow).rounded_rectangle((75, 88, 950, 960), radius=196, fill=(15, 30, 48, 58))
im.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(35)))

paper = Image.new('RGBA', (size, size), (0, 0, 0, 0))
for y in range(72, 944):
    t = (y - 72) / 872
    c = int(255 - 12 * t)
    ImageDraw.Draw(paper).line((72, y, 944, y), fill=(c, c + (0 if c == 255 else 1), 255, 255))
mask = Image.new('L', (size, size))
ImageDraw.Draw(mask).rounded_rectangle((72, 72, 944, 944), radius=190, fill=255)
paper.putalpha(mask)
im.alpha_composite(paper)
d = ImageDraw.Draw(im)
d.rounded_rectangle((72, 72, 944, 944), radius=190, outline=(35, 42, 50, 255), width=22)
d.arc((100, 98, 916, 914), 205, 325, fill=(255, 255, 255, 210), width=18)
for x2, y in ((804, 267), (675, 444), (765, 621)):
    d.rounded_rectangle((208, y, x2, y + 96), radius=16, fill=(25, 28, 32, 255))
    d.line((226, y + 9, x2 - 18, y + 9), fill=(75, 80, 84, 255), width=4)
d.ellipse((739, 747, 832, 840), fill=(232, 83, 60, 255))
d.ellipse((759, 765, 780, 786), fill=(255, 183, 166, 245))
iconset = root / 'ScreenVeil' / 'AppIcon.iconset'
for pt in (16, 32, 128, 256, 512):
    im.resize((pt, pt), Image.Resampling.LANCZOS).save(iconset / f'icon_{pt}x{pt}.png')
    im.resize((pt*2, pt*2), Image.Resampling.LANCZOS).save(iconset / f'icon_{pt}x{pt}@2x.png')

W, H = 760, 500
bg = Image.new('RGB', (W, H), (251, 249, 241))
d = ImageDraw.Draw(bg)
d.rounded_rectangle((22, 20, 738, 480), radius=30, outline=(224, 221, 211), width=2)
d.text((53, 48), 'dox off', font=ImageFont.truetype(font_bold, 40), fill=(35, 35, 33))
d.rounded_rectangle((53, 111, 165, 135), radius=12, fill=(255, 225, 212))
d.text((67, 116), 'FOR MAC', font=ImageFont.truetype(font_bold, 11), fill=(210, 73, 49))
d.text((53, 160), 'A private view for public moments.', font=ImageFont.truetype(font_regular, 22), fill=(65, 64, 60))
d.text((53, 207), 'Drag the app to Applications', font=ImageFont.truetype(font_bold, 27), fill=(35, 35, 33))
d.line((320, 332, 445, 332), fill=(233, 87, 61), width=8)
d.polygon([(445, 332), (416, 309), (416, 355)], fill=(233, 87, 61))
d.text((63, 444), 'Keep the secrets. Share the window.', font=ImageFont.truetype(font_regular, 15), fill=(115, 111, 105))
bg.save(root / 'Packaging' / 'dmg-background.png')
