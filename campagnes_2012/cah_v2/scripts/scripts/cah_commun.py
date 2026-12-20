"""Contre-annotation humaine v2 (P1 et c5 du 19/12) : outils communs (hachage, TSV canonique, constantes).

Spécification : docs/CONTRE_ANNOTATION_HUMAINE.md (dépôt oedipamaas), citée par section dans le code ; décisions de la propriétaire
du 20/12 (CAH.Q1 à Q14) citées par leur numéro. Python seul, bibliothèque standard ; outil de mesure indépendant du moteur
(ARCHITECTURE_LANGAGES § 5, justification au JOURNAL.md, entrée 1). Lancer avec `python3 -I`. Ce module n'importe rien de oedipamaas/
ni de tests/oracle/.
"""
import hashlib
import json
import os
import re
import unicodedata

# --- constantes de la préparation -------------------------------------------------------------------------------------
# Graine publique : écrite ici et au JOURNAL.md AVANT tout calcul du tirage (§ 2.4, point 2) ; sans lien avec un résultat.
GRAINE_PUBLIQUE = "cah-2012-p1-c5-v2"
PREFIXE_GRAINE = "contre-annotation-v1"          # § 2.4, point 3 (texte de la spécification, repris tel quel)
SEP = "\x1f"                                      # séparateur des parties hachées (la spécification note « ‖ »)
FRACTIONS = (("10", 0.10), ("15", 0.15))          # § 2.3 ; CAH.Q3 : 15 % est la fraction décidée, 10 % le cœur emboîté
QUOTA_ADJUDIQUES = 0.25                           # § 2.3 : au moins 25 % de l'échantillon vient des adjudiqués
MIN_PAR_CELLULE = 3                               # § 2.3 : au moins 3 éléments par cellule non vide (adjudiqués : inchangé)
# Choix technique de l'orchestrateur du 20/12 (JOURNAL.md, entrée 7, point 1 ; ce n'est pas une décision de la propriétaire) : pour les
# cellules d'ACCORD, le minimum passe de 3 (§ 2.3) à 6, ou à la cellule entière si elle est plus petite ; le total n(f) est inchangé si le
# minimum le permet, sinon augmenté du strict nécessaire. Les probabilités d'inclusion restent exactes (n_h fixé d'avance).
MIN_ACCORD_PAR_CELLULE = 6
TAILLE_MIN_CELLULE = 6                            # § 2.3 : une cellule de moins de 6 éléments est fusionnée
SEUIL_COUVERTURE = 30                             # § 2.4, point 6 : modalité de plus de 30 éléments
FRACTION_RETEST = 0.10                            # § 3.2 : test-retest sur 10 % de l'échantillon
TAILLE_PILOTE = 10                                # § 2.4, point 7 et § 5.0 : 10 éléments par consigne
TAILLE_LOT = {"P1": 60, "C5": 25}                 # § 6 : lots de 60 au plus (P1) ; de 25 pour c5
SEUIL_Q10 = 0.05                                  # CAH.Q10 (décision du 20/12) : borne basse à 95 % au-dessus de 5 %
RHO_ESSAI = (0.10, 0.25)                          # § 4.5 : valeurs d'essai de la corrélation intra-grappe

# § 6 : colonnes de réponse (remplies par l'annotateur) ; § A.1 et A.5 : listes blanches
COLONNES_REPONSE_P1 = ["reponse", "motif", "ne_sait_pas", "remarque", "annotateur", "debut", "fin"]
# Décision de l'orchestrateur du 20/12 (JOURNAL.md, entrée 7, point 4 ; écart à l'annexe A.5) : colonne `specificite` (adequate | trop_generale,
# pour la réponse `juste` seulement), puisque la consigne gelée de c5 la demande.
COLONNES_REPONSE_C5 = ["reponse", "specificite", "ne_sait_pas", "remarque", "annotateur", "debut", "fin"]
# Écarts à l'annexe A.1 (identiques à la v1, JOURNAL.md entrée 4) : synset_id retiré, synset_relation ajouté.
COLONNES_P1 = ["id_feuille", "lemme_fr", "categorie", "synset_glose", "synset_lemmes", "synset_relation"] + COLONNES_REPONSE_P1
COLONNES_C5 = ["id_feuille", "langue", "texte", "notation", "libelle", "libelles_ancetres"] + COLONNES_REPONSE_C5
COLONNES_CONTENU = {
    "P1": ["lemme_fr", "categorie", "synset_glose", "synset_lemmes", "synset_relation"],
    "C5": ["langue", "texte", "notation", "libelle", "libelles_ancetres"],
}
COLONNES_FEUILLE = {"P1": COLONNES_P1, "C5": COLONNES_C5}
COLONNES_REPONSE = {"P1": COLONNES_REPONSE_P1, "C5": COLONNES_REPONSE_C5}
REPONSES_PERMISES = {"P1": {"oui", "non", "indecidable"}, "C5": {"juste", "fausse", "indecidable"}}
SPECIFICITES_C5 = {"adequate", "trop_generale"}   # consigne gelée c5 : marque de spécificité d'une réponse `juste`
MOTIFS_P1 = {"autre_sens", "sens_voisin", "autre_categorie", "autre_casse", "mot_absent", "autre"}   # CONSIGNES_P1.md gelée
PREFIXE_ID = {"P1": "HP1", "C5": "HC5"}
NOM_CAMPAGNE = {"P1": "p1", "C5": "c5"}
# Codes d'annotateur (§ 3.4 : codes, jamais de noms) : H1 premier lecteur, H2 second lecteur ciblé, H3 troisième lecteur
# indépendant (CAH.Q13), H4 arbitre de dernier recours (CAH.Q1 : la propriétaire peut l'être ; aveugle incomplet, voir CONDITIONS).
CODES_ANNOTATEUR = ("H1", "H2", "H3", "H4")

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


def _esc(v):
    return str(v).replace("%", "%25").replace(";", "%3B").replace("=", "%3D")


def _unesc(v):
    return v.replace("%3D", "=").replace("%3B", ";").replace("%25", "%")


def encoder_cles(d):
    """dict -> « k=v;k=v » (valeurs échappées : % ; =). Colonnes `strates` et `grappe` de la population (§ 2.4 point 1)."""
    return ";".join("%s=%s" % (k, _esc(v)) for k, v in d.items())


def decoder_cles(s):
    d = {}
    for kv in s.split(";"):
        if kv:
            k, v = kv.split("=", 1)
            d[k] = _unesc(v)
    return d
