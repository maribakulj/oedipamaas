"""Extrait des téléchargements du 20/12 les descriptions visuelles éligibles (au moins 15 mots, langue attendue), sans rien tirer au sort.

    python3 -I extraire_corpus_2012.py BRUT_2012 SORTIE_DOSSIER_NEUF

BRUT_2012 contient aic_dump_20261220/, smithsonian_20261220/, pop_palissy_20261220/ (voir telecharger_2012.py).
Champs texte retenus (décidés AVANT lecture des volumes ; critère : le champ est, d'après la source, la description de ce que l'objet ou l'image montre,
et non un cartel ni une notice documentaire) :
  - AIC, `thumbnail.alt_text` (texte alternatif d'accessibilité de l'image ; licence : « all other data » = CC0 1.0, `info.license_text`) ;
  - Smithsonian : `content.freetext.notes[label = "Description"]` pour CHNDM (Cooper Hewitt), NMAAHC, NMAfA, HAC ; licence : `descriptiveNonRepeating.metadata_usage.access` de
    chaque enregistrement (valeur lue, comptée ; seuls les enregistrements « CC0 » sont retenus) ;
  - Palissy (POP) : `Description` ; licence : « Licence Ouverte / Open Licence » (identifiant data.gouv `fr-lo`, dcat.license = Licence_Ouverte.pdf de 2014, donc version 1.0) au niveau du jeu 615bcdd729be9185b3b0681a ; réserve de POP ; détenteur lu dans le champ `Copyright` de la notice.
Exclusion de contenu, ajoutée le 20/12 après lecture d'un échantillon puis mesure (essai 1 abandonné, voir corpus_extrait_2012_essai1_abandonne/NOTE.txt) : les textes alternatifs d'AIC qui
commencent par « A work made of » (gabarit généré à partir du champ medium : 22 281 des 23 617 textes de 15 mots ou plus) ne décrivent pas ce que l'image montre ; ils sont écartés et comptés.
Exclus a priori : Anacostia (ACM, champ « Caption » : légende de type cartel), SAAM et NPG (pas de champ descriptif visuel dans l'échantillon), FSG (champ trop rare).
Les textes tiers restent dans le dossier de sortie (hors de toute branche).
Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : analyse de ressources externes, hors moteur.
"""
import collections
import csv
import glob
import json
import os
import re
import sys
import tarfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import nettoyer_html, nettoyer_espaces, langue_probable, sha256_texte, empreinte_normalisee  # noqa: E402

MIN_MOTS = 15
SI_UNITES = {"chndm": ("Cooper Hewitt, Smithsonian Design Museum", "cooperhewitt"),
             "nmaahc": ("National Museum of African American History and Culture", "nmaahc"),
             "nmafa": ("National Museum of African Art", "nmafa"),
             "hac": ("Smithsonian Gardens (Horticulture and Archives)", "hac")}
RE_MH_SEUL = re.compile(r"^\s*(?:©|\(c\))?\s*Monuments historiques(?:\s*,\s*\d{4})?\s*$", re.I)


def nb_mots(t):
    return len(t.split())


def enreg(source, ident, objet, langue, genre, categorie, etablissement, sous_source, texte, licence, statut, motif_statut, url, extra):
    return {"id": ident, "objet": objet, "source": source, "langue": langue, "genre": genre, "categorie": categorie,
            "etablissement": etablissement, "sous_source": sous_source, "titre": "", "texte": texte, "mots": nb_mots(texte),
            "licence_champ_texte": licence, "statut_archivage": statut, "motif_statut": motif_statut, "url": url,
            "sha256_texte": sha256_texte(texte), "empreinte_normalisee": empreinte_normalisee(texte), "extra": extra}


def aic_alt(tar_path, rap):
    c = rap["aic_alt"] = collections.Counter()
    licence = None
    with tarfile.open(tar_path, "r|bz2") as t:
        for m in t:
            if m.name.endswith("/json/info.json"):
                licence = json.load(t.extractfile(m)).get("artworks", {}).get("license_text")
                continue
            if "/json/artworks/" not in m.name or not m.name.endswith(".json"):
                continue
            x = json.load(t.extractfile(m))
            c["lues"] += 1
            th = x.get("thumbnail") or {}
            alt = nettoyer_espaces(th.get("alt_text") or "")
            if not alt:
                c["sans_alt_text"] += 1
                continue
            c["avec_alt_text"] += 1
            if nb_mots(alt) < MIN_MOTS:
                c["trop_court"] += 1
                continue
            if alt.startswith("A work made of"):
                c["gabarit_a_work_made_of"] += 1
                continue
            if langue_probable(alt) != "en":
                c["langue_non_en"] += 1
                continue
            c["eligibles"] += 1
            yield enreg("aic_alt", "aic_alt:%d" % x["id"], "aic:%d" % x["id"], "en", "description_visuelle", x.get("artwork_type_title") or "inconnu",
                        "Art Institute of Chicago", x.get("department_title") or "inconnu", alt,
                        "CC0 1.0 (« all other data », info.license_text ; conditions d'artic.edu)", "public_licence_source",
                        "licence du champ lue à la source : CC0 ; attribution recommandée", x.get("api_link"),
                        {"date": x.get("date_display"), "domaine_public": x.get("is_public_domain")})
    c["licence_text_lue"] = licence or "NON LUE"


