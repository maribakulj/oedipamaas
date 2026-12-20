"""Étape 7 : SHA256SUMS du dossier (tous les fichiers sauf SHA256SUMS lui-même et les caches Python).

    python3 -I 07_sommes.py OUT

Format : « <sha256>  <chemin relatif> », triés par chemin (octets reproductibles). § 2.6 point 8 : sommes de contrôle écrites au journal.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C


def lister(out):
    res = []
    for racine, dossiers, fichiers in os.walk(out):
        dossiers[:] = sorted(d for d in dossiers if d != "__pycache__" and d != ".pytest_cache")
        for f in sorted(fichiers):
            rel = os.path.relpath(os.path.join(racine, f), out)
            if rel != "SHA256SUMS":
                res.append(rel)
    return sorted(res)


def main(out):
    lignes = ["%s  %s" % (C.sha256_fichier(os.path.join(out, rel)), rel) for rel in lister(out)]
    C.ecrire_texte(os.path.join(out, "SHA256SUMS"), "\n".join(lignes) + "\n")
    print(len(lignes), "fichiers")


if __name__ == "__main__":
    main(sys.argv[1])
