import sys,json,re
R=json.load(open(sys.argv[1]))
for ep,rows in R.items():
    out=[]
    for r in rows:
        m=re.search(r'\s([0-9]{2,4})\s*$',r['ocr'])
        if m: out.append(f"{r['vers']}:{int(m.group(1))-r['vers']:+d}")
    print(ep,' '.join(out))
