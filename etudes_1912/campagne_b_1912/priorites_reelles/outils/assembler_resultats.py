#!/usr/bin/env python3
"""Assemble RESULTATS.md : le gabarit (prose rédigée par l'agent) + les tableaux générés par generer_tableaux.py ({{inc:nom}} -> tableaux/nom.md).
Usage : python3 -I assembler_resultats.py GABARIT.md TABLEAUX_DIR SORTIE.md [PROSE_DIR]
{{inc:nom}} est cherché dans TABLEAUX_DIR (généré) puis dans PROSE_DIR (fragments rédigés par l'agent).
Un {{inc:...}} sans fichier est une erreur."""
import re, sys, os
g, t, out = sys.argv[1:4]
prose = sys.argv[4] if len(sys.argv) > 4 else None
def rempl(m):
    p = os.path.join(t, m.group(1) + '.md')
    if not os.path.exists(p) and prose: p = os.path.join(prose, m.group(1) + '.md')
    if not os.path.exists(p): raise SystemExit(f"tableau manquant : {m.group(1)}")
    return open(p, encoding='utf-8').read().rstrip('\n')
open(out, 'w', encoding='utf-8').write(re.sub(r"\{\{inc:([A-Za-z0-9_]+)\}\}", rempl, open(g, encoding='utf-8').read()))
