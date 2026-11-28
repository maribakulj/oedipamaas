#!/usr/bin/env python3
"""Outil de reproduction : fabrique une variante d'un k.tsv (n'écrit jamais l'entrée).

  modif.py set     IN OUT TYPE PREFIXE_ID CHAMP VALEUR   remplace CHAMP des lignes TYPE dont l'id commence par PREFIXE_ID
  modif.py del     IN OUT TYPE PREFIXE_ID                supprime ces lignes
  modif.py dupl    IN OUT TYPE PREFIXE_ID                duplique ces lignes (identiques)
  modif.py add     IN OUT LIGNE                          ajoute une ligne brute
  modif.py dropcol IN OUT TYPE PREFIXE_ID N              retire la colonne N (0 = code de type) de ces lignes
  modif.py addcol  IN OUT TYPE PREFIXE_ID                ajoute une colonne vide à la fin de ces lignes
Les séquences \\t et \\uXXXX des arguments VALEUR et LIGNE sont interprétées. PREFIXE_ID vide = toutes les lignes du type.
"""
import re, sys
CH = {"S": "id ressource version sha256 couche_licence famille", "A": "id de_ressource de_version de_id vers_ressource vers_version vers_id methode statut attestation",
      "E": "id genre lemme synset source localisateur nature detail statut attestation couche_licence", "V": "id lemme synset rang familles entrees statut"}
CH = {t: c.split() for t, c in CH.items()}
def interp(s):
    return re.sub(r"\\(u[0-9a-fA-F]{4}|t)", lambda m: "\t" if m.group(1) == "t" else chr(int(m.group(1)[1:], 16)), s)
cmd, src, dst, *a = sys.argv[1:]
lignes = open(src, encoding="utf-8", newline="").read().split("\n")
if lignes[-1] == "": lignes.pop()
out = []
for l in lignes:
    c = l.split("\t")
    cible = cmd != "add" and c[0] == a[0] and c[1].startswith(a[1])
    if not cible: out.append(l); continue
    if cmd == "set": c[1 + CH[c[0]].index(a[2])] = interp(a[3])
    elif cmd == "del": continue
    elif cmd == "dupl": out.append(l)
    elif cmd == "dropcol": del c[int(a[2])]
    elif cmd == "addcol": c.append("")
    out.append("\t".join(c))
if cmd == "add": out.append(interp(a[0]))
open(dst, "w", encoding="utf-8", newline="").write("\n".join(out) + "\n")
