"""Доля переведённых строк игры, карт и кампаний против английского оригинала. python3 -I cover.py"""
import json, os, re, zipfile, io, importlib.util
B=os.path.expanduser('~/Code/own/heroes-vcmi-ru/'); M=B+'stage/Герои III.app/Contents/Resources/Data/Mods/'
src=open(B+'work/lang/install.py').read(); ns={'json':json,'re':re}; exec(src[src.index('def loads'):src.index('total = 0')],ns); loads=ns['loads']
def one(root):
    d={}; m=loads(open(root+'/mod.json','rb').read()); r={}
    if os.path.exists(root+'/content.zip'):
        c=zipfile.ZipFile(root+'/content.zip'); r={n.lower():(lambda n=n:c.read(n)) for n in c.namelist()}
    for base,_,fs in os.walk(root):
        rel=os.path.relpath(base,root).lower().split('/')
        if rel[0]=='content':
            for f in fs: r['/'.join(rel[1:]+[f.lower()])]=(lambda p=base+'/'+f:open(p,'rb').read())
    tr=list(m.get('translations') or [])
    lang=m.get('language'); tr+=(m.get(lang) or {}).get('translations') or [] if isinstance(m.get(lang),dict) else []
    for t in tr:
        f=r.get('config/'+t.lower()) or r.get(t.lower())
        if f: d.update({a:b for a,b in loads(f()).items() if isinstance(b,str)})
    return lang,d
def strings(k):
    l,d=one(M+k); extra=[]
    for sub in ('mods','Mods'):
        p=M+k+'/'+sub
        if os.path.isdir(p) and not extra:
            for x in sorted(os.listdir(p)):
                if os.path.exists(p+'/'+x+'/mod.json'):
                    e=one(p+'/'+x)[1]; extra.append(f'{x}:{len(e)}')
                    for a,b in e.items(): d.setdefault(a,b)
    return l,d,extra
ALL={k:strings(k) for k in sorted(os.listdir(M)) if os.path.isdir(M+k) and k not in('vcmi','roe-demo')}
from collections import Counter
ref=ALL['russian-translation'][1]; keys={'игра':[],'карты':[],'кампании':[]}
for x,v in ref.items():
    if re.search('[А-Яа-я]{3}',v): keys['кампании' if x.startswith('map.') and ':' in x.split('.')[1] else 'карты' if x.startswith('map.') else 'игра'].append(x)
eng={}
for x in ref:
    c=Counter(d[1][x].strip() for d in ALL.values() if d[1].get(x)).most_common(1)
    if c and c[0][1]>=3: eng[x]=c[0][0]
print({a:len(b) for a,b in keys.items()},'опознано английских',len(eng))
ui=loads(open(B+'src/Mods/vcmi/Content/config/translations/english.json','rb').read()); out={}
for k,(l,d,extra) in ALL.items():
    r=[100*sum(1 for x in q if d.get(x) and d[x].strip()!=eng.get(x))/max(1,len(q)) for q in keys.values()]
    p=B+f'src/Mods/vcmi/Content/config/translations/{l}.json'; u=loads(open(p,'rb').read()) if os.path.exists(p) and os.path.getsize(p)>5 else {}
    w=100*sum(1 for x in ui if u.get(x))/len(ui); out[k]=(l,*map(round,r),round(w)); print(f'{l:11} игра {r[0]:3.0f}%  карты {r[1]:3.0f}%  кампании {r[2]:3.0f}%  интерфейс VCMI {w:3.0f}%  {extra}')
json.dump(out,open(B+'work/lang/cover.json','w'))
