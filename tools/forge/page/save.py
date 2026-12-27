# finished picture -> the project folder, under Roblox's 3 MB
import sys,os
from PIL import Image
i=Image.open(sys.argv[1]).convert('RGB');o=sys.argv[2]
if o.endswith('.png'): i.save(o,optimize=True)
else:
    for q in(95,92,88,84):
        i.save(o,quality=q,subsampling=0,optimize=True)
        if os.path.getsize(o)<2.8e6: break
print(o,i.size,os.path.getsize(o)//1024,'KB')
