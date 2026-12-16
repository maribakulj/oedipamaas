"""Typologie fermée des constructions de définition qui ne se compilent pas (c4), par règles déterministes sur les ruptures du
graphe (composantes non liées : raison non_lie), les mots non couverts, les événements sans participant et les autres raisons."""
import sys; sys.path.insert(0,'.')
from ruptures import *
TRAJ = {"from", "out", "into", "towards", "across", "through", "toward", "out of"}
POS = {"above", "over", "between", "among", "beyond"}
def type_rupture(r):
    dep, up, prep, mark = r["dep"], r["upos"], r["prep"], r["mark"]
    head = r["head"]; hup = head.split(":")[-1] if ":" in head else "racine"
    hform = head.split(":")[0]
    # 1. compound dont la tête est un participe en -ing étiqueté nom : défaut d'analyse du style « titre » (pas de déterminant)
    if dep == "compound":
        if hup == "NOUN" and (hform.endswith("ing") or hform in ("die", "dying")):
            return "A1_analyse_gerondif_etiquete_nom"
        return "A2_compose_nominal_non_lexicalise"
    if dep in ("obl", "obl:unmarked", "nmod", "obl:agent", "nsubj:pass", "advmod") or (dep == "obl" and prep):
        p = " ".join(prep)
        verbal = hup == "VERB" and not r["relais"] or (hup == "VERB" and all(x.endswith(("/obl", "/conj", "/xcomp", "/parataxis", "/advcl")) for x in r["relais"]))
        if dep in ("obl:unmarked", "advmod"): return "G_syntaxe_sans_preposition (obl:unmarked/advmod)"
        if dep == "nsubj:pass" : return "H_sujet_d_un_autre_evenement"
        if p == "to": cl = "B1_obl_to (destinataire ou terme)"
        elif p in TRAJ or p.startswith("out"): cl = "B2_obl_trajectoire (from/out of/into/towards/across)"
        elif p in POS: cl = "B3_obl_position_hors_lieu_case (above/over/between)"
        elif p == "as": cl = "B4_obl_as (personnification, identité)"
        elif p == "by": cl = "B5_obl_by_non_passif (moyen, partie)"
        elif p == "of": cl = "B7_nmod_of_non_relie"
        elif p == "without": cl = "N_negation_without"
        else: cl = "B6_obl_autre_prep (" + p + ")"
        if hup != "VERB" and not cl.startswith(("B7", "N_")): cl = "C" + cl[1:] + " [tête nominale/adjectivale]" if False else cl + " [sur nom]"
        return cl
    if dep == "conj":
        if "or" in mark or r["upos"] == "NOUN" and False: return "D2_conj_alternative_ou"
        if up in ("NOUN", "PROPN"): return "D1_conj_nominale"
        return "E3_conj_verbale"
    if dep in ("advcl", "parataxis", "xcomp", "acl", "csubj", "acl:relcl", "fixed", "root"):
        m = " ".join(mark)
        if dep == "fixed" or m in ("in to", "to") : return "E2_proposition_but (in order to)"
        if dep == "acl:relcl": return "E4_relative"
        if m in ("while", "before", "after", "when", "with"): return "E1_proposition_temporelle_ou_absolue (while/before/with)"
        if dep == "xcomp": return "E5_complement_verbal (ordering X to be …)"
        return "E6_proposition_participiale_ou_juxtaposee (sans marque)"
    return "Z_autre (" + dep + ")"
