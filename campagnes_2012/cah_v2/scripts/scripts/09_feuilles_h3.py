"""CAH.Q13 : feuilles du troisième lecteur H3 (à l'aveugle de H1, de H2 et des agents), construites APRÈS le retour de H2.

    python3 -I 09_feuilles_h3.py OUT CAMP DEST --h1 H1_REMPLI [...] --h2 H2_REMPLI [...] [--palier 10]

Les éléments à départager (cas « H1 = agents ≠ H2 », trois lectures différentes, ne_sait_pas non résolu) sont ceux que la règle de
cah_analyse.reference_finale ne tranche pas. La première lecture de H3 est la référence ; la seconde lecture (après avis, F-22 (b))
n'est pas construite ici. Le fichier DEST/cle_h3_<camp>.tsv est une clé, jamais remise à H3.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_lecteurs as L

if __name__ == "__main__":
    a = sys.argv
    palier = "15"
    if "--palier" in a:
        i = a.index("--palier")
        palier = a[i + 1]
        a = a[:i] + a[i + 2:]
    i1, i2 = a.index("--h1"), a.index("--h2")
    print(L.construire_h3(a[1], a[2], a[3], a[i1 + 1:i2], a[i2 + 1:], palier))
