import sys,re
sys.path.insert(0,'/home/claude/k10')
import os; os.chdir('/home/claude/k10')
from dig import blocks
src,dst=sys.argv[1],sys.argv[2]
out=[]
for l in open(src,encoding='utf-8').read().split('\n'):
    m=re.fullmatch(r'\{\{B(\d+)\.(\d+)\.(\d+)\}\}',l.strip())
    if m:
        k,i,n=map(int,m.groups()); lang,b,h=blocks(k,i)[n]
        out.append(f'```{lang}\n{b}\n```')
    else: out.append(l)
open(dst,'w',encoding='utf-8').write('\n'.join(out))
