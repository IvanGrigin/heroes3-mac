"""Фон окна образа: стрелка от игры к папке «Программы». Пишет dmg/background.png и @2x."""
from PIL import Image, ImageDraw, ImageFont
import os
D = os.path.dirname(os.path.abspath(__file__)); W, H, K = 660, 420, 2
F = D + '/../src/Mods/vcmi/Content/Data/NotoSerif-Bold.ttf'
im = Image.new('RGB', (W*K, H*K)); d = ImageDraw.Draw(im)
for y in range(H*K):
    t = y/(H*K); d.line([(0, y), (W*K, y)], fill=(int(250-22*t), int(240-30*t), int(220-42*t)))
def text(y, s, size, color): d.text((W*K/2, y*K), s, font=ImageFont.truetype(F, size*K), fill=color, anchor='mm')
text(44, 'Герои Меча и Магии III', 25, (92, 45, 20))
text(76, 'Перетащите игру в папку «Программы»  ·  Drag the game to Applications', 12, (110, 75, 45))
a = (165, 95, 35); y = 200*K
d.rounded_rectangle([270*K, y-6*K, 365*K, y+6*K], 5*K, fill=a); d.polygon([(360*K, y-20*K), (395*K, y), (360*K, y+20*K)], fill=a)
im.save(D + '/background@2x.png', dpi=(144, 144)); im.resize((W, H), Image.LANCZOS).save(D + '/background.png', dpi=(72, 72))
