"""Réception d'une feuille remplie (docs/CONTRE_ANNOTATION_HUMAINE.md § 6, « Réception » : colonnes, valeurs permises, éléments tous présents).

Règles de ligne partagées par le contrôle de réception (06_controle.py --rempli) et par le programme d'analyse (10_analyse.py), pour qu'ils
ne divergent pas. Les valeurs permises sont celles des consignes gelées (§ 3.3, § 5) ; pour c5, la colonne `specificite` (JOURNAL.md,
entrée 7, point 4 ; écart à l'annexe A.5) : `adequate` ou `trop_generale` si et seulement si la réponse est `juste` (consigne gelée c5 :
« pour une réponse `juste` seulement, d'une marque de spécificité »).
"""
import cah_commun as C


def erreurs_ligne(camp, r, code=None):
    """Liste de (champ, détail) pour une ligne remplie ; vide si la ligne est conforme. `code` : code d'annotateur attendu (H1 à H4) ou None."""
    mauvais = []
    nsp = r["ne_sait_pas"]
    if nsp not in ("", "0", "1"):
        mauvais.append(("ne_sait_pas", nsp))
    if r["reponse"] == "" and nsp != "1":
        mauvais.append(("reponse vide sans ne_sait_pas", ""))
    if r["reponse"] != "" and r["reponse"] not in C.REPONSES_PERMISES[camp]:
        mauvais.append(("reponse", r["reponse"]))
    if camp == "P1":
        if r["reponse"] == "non" and r["motif"] not in C.MOTIFS_P1:
            mauvais.append(("motif obligatoire pour non", r["motif"]))
        if r["reponse"] != "non" and r["motif"] != "":
            mauvais.append(("motif seulement si non", r["motif"]))
    if camp == "C5":
        if r["reponse"] == "juste" and r["specificite"] not in C.SPECIFICITES_C5:
            mauvais.append(("specificite obligatoire pour juste (adequate | trop_generale)", r["specificite"]))
        if r["reponse"] != "juste" and r["specificite"] != "":
            mauvais.append(("specificite seulement si juste", r["specificite"]))
    if r["annotateur"] != "" and r["annotateur"] not in C.CODES_ANNOTATEUR:
        mauvais.append(("annotateur (code H1 à H4)", r["annotateur"]))
    if code is not None and r["annotateur"] not in ("", code):
        mauvais.append(("annotateur attendu %s" % code, r["annotateur"]))
    if r["reponse"] == "indecidable" and r["remarque"].strip() == "":
        mauvais.append(("remarque obligatoire pour indecidable", ""))
    return mauvais
