import sys,re;sys.path.insert(0,'/home/claude/k10')
from dig import blocks
def B(ref):
    k,i,n=ref.split('.'); l,b,h=blocks(k,int(i))[int(n)]; return f'```{l}\n{b}\n```'
def fill(text): return re.sub(r'\{\{B([\d.]+)\}\}',lambda m:B(m.group(1)),text)
def renum(s):
    c=[0]
    def f(m):
        r=f'⟦C{c[0]}⟧'; c[0]+=1; return r
    return re.sub(r'⟦(C\d+|NEW)⟧',f,s)
