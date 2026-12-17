import sys
from PIL import Image
out=sys.argv[1]; w=int(sys.argv[2]); files=sys.argv[3:]
ims=[Image.open(f).convert('RGB') for f in files]
ims=[im.resize((w,int(im.height*w/im.width))) for im in ims]
h=max(im.height for im in ims)
s=Image.new('RGB',((w+8)*len(ims),h+0),'white')
for i,im in enumerate(ims): s.paste(im,(i*(w+8),0))
s.save(out)
