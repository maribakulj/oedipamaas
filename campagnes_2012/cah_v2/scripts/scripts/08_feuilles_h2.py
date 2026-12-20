"""Dispositif A (§ 3.2) : feuilles du second lecteur H2, construites APRÈS le retour de H1.

    python3 -I 08_feuilles_h2.py OUT CAMP DEST H1_REMPLI [H1_REMPLI ...] [--palier 10]

Voir cah_lecteurs.py. La sélection (groupe de chaque élément) est écrite dans DEST/cle_h2_<camp>.tsv : fichier de clé, jamais remis à H2.
Les feuilles de H1 remplies sont d'abord contrôlées (06_controle.py --rempli) et hachées au journal par l'orchestrateur.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_lecteurs as L

if __name__ == "__main__":
    a = sys.argv[1:]
    palier = "15"
    if "--palier" in a:
        i = a.index("--palier")
        palier = a[i + 1]
        a = a[:i] + a[i + 2:]
    print(L.construire_h2(a[0], a[1], a[2], a[3:], palier))
