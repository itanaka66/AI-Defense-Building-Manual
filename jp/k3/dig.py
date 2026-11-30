import json,re,hashlib,sys
import os
d=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'raw/conv207-289.json')))
d.pop('232.5',None)
for _v in d.values():
    for _m in _v['msgs']: _m['t']=_m['t'].replace('it1966@gmail.com','test@gmail.com')
FB=re.compile(r'```([^\n]*)\n(.*?)\n```',re.S)
def clean(t): return re.sub(r'\n---\n\n必要であれば[\s\S]*$','',t).strip()
def keep(msgs):
    k=set();i=0
    while i<len(msgs):
        if msgs[i]['r']!='assistant': i+=1; continue
        j=i
        while j<len(msgs) and msgs[j]['r']=='assistant': j+=1
        run=list(range(i,j))
        for x in run:
            cx=clean(msgs[x]['t'])
            if not any(y!=x and ((len(clean(msgs[y]['t']))>len(cx) and cx in clean(msgs[y]['t'])) or (clean(msgs[y]['t'])==cx and y>x)) for y in run): k.add(x)
        i=j
    return k
def blocks(k,i):
    t=d[str(k)]['msgs'][i]['t']; out=[]
    for n,m in enumerate(FB.finditer(t)):
        b=m.group(2); out.append((m.group(1).split()[0] if m.group(1).strip() else '',b,hashlib.sha256(b.encode()).hexdigest()[:16]))
    return out
