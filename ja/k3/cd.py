# compact digest: AI msgs first N chars of prose (code->markers), user msgs first M chars
import subprocess,sys,re
from dig import *
a,b=int(sys.argv[1]),int(sys.argv[2]); N=int(sys.argv[3]) if len(sys.argv)>3 else 500; M=int(sys.argv[4]) if len(sys.argv)>4 else 100
st=sys.argv[5] if len(sys.argv)>5 else None
on = st is None
for k in range(a,b+1):
    ms=d[str(k)]['msgs'];K=keep(ms)
    for i,m in enumerate(ms):
        if not on and f'{k}:{i}'==st: on=True
        if not on: continue
        t=m['t']
        if m['r']=='user':
            t=re.sub(r'\s+',' ',t); print(f'[{k}:{i}]U {t[:M]}'); continue
        if i not in K: continue
        n=[0]
        def r(mm):
            bb=mm.group(2); s=f'⟦B{k}.{i}.{n[0]}:{bb.count(chr(10))+1}L⟧'; n[0]+=1; return s
        t=FB.sub(r,clean(t)); t=re.sub(r'<[^>]+>','',t); t=re.sub(r'\s+',' ',t)
        blks=re.findall(r'⟦B[^⟧]+⟧',t)
        print(f'[{k}:{i}]A {t[:N]}'+(' …'+' '.join(blks) if blks and blks[-1] not in t[:N] else ''))
