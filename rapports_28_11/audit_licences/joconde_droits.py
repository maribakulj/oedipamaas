#!/usr/bin/env python3
"""Ce que declarent les 16 exports Turtle des listes Joconde (dcterms:rights, foaf:Image, dcterms:license).
Usage : python3 -I joconde_droits.py <dossier_joconde_vocabulaires> <sortie.tsv>
Methode : le Turtle d'Opentheso separe les ressources par une ligne vide ; chaque bloc est classe par son
type (skos:ConceptScheme, skos:Concept, foaf:Image, autre) ; on releve dcterms:rights / dcterms:license /
cc:license / dc:rights dans chaque type. Lecture seule.
"""
import collections, glob, os, re, sys, urllib.parse

dossier, sortie = sys.argv[1], sys.argv[2]
re_droit = re.compile(r'(dcterms:rights|dc:rights|dcterms:license|cc:license|dcterms:accessRights)\s+("(?:[^"\\]|\\.)*"|<[^>]*>)')
re_type = re.compile(r'\ba\s+(skos:ConceptScheme|skos:Concept|foaf:Image|iso-thes:ThesaurusArray|iso-thes:ConceptGroup|[A-Za-z\-]+:[A-Za-z]+)')
re_iri = re.compile(r'^<([^>]+)>')
out = open(sortie, "w", encoding="utf-8")
out.write("fichier\tconcepts\tschemes\timages\tdroits_scheme\tdroits_concept\tdroits_image_total\timage_wikidata_rest\timage_wikidata\timage_autre\thotes_images\n")
tot = collections.Counter()
for f in sorted(glob.glob(os.path.join(dossier, "th*.ttl"))):
    txt = open(f, encoding="utf-8").read()
    blocs = re.split(r"\n\s*\n", txt)
    c = collections.Counter(); droits_scheme = []; hotes = collections.Counter(); autres = collections.Counter()
    for b in blocs:
        m = re_type.search(b)
        if not m:
            continue
        t = m.group(1)
        d = [x[1].strip('"') for x in re_droit.findall(b)]
        if t == "skos:ConceptScheme":
            c["schemes"] += 1; droits_scheme += d
        elif t == "skos:Concept":
            c["concepts"] += 1; c["droits_concept"] += len(d)
        elif t == "foaf:Image":
            c["images"] += 1
            im = re_iri.match(b.strip())
            if im:
                hotes[urllib.parse.urlparse(im.group(1)).netloc] += 1
            for x in d:
                c["droits_image_total"] += 1
                if x == "Wikidata_rest":
                    c["wd_rest"] += 1
                elif x == "Wikidata":
                    c["wd"] += 1
                else:
                    c["autre"] += 1; autres[x] += 1
        else:
            if d:
                c["droits_autre_type_" + t] += len(d)
    out.write("\t".join([os.path.basename(f), str(c["concepts"]), str(c["schemes"]), str(c["images"]),
                         "|".join(droits_scheme) or "(aucun)", str(c["droits_concept"]), str(c["droits_image_total"]),
                         str(c["wd_rest"]), str(c["wd"]), str(c["autre"]),
                         ";".join(f"{h}:{n}" for h, n in hotes.most_common(4))]) + "\n")
    tot.update(c)
    for k in c:
        if k.startswith("droits_autre_type_"):
            print(f, k, c[k])
out.write("TOTAL\t" + "\t".join(f"{k}={v}" for k, v in sorted(tot.items())) + "\n")
print(dict(tot))
