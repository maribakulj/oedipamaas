"""usage: python3 -I draft.py lat.json draft.tsv : texte OCR nettoyé (marge ôtée), une ligne par vers."""
import sys,json,re
R=json.load(open(sys.argv[1]))
def clean(s):
    s=re.sub(r'\s+',' ',s).strip()
    s=re.sub(r'\s+[0-9IilSOoQ]*\d[0-9IilSOoQ]*$','',s)
    s=re.sub(r' ([;:!?,.\'’])',r'\1',s)
    return s
with open(sys.argv[2],'w') as f:
    for ep,rows in R.items():
        for r in rows: f.write(f"{ep}\t{r['livre']}.{r['vers']}\t{r['p']}\t{clean(r['ocr'])}\n")
