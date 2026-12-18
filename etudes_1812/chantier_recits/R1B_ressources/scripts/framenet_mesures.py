"""Mesure : cadres FrameNet 1.7 liés à la tentative, l'interruption, l'empêchement, le sacrifice (lecture seule du zip)."""
import zipfile,re,sys
z=zipfile.ZipFile(sys.argv[1])
names=[n for n in z.namelist() if re.search(r"frame/[^/]+\.xml$",n)]
print("fichiers de cadres:",len(names))
cands=["Attempt","Attempt_means","Thwarting","Preventing_or_letting","Hindering","Prevent","Cause_to_end","Intentionally_act","Successfully_communicate","Killing","Execution","Sacrificing","Offering","Ritual","Rescuing","Preventing","Cause_to_start","Fighting_activity","Resolve","Intentionally_affect","Hit_target","Event","Change_of_leadership","Process_stop","Process_end"]
have={}
for n in names:
    b=z.read(n).decode("utf8","replace")
    m=re.search(r'<frame [^>]*name="([^"]+)"',b)
    if not m: continue
    fn=m.group(1)
    d=re.search(r"<definition>(.*?)</definition>",b,flags=re.S)
    have[fn]=(re.sub(r"<[^>]+>|&[a-z]+;|\s+"," ",d.group(1))[:200] if d else "")
print("cadres:",len(have))
for c in cands:
    print(("OUI " if c in have else "non ")+c, (":"+have[c][:150]) if c in have else "")
# mots-clés dans les noms
for kw in ("Attempt","Thwart","Prevent","Hinder","Interrupt","Sacrific","Offer","Kill","Rescu","Fail","Success","Intend","Plan"):
    print(kw,[f for f in have if kw.lower() in f.lower()])
