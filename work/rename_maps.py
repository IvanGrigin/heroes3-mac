"""Имена карт после hcopy: подчёркивания обратно в пробелы, иначе движок не найдёт перевод.
python3 -I work/rename_maps.py <папка Maps> <maps.json русского пакета>"""
import json, os, re, sys
maps, tr = sys.argv[1:3]
s = re.sub(r'(?m)^\s*//.*$', '', open(tr, encoding='utf-8-sig').read())
keys = {k.split('.')[1] for k in json.loads(re.sub(r',(\s*[}\]])', r'\1', s), strict=False) if k.startswith('map.')}
norm = lambda x: re.sub(r'[^a-z0-9]', '', x.lower())
by = {norm(k): k for k in keys}
by['heroesofmightnotmagica'] = 'heroes of might not magic allied'  # на диске Mac имя обрезано до 31 знака
for f in os.listdir(maps):
    base, ext = f.rsplit('.', 1); key = by.get(norm(base))
    if key and base.lower() != key:
        new = base.replace('_', ' ') if base.replace('_', ' ').lower() == key else key
        assert not os.path.exists(f'{maps}/{new}.{ext}'); os.rename(f'{maps}/{f}', f'{maps}/{new}.{ext}')
print('без перевода:', [f for f in os.listdir(maps) if f.rsplit('.', 1)[0].lower() not in keys])
