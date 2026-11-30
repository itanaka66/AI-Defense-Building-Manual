import re,hashlib,sys
H={}
for l in open('/home/claude/kohen/hashes.txt'):
    i,h=l.split(); H.setdefault(h,i)
s=open(sys.argv[1],encoding='utf-8').read()
bl=re.findall(r'```(\w*)\n(.*?)\n```',s,re.S)
ok=0
for n,(lang,b) in enumerate(bl):
    h=hashlib.sha256(b.encode()).hexdigest()[:16]
    if h in H: ok+=1
    else: print('NG',n,lang,b.split('\n')[0][:80], len(b.split('\n')))
print(f'{ok}/{len(bl)} matched')
