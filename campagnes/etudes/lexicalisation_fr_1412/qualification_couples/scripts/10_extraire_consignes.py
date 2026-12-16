"""Extrait de CONSIGNES.md la part destinée à une passe : P1 (partie commune + jugement 1) ou P2 (partie commune + jugements 2a et 2b).

    python3 -I 10_extraire_consignes.py CONSIGNES.md P1|P2a|P2b DEST.md

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python hors moteur ; bibliothèque standard seulement. Pour qu'un annotateur de P1 ne voie pas le jugement 2 avant le gel de P1,
et réciproquement (aucune information supplémentaire n'est utile à l'annotateur d'une passe)."""
import sys, re
src = open(sys.argv[1], encoding='utf-8').read()
passe = sys.argv[2]
parts = re.split(r'(?m)^(?=## )', src)
titre, corps = parts[0], {re.match(r'## (.+)', p)[1].strip(): p for p in parts[1:]}
garde = {'P1': ['Partie commune', 'Jugement 1'], 'P2a': ['Partie commune', 'Jugement 2a'], 'P2b': ['Partie commune', 'Jugement 2b']}[passe]
txt = titre + ''.join(corps[g] for g in garde)
txt = re.sub(r"Lis la partie commune, puis la partie du jugement qui t'est demandé\.", "Lis la partie commune, puis la partie du jugement qui t'est demandé.", txt)
open(sys.argv[3], 'w', encoding='utf-8').write(txt)
