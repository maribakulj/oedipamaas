"""Mesures sur la copie locale d'Iconclass (lecture seule). Usage : python3 -I iconclass_mesures.py /home/user/donnees/ressources/iconclass"""
import sys,re,glob,collections,os
R=sys.argv[1]
def load_txt(lang):
    d={}
    for f in sorted(glob.glob(os.path.join(R,"txt",lang,"txt_%s_*.txt"%lang))):
        if f.endswith("keys.txt") or "shakespeare" in f: continue
        for l in open(f,encoding="utf8"):
            l=l.rstrip("\n")
            if "|" in l:
                k,v=l.split("|",1); d[k]=v
    return d
en=load_txt("en"); fr=load_txt("fr")
print("entrées txt EN (hors clés, Shakespeare):",len(en),"; FR:",len(fr),"; communes:",len(set(en)&set(fr)))
# notations.txt
recs=[]; cur=None
for l in open(os.path.join(R,"notations.txt"),encoding="utf8"):
    l=l.rstrip("\n")
    if l=="$": 
        if cur: recs.append(cur)
        cur=None; continue
    if not l.strip(): continue
    f,_,v=l.partition(" ")
    if f==";": cur[last].append(v); continue
    last=f
    if f=="N": cur={"N":v}
    else: cur.setdefault(f,[]).append(v) if f!="N" else None
if cur: recs.append(cur)
print("enregistrements notations.txt:",len(recs))
withR=[r for r in recs if "R" in r]; print("avec renvoi R:",len(withR))
bib=[r for r in recs if r["N"][:2] in ("71","72","73")]
print("notations 71/72/73 (Bible):",len(bib),"; avec renvoi R:",sum(1 for r in bib if "R" in r))
# références bibliques explicites dans le texte EN
pat=re.compile(r"\((?:[1-3] )?(?:Genesis|Exodus|Leviticus|Numbers|Deuteronomy|Joshua|Judges|Ruth|Samuel|Kings|Chronicles|Ezra|Nehemiah|Tobit|Judith|Esther|Job|Psalms?|Proverbs|Ecclesiastes|Song|Isaiah|Jeremiah|Ezekiel|Daniel|Hosea|Joel|Amos|Jonah|Matthew|Mark|Luke|John|Acts|Romans|Revelation|Maccabees)[^)]*\d")
b_en=[k for k in en if k[:2] in("71","73")]
refd=[k for k in b_en if pat.search(en[k])]
print("textes EN 71/73:",len(b_en),"; avec référence biblique entre parenthèses:",len(refd))
print("  71C131 :",en["71C131"]); 
# marqueurs de non-accomplissement / interruption / tentative dans le texte EN
marks=collections.OrderedDict([
 ("about to",r"\babout to\b"),("attempt",r"\battempt"),("try/tries/trying to",r"\btr(?:y|ies|ying|ied) to\b"),
 ("prevent",r"\bprevent"),("restrain",r"\brestrain"),("stopped/halted/stay",r"\b(?:stops?|stopped|halted|stayed|stays)\b"),
 ("instead of / in place of",r"\b(?:instead of|in place of|in his place|in her place)\b"),
 ("saved/rescued",r"\b(?:saved|rescued)\b"),("in vain / fails",r"\b(?:in vain|fails?|failed)\b"),
 ("as yet not",r"\bas yet not\b"),("threaten",r"\bthreaten"),("intends/plans to",r"\b(?:intends?|plans?|decides?) to\b"),
 ("refuse",r"\brefus"),("escape",r"\bescap")])
tot=collections.Counter(); byroot=collections.defaultdict(collections.Counter)
ex=collections.defaultdict(list)
for k,v in en.items():
    for lab,p in marks.items():
        if re.search(p,v,flags=re.I):
            tot[lab]+=1; byroot[lab][k[0]]+=1
            if len(ex[lab])<3: ex[lab].append((k,v[:110]))
print("\nMarqueurs lexicaux de non-accomplissement (texte EN ; indicateur, pas une mesure de rappel) :")
for lab in marks: print("  %-26s total=%-4d  par section 1er car.: %s"%(lab,tot[lab],dict(byroot[lab])))
for lab in ("about to","prevent","instead of / in place of","as yet not"):
    for k,v in ex[lab]: print("   [%s] %s | %s"%(lab,k,v))
# phases autour de 71C131 : enfants
print("\nEnfants de 71C131 (EN) :")
for r in recs:
    if r["N"]=="71C131":
        for c in r.get("C",[]): print("  ",c,en.get(c))
# notations avec nom entre parenthèses
br=[k for k in en if "(" in k]
print("\nnotations avec 'nom entre parenthèses' dans la clé:",len(br),"; exemples:",br[:3])
# cles
K=collections.Counter(k for r in recs for k in r.get("K",[]))
print("clés (K) les plus utilisées:",K.most_common(6))
