"""Prépare l'entrée de outils/bancs/mesurer_moteur.pl exactement comme outils/bancs/mesurer_moteur.py (charger_cas puis entree),
sans lancer le moteur : DOSSIER_DES_CAS SORTIE.json. Les fichiers de cas ne sont que lus ; leurs empreintes sont écrites à côté.
Usage : python3 -I preparer_entree.py REPO DOSSIER_DES_CAS SORTIE.json"""
import hashlib, importlib.util, json, os, pathlib, sys

def main(repo, dossier, sortie):
    spec = importlib.util.spec_from_file_location("mesurer_moteur", pathlib.Path(repo) / "outils/bancs/mesurer_moteur.py")
    mm = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mm)
    avant = mm.empreintes(dossier)
    cas = mm.charger_cas(dossier)
    if not cas:
        sys.exit("aucun cas")
    e = mm.entree(cas)
    pathlib.Path(sortie).write_text(json.dumps(e, ensure_ascii=False), encoding="utf-8")
    if mm.empreintes(dossier) != avant:
        sys.exit("les fichiers de cas ont changé")
    n_textes = sum(len(c["textes"]) for c in e)
    print(f"{len(e)} cas, {n_textes} textes ; entree sha256 {hashlib.sha256(pathlib.Path(sortie).read_bytes()).hexdigest()}")

if __name__ == "__main__":
    main(*sys.argv[1:4])
