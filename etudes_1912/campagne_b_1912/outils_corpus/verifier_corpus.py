"""Contrôles indépendants du tirage (relit les ressources brutes et les sorties).

Usage : python3 -I verifier_corpus.py --joconde DOSSIER --cleveland DOSSIER --aic DOSSIER --sortie DOSSIER_CORPUS
Contrôles : effectifs >= 1 000 par langue ; identifiants uniques ; chaque texte = titre + description (+ précisions)
verbatim, relu dans la ressource brute (hors retrait du balisage HTML) ; aucun champ d'indexation dans le texte ;
plafonds ; aucune notice Joconde du tirage3 (hash < 3 %) ; exclusion_qualification.txt = ensemble exact des identifiants ;
empreintes du manifeste ; licence renseignée partout.
"""
import argparse
import csv
import collections
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import lire_jsonl, sans_balises, sha256_fichier  # noqa: E402


def main():
    a = argparse.ArgumentParser()
    for k in ("joconde", "cleveland", "aic", "sortie"):
        a.add_argument("--" + k, required=True)
    x = a.parse_args()
    erreurs = []

    def ko(m):
        erreurs.append(m)
        print("ECHEC :", m)

    fr = list(lire_jsonl(os.path.join(x.sortie, "textes_fr.jsonl")))
    en = list(lire_jsonl(os.path.join(x.sortie, "textes_en.jsonl")))
    for nom, docs in (("fr", fr), ("en", en)):
        if len(docs) < 1000:
            ko(f"{nom} : {len(docs)} < 1000")
        if len({d["id"] for d in docs}) != len(docs):
            ko(f"{nom} : identifiants dupliqués")
        if len({d["texte"] for d in docs}) != len(docs):
            ko(f"{nom} : textes dupliqués")
        for d in docs:
            for k in ("id", "source", "institution", "langue", "texte", "url", "licence"):
                if not d.get(k):
                    ko(f"{d['id']} : champ {k} vide")
            if d["langue"] != nom:
                ko(f"{d['id']} : langue {d['langue']}")
    # Joconde : relecture du CSV pour les identifiants tirés
    csv.field_size_limit(10 ** 8)
    voulus = {d["id"].split(":", 1)[1]: d for d in fr}
    vus = 0
    with open(os.path.join(x.joconde, "joconde.csv"), encoding="utf-8", errors="replace", newline="") as f:
        for r in csv.DictReader(f, delimiter="|"):
            ref = (r.get("Reference") or "").strip()
            if ref in voulus:
                d = voulus[ref]
                vus += 1
                attendu = "\n".join(p.strip() for p in (r["Titre"], r["Description"], r["Precisions_sujets_representes"]) if p.strip())
                if attendu != d["texte"]:
                    ko(f"{d['id']} : texte différent de la source")
                if int(hashlib.sha256(ref.encode()).hexdigest()[:8], 16) < int(0.03 * 2 ** 32):
                    ko(f"{d['id']} : dans le tirage3")
                for champ in ("Sujet_Represente", "Domaine", "Genre", "Onomastique"):
                    v = (r.get(champ) or "").strip()
                    if v and len(v) > 25 and v in d["texte"]:
                        ko(f"{d['id']} : champ d'indexation {champ} présent dans le texte")
    if vus != len(fr):
        ko(f"Joconde : {vus} notices retrouvées pour {len(fr)}")
    plaf = collections.Counter(d["cle_institution"] for d in fr)
    if max(plaf.values()) > 60:
        ko("plafond Joconde dépassé")
    # EN
    brut = {}
    for pref, dossier in (("cma", x.cleveland), ("aic", x.aic)):
        for r in lire_jsonl(os.path.join(dossier, "artworks.jsonl")):
            brut[f"{pref}:{r['id']}"] = r
    for d in en:
        r = brut.get(d["id"])
        if r is None:
            ko(f"{d['id']} : absent de la ressource brute")
            continue
        attendu = "\n".join(p for p in (sans_balises(r.get("title")), sans_balises(r.get("description"))) if p)
        if attendu != d["texte"]:
            ko(f"{d['id']} : texte différent de la source")
        if d["source"] == "aic" and "CC BY 4.0" not in d["licence"]:
            ko(f"{d['id']} : licence AIC")
    if max(collections.Counter(d["cle_institution"] for d in en).values()) > 1000:
        ko("plafond EN dépassé")
    ids = {d["id"] for d in fr + en}
    ex = [l.strip() for l in open(os.path.join(x.sortie, "exclusion_qualification.txt"), encoding="utf-8") if l.strip()]
    if set(ex) != ids or len(ex) != len(ids):
        ko("exclusion_qualification.txt != identifiants de l'échantillon")
    m = json.load(open(os.path.join(x.sortie, "manifeste.json"), encoding="utf-8"))
    for nom in ("textes_fr.jsonl", "textes_en.jsonl", "exclusion_qualification.txt"):
        if m["sorties"][nom]["sha256"] != sha256_fichier(os.path.join(x.sortie, nom)):
            ko("empreinte " + nom)
    print(f"fr={len(fr)} en={len(en)} erreurs={len(erreurs)}")
    sys.exit(1 if erreurs else 0)


if __name__ == "__main__":
    main()
