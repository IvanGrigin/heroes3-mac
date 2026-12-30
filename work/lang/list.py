import json,os,subprocess,concurrent.futures as cf,sys
d=json.load(open(os.path.expanduser('~/Downloads/GameDMG/.vcmi/mods.json')))['availableMods']
L={k:v for k,v in d.items() if k.endswith('-translation') or k=='vcmi-mod-ce-ukr'}
def get(u): return subprocess.run(['curl','--proto','=https','-sfL','-m','25',u],capture_output=True).stdout
def one(kv):
    k,v=kv
    mod=v if isinstance(v,str) else v['mod']
    raw=get(mod)
    try: m=json.loads(raw)
    except Exception as e: return (k,None,None,0,'mod.json не прочитан')
    url=(v.get('download') if isinstance(v,dict) else None) or m.get('download') or mod.rsplit('/',1)[0]+f"/{k}-vcmi-{mod.split('/')[-2]}.zip"
    h=subprocess.run(['curl','--proto','=https','-sIL','-m','25','-o','/dev/null','-w','%{http_code} %header{content-length}',url],capture_output=True,text=True).stdout.split()
    return (k,m,url,int(h[1]) if len(h)>1 and h[0]=='200' else 0,'')
with cf.ThreadPoolExecutor(8) as ex: R=list(ex.map(one,L.items()))
out={}
for k,m,u,s,e in sorted(R,key=lambda r:-r[3]):
    if m is None: print(k,e); continue
    out[k]={'url':u,'size':s,'mod':m}
    print(f"{s/2**20:7.1f} МБ {k:26} v{m.get('version')} язык={m.get('language')} тип={m.get('modType')} совм={json.dumps(m.get('compatibility'))} зависит={m.get('depends')} переводы={len(m.get('translations') or [])}")
print('всего МБ',sum(v['size'] for v in out.values())/2**20,len(out))
json.dump(out,open('list.json','w'),ensure_ascii=False)
