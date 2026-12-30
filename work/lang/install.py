"""Раскладывает скачанные пакеты перевода в приложение и печатает, что в них есть. python3 -I install.py"""
import json, os, re, sys, zipfile, io
B = os.path.expanduser('~/Code/own/heroes-vcmi-ru/'); APP = B + 'stage/Герои III.app/Contents/Resources/Data/'
L = json.load(open(B + 'work/lang/list.json'))
OK = {'json','txt','md','wav','ogg','mp3','flac','fnt','ttf','otf','ttc','bmp','png','jpg','jpeg','pcx','def','smk','bik','ogv','webm','mp4','h3c','h3m','lod','snd','vid','msk','msg','gif','tga','pal','zip','xls','svg'}
maps = {f.rsplit('.',1)[0].lower() for f in os.listdir(APP + 'Maps')}
def loads(b):
    s = b.decode('utf-8-sig', 'replace'); out=[]; i=0; q=False
    while i < len(s):
        c = s[i]
        if q:
            out.append(c)
            if c == '\\': i += 1; out.append(s[i])
            elif c == '"': q = False
        elif c == '"': q = True; out.append(c)
        elif s.startswith('//', i):
            while i < len(s) and s[i] != '\n': i += 1
            continue
        else: out.append(c)
        i += 1
    return json.loads(re.sub(r',(\s*[}\]])', r'\1', ''.join(out)), strict=False)
total = 0
for k, v in sorted(L.items()):
    dst = APP + 'Mods/' + k
    if k == 'russian-translation':
        files = {'mod.json': open(dst+'/mod.json','rb').read(), 'content.zip': open(dst+'/content.zip','rb').read()}
    else:
        p = B + f'work/lang/zip/{k}.zip'
        if not os.path.exists(p) or os.path.getsize(p) != v['size'] or os.path.exists(p + '.aria2'): print('ЕЩЁ НЕТ', k); continue
        z = zipfile.ZipFile(p); names = [n for n in z.namelist() if not n.endswith('/')]
        root = min((n for n in names if n.endswith('mod.json')), key=len)[:-len('mod.json')]
        files = {n[len(root):]: z.read(n) for n in names if n.startswith(root) and 'screenshots/' not in n.lower()}
    mod = loads(files['mod.json'])
    assert mod.get('modType') == 'Translation' and mod['language'] == v['mod']['language'], k
    inner = {}
    if 'content.zip' in files:
        c = zipfile.ZipFile(io.BytesIO(files['content.zip'])); assert c.testzip() is None, k
        inner = {n: (lambda n=n: c.read(n)) for n in c.namelist() if not n.endswith('/')}
    else: inner = {n.split('/',1)[1]: (lambda n=n: files[n]) for n in files if n.lower().startswith('content/')}
    odd = sorted({n for n in list(files) + list(inner) if n.rsplit('.',1)[-1].lower() not in OK and not os.path.basename(n).startswith(('.', 'LICENSE', 'README')) or '..' in n.split('/') or n.startswith('/') or 'script' in n.lower()})
    low = {n.lower(): f for n, f in inner.items()}
    mk = set(); keys = 0
    for t in mod.get('translations') or []:
        f = low.get('config/' + t.lower()) or low.get(t.lower())
        if not f: print('  нет файла', t); continue
        try: d = loads(f())
        except Exception as e: print('  не разобран', t, e); continue
        keys += len(d); mk |= {x.split('.')[1] for x in d if x.startswith('map.') and x.count('.') > 1}
    voice = sum(n.startswith('sounds/') and 'chronicles' not in n for n in low)
    fonts = sorted(os.path.basename(n) for n in low if n.endswith(('.ttf','.otf','.ttc')))
    menu = any(n.startswith('data/mainmenu') or 'gtnewg' in n or 'mmenung' in n for n in low)
    if k != 'russian-translation':
        for n, b in files.items():
            q = os.path.join(dst, n); os.makedirs(os.path.dirname(q), exist_ok=True); open(q, 'wb').write(b)
    total += sum(map(len, files.values()))
    print(f"{mod['language']:11} строк {keys:6}  карт {len(maps & mk):3}/{len(maps)}  звуков {voice:3}  меню {'да ' if menu else 'нет'} шрифты {fonts} {'НЕОБЫЧНОЕ ' + str(odd[:5]) if odd else ''}")
print('всего МБ', total // 2**20)
