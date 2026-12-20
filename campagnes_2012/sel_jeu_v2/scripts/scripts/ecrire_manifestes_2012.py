"""Complète les MANIFESTE.json de brut_2012/ avec les licences lues À LA SOURCE (texte, URL, date de consultation) et écrit MANIFESTE_2012.json (sources retenues et écartées).

    python3 -I ecrire_manifestes_2012.py SEL_JEU_DOSSIER

Les licences sont celles lues ou citées le 20/12/2026 ; ce qui n'a pas pu être lu à la source est marqué « non lu ». Rien n'est déduit pour une source non consultée.
"""
import json
import os
import sys
import tarfile

D = "2026-12-20"


def maj(chemin, licence_lue, extra=None):
    with open(chemin, encoding="utf-8") as f:
        m = json.load(f)
    m["licence_lue"] = licence_lue
    m.update(extra or {})
    with open(chemin, "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False, indent=1)


def main(racine):
    b = os.path.join(racine, "brut_2012")
    rap = json.load(open(os.path.join(racine, "corpus_extrait_2012", "rapport_extraction.json"), encoding="utf-8"))
    with tarfile.open(os.path.join(b, "aic_dump_20261220", "artic-api-data.tar.bz2"), "r|bz2") as t:
        version = licence = None
        for mem in t:
            if mem.name.endswith("/VERSION"):
                version = t.extractfile(mem).read().decode().strip()
            elif mem.name.endswith("/json/info.json"):
                licence = json.load(t.extractfile(mem))["artworks"]
            if version and licence:
                break
    maj(os.path.join(b, "aic_dump_20261220", "MANIFESTE.json"), {
        "champ_texte": "thumbnail.alt_text (texte alternatif de l'image) de chaque fichier json/artworks/{id}.json du dump complet",
        "licence_champ_texte": "CC0 1.0 : « All other data in this response is licensed under a Creative Commons Zero (CC0) 1.0 designation and the Terms and Conditions of artic.edu » (le champ `description` est en CC BY 4.0, pas alt_text)",
        "info_license_text_verbatim": licence["license_text"], "info_license_links": licence["license_links"],
        "sources_lues": [{"url": "https://raw.githubusercontent.com/art-institute-of-chicago/api-data/main/README.md", "date": D,
                          "dit": "dump complet, mis à jour mensuellement ; « all content may have different licensing terms. Please be mindful of the info.license_text and info.license_links fields »"},
                         {"url": "https://www.artic.edu/terms", "date": D,
                          "dit": "« certain data about the museum's collections [...] has been made available through AIC's Public API under the CC0 license »"},
                         {"url": "https://api.artic.edu/docs/", "date": D, "dit": "non lu (HTTP 403 pour l'outil de lecture de pages)"}],
        "version_du_dump": version,
        "reserve": "le champ alt_text n'a pas de licence propre : il relève de « all other data » ; 94 % des textes de 15 mots ou plus sont un gabarit « A work made of … » généré à partir du medium (exclus : corpus_extrait_2012_essai1_abandonne/NOTE.txt)",
        "comptes_extraction": rap["aic_alt"]})
    maj(os.path.join(b, "smithsonian_20261220", "MANIFESTE.json"), {
        "champ_texte": "content.freetext.notes[label=Description] des enregistrements EDAN des unités CHNDM (Cooper Hewitt), NMAAHC, NMAfA, HAC ; fragments 00 à 0f de chaque unité (partition par préfixe du hachage du contenu)",
        "licence_champ_texte": "CC0 : valeur de descriptiveNonRepeating.metadata_usage.access de CHAQUE enregistrement (comptée dans rapport_extraction.json) ; les enregistrements dont la valeur est autre que « CC0 » (1 010 pour NMAAHC : None) sont écartés",
        "sources_lues": [{"url": "https://github.com/Smithsonian/OpenAccess (README)", "date": D, "dit": "dépôt de métadonnées ouvert, 11 millions d'enregistrements ; pas de licence dans le README"},
                         {"url": "https://www.si.edu/termsofuse", "date": D, "dit": "extrait obtenu par recherche, page non relue : « Content marked with the Creative Commons Zero icon CC0 [...] may be used for commercial and noncommercial purposes without fee or copyright restriction; the Smithsonian does not guarantee freedom from rights held by third parties »"},
                         {"url": "https://www.si.edu/openaccess/faq", "date": D, "dit": "non lu (HTTP 403) ; extrait de recherche : pas d'attribution obligatoire pour la CC0"}],
        "reserve": "la CC0 ne vaut que pour le droit d'auteur ; droits de tiers non garantis ; Anacostia (ACM, champ Caption) écarté : légendes de type cartel",
        "comptes_extraction": {k: v for k, v in rap.items() if k.startswith("smithsonian_")}})
    maj(os.path.join(b, "pop_palissy_20261220", "MANIFESTE.json"), {
        "champ_texte": "Description (colonne du CSV, séparateur « | »)",
        "licence_champ_texte": "jeu data.gouv.fr 615bcdd729be9185b3b0681a « Liste des objets protégés au titre des Monuments historiques » : license = fr-lo (« Licence Ouverte / Open Licence » ; dcat.license et dcat.rights = https://www.etalab.gouv.fr/wp-content/uploads/2014/05/Licence_Ouverte.pdf, soit la version 1.0) ; resource = ce fichier (365 250 939 octets, last_modified 2026-12-18T02:27:50+00:00)",
        "sources_lues": [{"url": "https://www.data.gouv.fr/api/1/datasets/liste-des-objets-mobiliers-propriete-publique-classes-au-titre-des-monuments-historiques-1/", "date": D,
                          "dit": "lu par l'outil de lecture de pages (data.gouv.fr est injoignable depuis curl dans la session)"},
                         {"url": "https://pop.culture.gouv.fr/donnees-ouvertes", "date": "2026-12-19", "dit": "réserve de POP : informations « pour partie soumises, expressément ou supposément, au droit d'auteur » (lue le 19/12 par la session précédente)"}],
        "reserve": "le champ Copyright de chaque notice peut citer un détenteur tiers (département, région, association) « pour les éléments descriptifs » : ces notices sont étiquetées détenteur tiers ; toutes les notices Palissy sont classées « prive_seulement » (réserve de POP)",
        "comptes_extraction": rap["palissy"]})
    maj(os.path.join(b, "pop_merimee_20261220", "MANIFESTE.json"), {
        "licence_champ_texte": "non lue pour ce jeu (même plateforme POP et même réserve que Palissy)",
        "usage": "NON UTILISÉ : seulement 720 notices sur 46 816 ont un champ Description_* de 15 mots ou plus ; descriptions d'édifices (liste des immeubles protégés), hors du sujet des textes d'œuvres",
        "sources_lues": []})
    # manifeste global
    glob = {
        "objet": "complément du réservoir SEL (20/12/2026) : descriptions visuelles en français et en anglais ; textes tiers, hors de toute branche",
        "date_telechargement": D, "graine": 20261219, "dossier_brut": "brut_2012",
        "sources_retenues": [
            {"nom": "Art Institute of Chicago, texte alternatif des images", "langue": "en", "licence_champ": "CC0 1.0 (« all other data », info.license_text ; conditions d'artic.edu)", "dossier": "brut_2012/aic_dump_20261220", "eligibles": rap["aic_alt"]["eligibles"]},
            {"nom": "Cooper Hewitt, Smithsonian Design Museum (champ Description)", "langue": "en", "licence_champ": "CC0 (metadata_usage.access)", "dossier": "brut_2012/smithsonian_20261220", "eligibles": rap["smithsonian_chndm"]["eligibles"]},
            {"nom": "National Museum of African American History and Culture (Description)", "langue": "en", "licence_champ": "CC0 (metadata_usage.access = CC0 ; 1 010 enregistrements « None » écartés)", "dossier": "brut_2012/smithsonian_20261220", "eligibles": rap["smithsonian_nmaahc"]["eligibles"]},
            {"nom": "National Museum of African Art (Description)", "langue": "en", "licence_champ": "CC0", "dossier": "brut_2012/smithsonian_20261220", "eligibles": rap["smithsonian_nmafa"]["eligibles"]},
            {"nom": "Smithsonian Gardens (Description)", "langue": "en", "licence_champ": "CC0", "dossier": "brut_2012/smithsonian_20261220", "eligibles": rap["smithsonian_hac"]["eligibles"]},
            {"nom": "Palissy (POP, ministère de la Culture), champ Description", "langue": "fr", "licence_champ": "Licence Ouverte v1.0 (fr-lo) au niveau du jeu ; réserve de POP ; détenteur tiers cité pour une part des notices", "dossier": "brut_2012/pop_palissy_20261220", "eligibles": rap["palissy"]["eligibles"]}],
        "sources_ecartees_ou_non_utilisees": [
            {"nom": "Metropolitan Museum of Art (API Open Access)", "raison": "aucun champ descriptif : 58 champs lus sur l'objet 436535 (title, medium, tags, etc.), pas de description ; CC0", "verifie": "oui, un objet, 2026-12-20"},
            {"nom": "National Gallery of Art (opendata, CC0)", "raison": "objects_text_entries.csv : types bibliography (158 985), exhibition_history (67 619), other_collections, lifetime_exhibition, documentary_labels_inscriptions (72), inscription_footnote (51) ; aucune description visuelle", "verifie": "oui, fichier complet lu"},
            {"nom": "Rijksmuseum (Linked Art, sans clé)", "raison": "descriptions visuelles en néerlandais (8 objets sur 10 peintures) ; l'anglais est de la provenance ou du commentaire ; licence non lue (la page de documentation ne la dit pas)", "verifie": "oui, 11 objets"},
            {"nom": "Cleveland Museum of Art, champs complémentaires", "raison": "early_education_description et artlens_description : aucune notice renseignée sur 300 lues ; did_you_know : commentaire, non descriptif", "verifie": "oui, 300 notices"},
            {"nom": "Paris Musées (API GraphQL)", "raison": "« Accès refusé » sans jeton : inscription exigée -> écartée (escalade prévue par la consigne) ; images en CC0 d'après le communiqué de Paris Musées, licence du texte non lue", "verifie": "oui, requête sans jeton refusée"},
            {"nom": "Europeana (API)", "raison": "clé d'API exigée d'après la pratique de l'API ; non testée (la consigne exclut clés et comptes) ; droits par notice", "verifie": "non"},
            {"nom": "Wikimedia Commons / Wikidata", "raison": "texte des descriptions : CC BY-SA par défaut mais licence propre à chaque fichier ; légendes de données structurées en CC0 mais courtes ; deux requêtes ont reçu HTTP 429 : volume non mesuré", "verifie": "non (licence d'après résultats de recherche : phabricator.wikimedia.org/T178144, commons.wikimedia.org/wiki/Commons:Structured_data)"},
            {"nom": "V&A (API sans clé)", "raison": "champs physicalDescription, briefDescription, summaryDescription visuels en anglais ; licence : « sous nos conditions, en particulier section 9 », non lue -> privé seulement si utilisé ; non téléchargé (deux établissements anglais déjà libres)", "verifie": "oui, un objet ; licence non lue"},
            {"nom": "Louvre (collections.louvre.fr)", "raison": "aucun jeu de données sous licence ouverte trouvé", "verifie": "recherche seulement"},
            {"nom": "Inventaire du patrimoine mobilier normand (Région Normandie, Licence Ouverte v2.0)", "raison": "liste d'attributs sans champ de description (DENO, TICO, CATE, MATR, DIMS, INSC...)", "verifie": "oui, page data.gouv.fr"},
            {"nom": "Mérimée (POP)", "raison": "téléchargé mais non utilisé : 720 notices sur 46 816 avec une description de 15 mots ou plus ; édifices", "verifie": "oui, fichier complet lu"},
            {"nom": "SMK (api.smk.dk)", "raison": "injoignable depuis la session (proxy) ; non évaluée", "verifie": "non"},
            {"nom": "Smithsonian SAAM, NPG, FSG, HMSG ; Anacostia (ACM)", "raison": "SAAM, NPG, FSG, HMSG : pas de champ descriptif visuel dans les 4 fragments lus (étiquettes Luce Center Label, Exhibition Label, Label : cartels) ; ACM Caption : légendes de type cartel", "verifie": "oui, fragments 00 à 03"}],
        "limites": ["les champs sont retenus par leur nature déclarée à la source ; aucun texte n'a été classé un par un ; un échantillon de 7 textes par source a été lu pour contrôler (voir PROTOCOLE_SEL.md, § 2.4)"]}
    with open(os.path.join(racine, "MANIFESTE_2012.json"), "w", encoding="utf-8") as f:
        json.dump(glob, f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(sys.argv[1])
