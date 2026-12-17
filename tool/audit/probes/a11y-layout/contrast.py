import re,sys,itertools
src=open('app/lib/design/tokens.dart').read()
toks={}
for m in re.finditer(r'static const (\w+) = Color\(0xFF([0-9A-F]{6})\)',src): toks[m.group(1)]=m.group(2)
def lum(h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    c=[v/12.92 if v<=0.03928 else ((v+0.055)/1.055)**2.4 for v in c]
    return 0.2126*c[0]+0.7152*c[1]+0.0722*c[2]
def cr(a,b):
    x,y=lum(toks[a]),lum(toks[b]); return (max(x,y)+0.05)/(min(x,y)+0.05)
fg=sys.argv[1].split(','); bg=sys.argv[2].split(',')
for f in fg:
  print(f.ljust(20),' '.join(f'{b[:10]}={cr(f,b):.2f}' for b in bg))
