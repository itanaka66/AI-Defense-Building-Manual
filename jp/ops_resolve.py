import re
from opsblk import blocks
s=open('ops_tpl.md',encoding='utf-8').read()
def r(m):
    v,h,n=m.group(1),m.group(2),int(m.group(3))
    lang,b=blocks(v,h,n)[0]
    return f'```{lang}\n{b}\n```'
o=re.sub(r'^\{\{(\d+)\|([^|]+)\|(\d+)\}\}$',r,s,flags=re.M)
open('ops.md','w',encoding='utf-8').write(o)
print(len(re.findall(r'^```\w*$',o,re.M))//1)
