"""Programme d'analyse de la contre-annotation humaine (PROTOCOLE_ANALYSE.md) : feuilles remplies -> tableaux, intervalles, H1 seul, critère Q10.

    python3 -I 10_analyse.py OUT CAMP DEST --h1 F [F ...] [--h2 F ...] [--h3 F ...] [--h4 F ...] [--palier 10|15] [--bootstrap N]

OUT : dossier cah_v2 (cle/, population/) ; CAMP : P1 ou C5 ; DEST : dossier de sortie (créé). Les feuilles remplies sont d'abord contrôlées
et hachées ; toute irrégularité arrête l'analyse (aucun repli silencieux). Sans --h2, seuls les résultats du premier lecteur sont produits
(le critère Q10 est alors non évaluable). --bootstrap : nombre de rééchantillonnages (défaut 10 000, § 4.3 ; ne le réduire que pour un essai).
Ce programme n'a été exécuté que sur des feuilles synthétiques (tests) : aucune feuille réelle n'existe à ce jour.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_analyse as A
import cah_resultats as R


def separer(args):
    cles = ("--h1", "--h2", "--h3", "--h4", "--palier", "--bootstrap")
    res, cur = {}, None
    for a in args:
        if a in cles:
            cur = a
            res[cur] = []
        elif cur is None:
            raise SystemExit("argument inattendu : %s" % a)
        else:
            res[cur].append(a)
    return res


if __name__ == "__main__":
    out, camp, dest = sys.argv[1:4]
    o = separer(sys.argv[4:])
    if not o.get("--h1"):
        raise SystemExit("--h1 est obligatoire")
    B = int(o["--bootstrap"][0]) if o.get("--bootstrap") else A.N_BOOTSTRAP
    palier = o["--palier"][0] if o.get("--palier") else None
    r = R.analyser(out, camp, dest, o["--h1"], o.get("--h2", []), o.get("--h3", []), o.get("--h4", []), palier, B)
    q = r["q10"]
    print("étape", r["etape"], "palier", r["palier"], "| Q10 :", q.get("declenche"), "évaluable :", q.get("evaluable"), "| résultats dans", dest)