def smithsonian(dossier, rap):
    for unite, (nom, court) in SI_UNITES.items():
        c = rap["smithsonian_" + unite] = collections.Counter()
        vus = set()
        for f in sorted(glob.glob(os.path.join(dossier, unite + "_*.txt"))):
            with open(f, encoding="utf-8") as fh:
                for ligne in fh:
                    if not ligne.strip():
                        continue
                    r = json.loads(ligne)
                    c["lues"] += 1
                    rid = r.get("id") or ""
                    if rid in vus:
                        c["doublons_id"] += 1
                        continue
                    vus.add(rid)
                    dnr = (r.get("content") or {}).get("descriptiveNonRepeating") or {}
                    acces = (dnr.get("metadata_usage") or {}).get("access")
                    c["metadata_usage_" + str(acces)] += 1
                    if acces != "CC0":
                        continue
                    notes = [e.get("content") or "" for e in ((r.get("content") or {}).get("freetext") or {}).get("notes", []) if e.get("label") == "Description"]
                    if not notes:
                        c["sans_description"] += 1
                        continue
                    t = nettoyer_html(max(notes, key=len))
                    if nb_mots(t) < MIN_MOTS:
                        c["trop_court"] += 1
                        continue
                    if langue_probable(t) != "en":
                        c["langue_non_en"] += 1
                        continue
                    c["eligibles"] += 1
                    objet = (dnr.get("record_ID") or rid)
                    types = [e.get("content") for e in ((r.get("content") or {}).get("freetext") or {}).get("objectType", [])]
                    yield enreg(court, "%s:%s" % (court, objet), "%s:%s" % (court, objet), "en", "description_visuelle",
                                (types[0] if types else "inconnu") or "inconnu", nom, unite, t,
                                "CC0 (metadata_usage.access de l'enregistrement)", "public_licence_source",
                                "licence lue dans l'enregistrement : CC0 ; la CC0 ne couvre que le droit d'auteur (conditions du Smithsonian)",
                                dnr.get("record_link"), {"unite": r.get("unitCode")})


def palissy(csv_path, rap):
    c = rap["palissy"] = collections.Counter()
    csv.field_size_limit(10 ** 8)
    vus = set()
    with open(csv_path, encoding="utf-8", errors="strict", newline="") as fh:
        for d in csv.DictReader(fh, delimiter="|"):
            c["lues"] += 1
            ref = (d.get("Reference") or "").strip()
            if not ref or ref in vus:
                c["sans_ou_doublon_ref"] += 1
                continue
            vus.add(ref)
            t = nettoyer_espaces(d.get("Description") or "")
            if nb_mots(t) < MIN_MOTS:
                c["trop_court"] += 1
                continue
            if langue_probable(t) != "fr":
                c["langue_non_fr"] += 1
                continue
            cop = nettoyer_espaces((d.get("Copyright") or "").replace("\xa0", " "))
            if RE_MH_SEUL.match(cop):
                etab, statut, motif = "Monuments historiques (ministère de la Culture)", "prive_seulement", \
                    "détenteur : ministère de la Culture seul ; Licence Ouverte (v1.0, fr-lo) au niveau du jeu mais réserve de POP sur le droit d'auteur (comme Joconde) : à confirmer"
                c["detenteur_ministere_seul"] += 1
            else:
                etab = ("détenteur tiers : " + re.sub(r"\s*,?\s*\b(19|20)\d{2}\b", "", cop).strip(" ;,"))[:160] if cop else "détenteur non indiqué"
                statut, motif = "prive_seulement", "champ Copyright citant un détenteur tiers ou absent : droit d'auteur sur les éléments descriptifs non établi ; Licence Ouverte du jeu non suffisante"
                c["detenteur_tiers_ou_absent"] += 1
            c["eligibles"] += 1
            yield enreg("palissy", "palissy:" + ref, "palissy:" + ref, "fr", "description_visuelle", (d.get("Categorie_technique") or "inconnu").strip() or "inconnu",
                        etab, (d.get("Region") or "inconnu").strip() or "inconnu", t,
                        "Licence Ouverte / Open Licence v1.0 (fr-lo ; niveau du jeu data.gouv.fr 615bcdd729be9185b3b0681a « Liste des objets protégés au titre des Monuments historiques ») ; Copyright de la notice : " + (cop or "vide"),
                        statut, motif, "https://pop.culture.gouv.fr/notice/palissy/" + ref,
                        {"denomination": (d.get("Denomination") or "").strip(), "siecle": (d.get("Siecle_de_creation") or "").strip(),
                         "copyright": cop})


def main(brut, sortie):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    rap = {}
    sources = [("aic_alt", lambda: aic_alt(os.path.join(brut, "aic_dump_20261220", "artic-api-data.tar.bz2"), rap)),
               ("smithsonian", lambda: smithsonian(os.path.join(brut, "smithsonian_20261220"), rap)),
               ("palissy", lambda: palissy(os.path.join(brut, "pop_palissy_20261220", "palissy.csv"), rap))]
    sorties = {}
    for nom, gen in sources:
        for r in gen():
            f = sorties.get(r["source"])
            if f is None:
                f = sorties[r["source"]] = open(os.path.join(sortie, r["source"] + ".jsonl"), "w", encoding="utf-8")
            f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
        print(nom, "ok", file=sys.stderr)
    for f in sorties.values():
        f.close()
    rap = {k: dict(v) for k, v in rap.items()}
    rap["min_mots"] = MIN_MOTS
    with open(os.path.join(sortie, "rapport_extraction.json"), "w", encoding="utf-8") as f:
        json.dump(rap, f, ensure_ascii=False, indent=1)
    print(json.dumps(rap, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:3])
