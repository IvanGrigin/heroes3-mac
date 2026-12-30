#!/bin/zsh
# Докачивает пакеты из urls.txt и сверяет размер и целостность архивов
cd ${0:A:h}
xargs -P 8 -n 2 sh -c '[ -s "$1.ok" ] || { curl --proto =https -fsSL --retry 3 -o "$1" "$0" && echo ok > "$1.ok" || echo "ошибка $1"; }' < urls.txt
python3 -I - <<'P'
import json,os,zipfile
b=os.path.expanduser('~/Code/own/heroes-vcmi-ru/work/lang/'); bad=[]
L=json.load(open(b+'list.json'))
for k,v in L.items():
    p=b+f'zip/{k}.zip'
    if k=='russian-translation': continue
    if not (os.path.exists(p) and os.path.getsize(p)==v['size'] and zipfile.ZipFile(p).testzip() is None): bad.append(k)
print('пакетов',len(L)-1,'плохих',len(bad),bad)
P
