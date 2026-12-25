# Fetch a GitHub source tree file by file (each small file retries alone, so cuts cost little).
import sys,json,os,time,hashlib,urllib.request,urllib.parse
from concurrent.futures import ThreadPoolExecutor
repo,ref,out,*skip=sys.argv[1:]
def get(u,n=40):
    for i in range(n):
        try: return urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'curl/8'}),timeout=20).read()
        except Exception as e: err=e; time.sleep(1)
    raise err
t=json.loads(get(f'https://api.github.com/repos/{repo}/git/trees/{ref}?recursive=1')); assert not t['truncated']
fs=[f for f in t['tree'] if f['type']=='blob' and not f['path'].startswith(tuple(skip) or ('\0',))]
print(len(fs),'files',sum(f['size'] for f in fs)//10**6,'MB',flush=True)
def one(f):
    p=os.path.normpath(os.path.join(out,f['path'])); assert p.startswith(os.path.normpath(out)+os.sep)
    ok=lambda b: hashlib.sha1(b'blob %d\0'%len(b)+b).hexdigest()==f['sha']
    if os.path.isfile(p) and ok(open(p,'rb').read()): return 0
    for _ in range(5):
        b=get(f'https://raw.githubusercontent.com/{repo}/{ref}/'+urllib.parse.quote(f['path']))
        if ok(b): break
    else: return 1
    os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'wb').write(b)
    if f['mode']=='100755': os.chmod(p,0o755)
    return 0
with ThreadPoolExecutor(16) as ex: bad=sum(ex.map(one,fs))
print('bad',bad)
