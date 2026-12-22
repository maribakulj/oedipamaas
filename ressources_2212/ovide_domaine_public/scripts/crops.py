"""usage: python3 -I crops.py lat.json brut_img crop_dir : rogne chaque page au bloc de vers."""
import sys,json
from PIL import Image
js,src,dst=sys.argv[1:4]
R=json.load(open(js));pages={}
for ep,rows in R.items():
    for r in rows:
        if r['score']>=0.75: pages.setdefault(r['p'],[]).append(r)
for p,rs in sorted(pages.items()):
    im=Image.open(f'{src}/mag_{p}.jpg'); W,H=rs[0]['box'][4],rs[0]['box'][5]
    sy=im.height/H
    y0=max(0,int(min(r['box'][1] for r in rs)*sy)-70); y1=min(im.height,int(max(r['box'][3] for r in rs)*sy)+45)
    c=im.crop((0,y0,im.width,y1)); c=c.resize((760,int(c.height*760/c.width)),Image.LANCZOS).convert('L')
    c.save(f'{dst}/p{p}.png')
print(len(pages),sorted(pages))
