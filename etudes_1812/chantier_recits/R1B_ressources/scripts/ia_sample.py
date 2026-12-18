import sys,re,html,time,urllib.request,json
out=sys.argv[1]; ids=[int(x) for x in sys.argv[2:]]
res={}
for i in ids:
    u="https://www.getty.edu/cona/CONAIconographyRecord.aspx?iconid=%d"%i
    try:
        b=urllib.request.urlopen(u,timeout=30).read().decode("utf8","replace")
    except Exception as e:
        res[i]={"err":str(e)};continue
    s=re.sub(r"<script.*?</script>|<style.*?</style>","",b,flags=re.S)
    t=html.unescape(re.sub(r"<[^>]+>"," ",s)); t=re.sub(r"\s+"," ",t)
    m=re.search(r"Record Type: (.*?) ",t)
    rt=re.search(r"Record Type: (.+?) (?:[A-Z][^ ]*)",t)
    open("%s/%d.txt"%(out,i),"w").write(t)
    res[i]={"len":len(t),"rt":(re.search(r"Record Type:\s*([A-Za-z/ ]+?)\s+[A-Z]",t) or [None,None])[1],"empty":"Record Type" not in t}
    time.sleep(0.4)
json.dump(res,open(out+"/_res.json","w"),indent=1)
