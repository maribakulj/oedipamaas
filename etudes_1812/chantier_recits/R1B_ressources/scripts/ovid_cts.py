"""Mesure : résolution d'une référence CTS livre.vers dans le fichier TEI de Perseus (Ovide, Métamorphoses)."""
import sys,xml.etree.ElementTree as ET
ns={"t":"http://www.tei-c.org/ns/1.0"}
root=ET.parse(sys.argv[1]).getroot()
books=root.findall(".//t:div[@subtype='book']",ns)
print("livres:",len(books))
def line(b,n):
    for d in books:
        if d.get("n")==str(b):
            for l in d.iter("{http://www.tei-c.org/ns/1.0}l"):
                if l.get("n")==str(n): return "".join(l.itertext()).strip()
print("1.452:",line(1,452)); print("1.567:",line(1,567)); print("10.1:",line(10,1))
