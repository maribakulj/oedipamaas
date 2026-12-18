"""Mesure : référencement stable Gn 22 dans trois éditions du domaine public (entrées : archives locales ; sortie : stdout)."""
import zipfile,re
def usfm_chapter(zpath, bookpat, ch):
    z=zipfile.ZipFile(zpath)
    names=[n for n in z.namelist() if re.search(bookpat,n)]
    assert len(names)==1,names
    assert not names[0].startswith("/") and ".." not in names[0]
    t=z.read(names[0]).decode("utf8")
    cs=re.split(r"\\c (\d+)\s",t)
    d={int(cs[i]):cs[i+1] for i in range(1,len(cs),2)}
    vs=re.findall(r"\\v (\d+)(?:-\d+)? (.*?)(?=\\v |\Z)",d[ch],flags=re.S)
    def clean(v):
        v=re.sub(r"\\f .*?\\f\*","",v,flags=re.S)
        v=re.sub(r'\|[a-z-]+="[^"]*"',"",v)
        v=re.sub(r"\\[a-z0-9+]+\*?\s?","",v)
        return re.sub(r"\s+"," ",v).strip()
    return names[0],[(int(n),clean(v)) for n,v in vs]
def dr(path,ch):
    t=open(path,encoding="utf8").read()
    i=t.find("Genesis Chapter %d\n"%ch); j=t.find("Genesis Chapter %d\n"%(ch+1))
    seg=t[i:j]
    vs=re.findall(r"^%d:(\d+)\. (.*?)(?=\n\n)"%ch,seg,flags=re.M|re.S)
    arg=seg.split("\n\n")[1].replace("\n"," ")
    return arg,[(int(n),re.sub(r"\s+"," ",v)) for n,v in vs]
if __name__=="__main__":
    R="/home/user/donnees/ressources/"
    for lab,z in [("LSG1910",R+"bible_segond1910_ebible/fraLSG_usfm.zip"),("KJV-CPB",R+"bible_kjv_cambridge_paragraph_ebible/engkjvcpb_usfm.zip")]:
        n,vs=usfm_chapter(z,r"GEN",22)
        print(lab,n,"versets:",len(vs),"de",vs[0][0],"à",vs[-1][0])
        for k in (10,12,13): print("  v%d:"%k,[v for x,v in vs if x==k][0][:140])
    arg,vs=dr(R+"bible_douay_rheims_gutenberg1581/pg1581.txt",22)
    print("DR-Challoner versets:",len(vs),"de",vs[0][0],"à",vs[-1][0]); print("  argument:",arg)
    for k in (10,12,13): print("  v%d:"%k,[v for x,v in vs if x==k][0][:140])
