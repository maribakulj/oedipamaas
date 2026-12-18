import zipfile,re,sys,collections
z=zipfile.ZipFile(sys.argv[1])
n=[x for x in z.namelist() if x.endswith("frRelation.xml")]
print(n)
b=z.read(n[0]).decode("utf8","replace")
c=collections.Counter(re.findall(r'<frameRelationType [^>]*name="([^"]+)"',b))
print("types de relations:",dict(c))
# nb de relations par type
for m in re.finditer(r'<frameRelationType [^>]*name="([^"]+)"[^>]*>(.*?)</frameRelationType>',b,flags=re.S):
    print(m.group(1),len(re.findall(r"<frameRelation ",m.group(2))))
# sous-cadres de Attempting_and_resolving_scenario
f=[x for x in z.namelist() if x.endswith("frame/Attempting_and_resolving_scenario.xml")]
t=z.read(f[0]).decode("utf8","replace")
d=re.search(r"<definition>(.*?)</definition>",t,flags=re.S).group(1)
print(re.sub(r"<[^>]+>|&[a-z]+;|\s+"," ",d)[:700])
print(re.findall(r'<relatedFrame[^>]*>([^<]+)</relatedFrame>',t))
