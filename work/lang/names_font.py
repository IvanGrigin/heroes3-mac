"""Маленький шрифт только с названиями языков, которых нет в шрифте игры; высота строки как у Noto Serif."""
from fontTools import subset
from fontTools.ttLib import TTFont
import os
B=os.path.expanduser('~/Code/own/heroes-vcmi-ru/')
D=B+'src/Mods/vcmi/Content/Data/'; base=TTFont(D+'NotoSerif-Bold.ttf')
import re
src=open(B+'src/lib/texts/Languages.h',encoding='utf-8').read()
names=re.findall(r'\{ "\w+",\s*"[^"]+",\s*"([^"]+)"',src); text=''.join(names)
missing=sorted({c for c in text if ord(c) not in base.getBestCmap() and c.strip()}); print(len(names),'названий, нет в шрифте игры:',''.join(missing))
o=subset.Options(); o.layout_features=[]; o.name_IDs=[0,1,2,3,4,5,6,13,14]; o.notdef_outline=True
f=TTFont(B+'work/lang/fonts/NotoSerifCJKsc-Bold.otf'); s=subset.Subsetter(o); s.populate(text=''.join(missing)); s.subset(f)
k=f['head'].unitsPerEm/base['head'].unitsPerEm
f['hhea'].ascent=round(base['hhea'].ascent*k); f['hhea'].descent=round(base['hhea'].descent*k); f['hhea'].lineGap=0
f['OS/2'].sTypoAscender=f['hhea'].ascent; f['OS/2'].sTypoDescender=f['hhea'].descent; f['OS/2'].sTypoLineGap=0; f['OS/2'].usWinAscent=f['hhea'].ascent; f['OS/2'].usWinDescent=-f['hhea'].descent
f.save(D+'NotoSerifCJK-LanguageNames.ttf'); got=TTFont(D+'NotoSerifCJK-LanguageNames.ttf').getBestCmap(); assert all(ord(c) in got for c in missing); print('размер',os.path.getsize(D+'NotoSerifCJK-LanguageNames.ttf'))
