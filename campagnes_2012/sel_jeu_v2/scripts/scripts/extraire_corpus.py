"""Extrait des téléchargements bruts les notices éligibles (texte descriptif d'au moins 15 mots, langue attendue), sans rien tirer au sort.

    python3 -I extraire_corpus.py BRUT_AIC BRUT_CLEVELAND BRUT_JOCONDE_CSV SORTIE_DOSSIER_NEUF

Champ texte retenu, et licence lue à la source (voir MANIFESTE_LICENCES dans chaque dossier brut) :
  - AIC : `description` (CC BY 4.0, d'après info.license_text de chaque réponse de l'API) ; les autres champs sont en CC0 ;
  - Cleveland : `description` (share_license_status = CC0 de la notice, filtre cc0=1) ;
  - Joconde : `Description` (Licence Ouverte v2.0 au niveau du jeu de données data.gouv.fr 5b448216a3a729752eb11d6f ; réserve POP, voir LISEZMOI).
Les textes tiers restent dans le dossier de sortie (hors de toute branche).
"""
import csv
import glob
import json
import os
import sys
import collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import nettoyer_html, nettoyer_espaces, langue_probable, sha256_texte, empreinte_normalisee  # noqa: E402

MIN_MOTS = 15


def nb_mots(t):
    return len(t.split())


def pages(dossier):
    for f in sorted(glob.glob(os.path.join(dossier, "page_*.json"))):
        with open(f, encoding="utf-8") as fh:
            yield os.path.basename(f), json.load(fh)


def enreg(source, ident, langue, genre, categorie, sous_source, titre, texte, licence, url, extra):
    return {"id": ident, "source": source, "langue": langue, "genre": genre, "categorie": categorie, "sous_source": sous_source,
            "titre": titre, "texte": texte, "mots": nb_mots(texte), "licence_champ_texte": licence, "url": url,
            "sha256_texte": sha256_texte(texte), "empreinte_normalisee": empreinte_normalisee(texte), "extra": extra}


def aic(dossier, rapport):
    c = rapport["aic"] = collections.Counter()
    vus = set()
    for nom, d in pages(dossier):
        for x in d["data"]:
            c["lues"] += 1
            if x["id"] in vus:
                c["doublons_id"] += 1
                continue
            vus.add(x["id"])
            t = nettoyer_html(x.get("description") or "")
            if nb_mots(t) < MIN_MOTS:
                c["trop_court"] += 1
                continue
            if langue_probable(t) != "en":
                c["langue_non_en"] += 1
                continue
            c["eligibles"] += 1
            yield enreg("aic", "aic:%d" % x["id"], "en", "cartel", x.get("artwork_type_title") or "inconnu",
                        x.get("department_title") or "inconnu", x.get("title") or "", t, "CC BY 4.0 (champ description, info.license_text)",
                        x.get("api_link"), {"date": x.get("date_display"), "classification": x.get("classification_titles"),
                                            "sujets": x.get("subject_titles"), "domaine_public": x.get("is_public_domain")})


def cleveland(dossier, rapport):
    c = rapport["cleveland"] = collections.Counter()
    vus = set()
    for nom, d in pages(dossier):
        for x in d["data"]:
            c["lues"] += 1
            if x["id"] in vus:
                c["doublons_id"] += 1
                continue
            vus.add(x["id"])
            if x.get("share_license_status") != "CC0":
                c["licence_non_cc0"] += 1
                continue
            t = nettoyer_html(x.get("description") or "")
            if nb_mots(t) < MIN_MOTS:
                c["trop_court"] += 1
                continue
            if langue_probable(t) != "en":
                c["langue_non_en"] += 1
                continue
            c["eligibles"] += 1
            yield enreg("cleveland", "cma:%d" % x["id"], "en", "cartel", x.get("type") or "inconnu", x.get("department") or "inconnu",
                        x.get("title") or "", t, "CC0 (share_license_status de la notice)", x.get("url"),
                        {"date": x.get("creation_date"), "collection": x.get("collection"), "technique": x.get("technique"),
                         "droits": x.get("copyright")})


def joconde(csv_path, rapport):
    c = rapport["joconde"] = collections.Counter()
    csv.field_size_limit(10 ** 8)
    vus = set()
    with open(csv_path, encoding="utf-8", errors="strict", newline="") as fh:
        lecteur = csv.DictReader(fh, delimiter="|")
        for d in lecteur:
            c["lues"] += 1
            ref = (d.get("Reference") or "").strip()
            if not ref:
                c["sans_reference"] += 1
                continue
            if ref in vus:
                c["doublons_ref"] += 1
                continue
            vus.add(ref)
            t = nettoyer_espaces(d.get("Description") or "")
            if nb_mots(t) < MIN_MOTS:
                c["trop_court"] += 1
                continue
            if langue_probable(t) != "fr":
                c["langue_non_fr"] += 1
                continue
            c["eligibles"] += 1
            yield enreg("joconde", "joconde:" + ref, "fr", "notice", (d.get("Domaine") or "inconnu").strip() or "inconnu",
                        (d.get("Nom_officiel_musee") or "inconnu").strip() or "inconnu", (d.get("Titre") or "").strip(), t,
                        "Licence Ouverte v2.0 (niveau du jeu de données)", "https://www.data.gouv.fr/datasets/5b448216a3a729752eb11d6f",
                        {"denomination": (d.get("Denomination") or "").strip(), "periode": (d.get("Periode_de_creation") or "").strip(),
                         "sujet_garnier": (d.get("Sujet_Represente") or "").strip(),
                         "artiste_sous_droits": (d.get("Artiste_sous_droits") or "").strip()})


def main(b_aic, b_cle, csv_joc, sortie):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    rapport = {}
    for nom, gen in (("aic", aic(b_aic, rapport)), ("cleveland", cleveland(b_cle, rapport)), ("joconde", joconde(csv_joc, rapport))):
        n = 0
        with open(os.path.join(sortie, nom + ".jsonl"), "w", encoding="utf-8") as out:
            for r in gen:
                out.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
                n += 1
        print(nom, n, file=sys.stderr)
    rapport = {k: dict(v) for k, v in rapport.items()}
    rapport["min_mots"] = MIN_MOTS
    with open(os.path.join(sortie, "rapport_extraction.json"), "w", encoding="utf-8") as f:
        json.dump(rapport, f, ensure_ascii=False, indent=1)
    print(json.dumps(rapport, ensure_ascii=False))


if __name__ == "__main__":
    main(*sys.argv[1:5])
