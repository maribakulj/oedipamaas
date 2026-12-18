import re,html,sys
s=open(sys.argv[1],encoding="utf8",errors="replace").read()
s=re.sub(r"<script.*?</script>|<style.*?</style>","",s,flags=re.S)
t=html.unescape(re.sub(r"<[^>]+>"," ",s)); t=re.sub(r"\s+"," ",t)
pat=sys.argv[2] if len(sys.argv)>2 else None
w=int(sys.argv[3]) if len(sys.argv)>3 else 400
if pat:
    n=0
    for m in re.finditer(pat,t):
        print("...",t[max(0,m.start()-w//2):m.end()+w],"\n"); n+=1
        if n>=int(sys.argv[4] if len(sys.argv)>4 else 2): break
else: print(t[:w])
