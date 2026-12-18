import sys,json,urllib.parse,urllib.request,time
qs=[l.strip() for l in open(sys.argv[1]) if l.strip()]
for q in qs:
    u="https://api.crossref.org/works?rows=2&select=DOI,title,author,issued,container-title,type,publisher&query.bibliographic="+urllib.parse.quote(q)
    try:
        d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"generic-research-client/1.0"}),timeout=40))
    except Exception as e:
        print("Q:",q,"ERR",e);continue
    print("Q:",q)
    for it in d["message"]["items"]:
        au=", ".join((a.get("family","?")) for a in it.get("author",[])[:4])
        print("   ",it["DOI"],"|",(it.get("title") or ["?"])[0][:90],"|",au,"|",it.get("issued",{}).get("date-parts",[[None]])[0][0],"|",(it.get("container-title") or [""])[0][:50])
    time.sleep(0.5)
