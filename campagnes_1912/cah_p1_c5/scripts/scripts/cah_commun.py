"""Contre-annotation humaine P1 et c5 : outils communs (hachage, TSV canonique, constantes).

Spécification : docs/CONTRE_ANNOTATION_HUMAINE.md (dépôt oedipamaas), citée par section dans le code.
Python seul, bibliothèque standard ; outil de mesure indépendant du moteur (ARCHITECTURE_LANGAGES § 5).
Lancer avec `python3 -I`. Ce module n'importe rien de oedipamaas/ ni de tests/oracle/.
"""
import hashlib
import json
import os
import re
import unicodedata

# --- constantes de la préparation -------------------------------------------------------------------------------------
# Graine publique : fixée par l'orchestrateur AVANT tout calcul (§ 2.4, point 2) ; choix provisoire (JOURNAL.md).
GRAINE_PUBLIQUE = "cah-1912-p1-c5"
PREFIXE_GRAINE = "contre-annotation-v1"          # § 2.4, point 3
SEP = "\x1f"                                      # séparateur des parties hachées (la spécification note « ‖ »)
FRACTIONS = (("10", 0.10), ("15", 0.15))          # § 2.3 : f = 10 % (cœur) à 15 % (extension)
QUOTA_ADJUDIQUES = 0.25                           # § 2.3 : au moins 25 % de l'échantillon vient des adjudiqués
MIN_PAR_CELLULE = 3                               # § 2.3 : au moins 3 éléments par cellule non vide
TAILLE_MIN_CELLULE = 6                            # § 2.3 : une cellule de moins de 6 éléments est fusionnée
K_GRAPPE = 3                                      # § 2.5 : au plus k = 3 éléments par grappe
SEUIL_COUVERTURE = 30                             # § 2.4, point 6 : modalité de plus de 30 éléments
FRACTION_RETEST = 0.10                            # § 3.2 : test-retest sur 10 % de l'échantillon
TAILLE_PILOTE = 10                                # § 2.4, point 7 et § 5.0 : 10 éléments par consigne
TAILLE_LOT = {"P1": 60, "C5": 25}                 # § 6 : lots de 60 au plus (P1) ; de 25 pour c5

# § 6 : colonnes de réponse (remplies par l'annotateur) ; § A.1 et A.5 : listes blanches
COLONNES_REPONSE_P1 = ["reponse", "motif", "ne_sait_pas", "remarque", "annotateur", "debut", "fin"]
COLONNES_REPONSE_C5 = ["reponse", "ne_sait_pas", "remarque", "annotateur", "debut", "fin"]
# Écart à l'annexe A.1, voir JOURNAL.md : synset_id retiré (absent des feuilles gelées et identifiant d'origine),
# synset_relation ajouté (la ligne « hyperonyme » ou « sens voisin » des feuilles gelées, nécessaire à la consigne gelée).
COLONNES_P1 = ["id_feuille", "lemme_fr", "categorie", "synset_glose", "synset_lemmes", "synset_relation"] + COLONNES_REPONSE_P1
COLONNES_C5 = ["id_feuille", "langue", "texte", "notation", "libelle", "libelles_ancetres"] + COLONNES_REPONSE_C5
COLONNES_CONTENU = {
    "P1": ["lemme_fr", "categorie", "synset_glose", "synset_lemmes", "synset_relation"],
    "C5": ["langue", "texte", "notation", "libelle", "libelles_ancetres"],
}
COLONNES_FEUILLE = {"P1": COLONNES_P1, "C5": COLONNES_C5}
COLONNES_REPONSE = {"P1": COLONNES_REPONSE_P1, "C5": COLONNES_REPONSE_C5}
REPONSES_PERMISES = {"P1": {"oui", "non", "indecidable"}, "C5": {"juste", "fausse", "indecidable"}}
MOTIFS_P1 = {"autre_sens", "sens_voisin", "autre_categorie", "autre_casse", "mot_absent", "autre"}   # CONSIGNES_P1.md gelée
PREFIXE_ID = {"P1": "HP1", "C5": "HC5"}

# § 6 : colonnes interdites (jamais sur une feuille) ; liste de contrôle par mots-clés (test d'absence)
MOTS_COLONNES_INTERDITES = [
    "etiquette", "label", "motif_agent", "justification", "statut", "accord", "adjudic", "attribution", "strate", "source",
    "dbnary", "wolf", "rang", "score", "preuve", "compilation", "id_origine", "identifiant", "poids", "regle", "classe",
    "cellule", "pi", "grappe", "temoin", "lot", "specificite", "hypothese",
]


def nfc(s):
    return unicodedata.normalize("NFC", s)


def sha256_octets(b):
    return hashlib.sha256(b).hexdigest()


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def cle_hachee(*parties):
    """SHA-256 (hex) de la concaténation séparée des parties (§ 2.4, points 3 et 4)."""
    return hashlib.sha256(SEP.join(str(p) for p in parties).encode("utf-8")).hexdigest()


def graine_effective(campagne, empreinte_population, graine_publique=GRAINE_PUBLIQUE):
    """§ 2.4, point 3 : SHA-256(« contre-annotation-v1 » ‖ campagne ‖ graine publique ‖ empreinte de population)."""
    return cle_hachee(PREFIXE_GRAINE, campagne, graine_publique, empreinte_population)


def nettoyer_cellule(s):
    """Valeur de cellule TSV : NFC, sans tabulation ni saut de ligne."""
    s = nfc(str(s))
    s = re.sub(r"[\t\r\n]+", " ", s)
    return s.strip()


def ecrire_tsv(chemin, colonnes, lignes):
    """TSV canonique : UTF-8, NFC, tabulations, fins de ligne LF, une ligne d'en-tête (§ 2.4 point 1 et § 6)."""
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    out = ["\t".join(colonnes)]
    for l in lignes:
        if isinstance(l, dict):
            l = [l.get(c, "") for c in colonnes]
        assert len(l) == len(colonnes), (chemin, l)
        out.append("\t".join(nettoyer_cellule(v) for v in l))
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


def lire_tsv(chemin):
    with open(chemin, encoding="utf-8", newline="") as f:
        texte = f.read()
    lignes = texte.split("\n")
    assert lignes[-1] == "", chemin
    lignes = lignes[:-1]
    colonnes = lignes[0].split("\t")
    recs = []
    for l in lignes[1:]:
        v = l.split("\t")
        assert len(v) == len(colonnes), (chemin, l)
        recs.append(dict(zip(colonnes, v)))
    return colonnes, recs


def ecrire_json(chemin, obj):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        json.dump(obj, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write("\n")


def ecrire_jsonl(chemin, objs):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        for o in objs:
            f.write(json.dumps(o, ensure_ascii=False, sort_keys=True) + "\n")


def ecrire_texte(chemin, texte):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write(nfc(texte))


def parse_strates(s):
    d = {}
    for kv in s.split(";"):
        if kv:
            k, v = kv.split("=", 1)
            d[k] = v
    return d
