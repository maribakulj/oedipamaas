"""Mesure de l'effet de l'option --figuration (docs/FIGURATION_ET_MENTION.md 1.3, § 5), sur deux sorties de la commande.

Pourquoi en Python (docs/ARCHITECTURE_LANGAGES.md, § 5) : analyseur externe des sorties JSON, comme
outils/mesure/attribution_preuve.py ; « la mesure et les expériences ». Il n'importe rien du moteur et ne l'exécute pas.

La CASE d'un code est celle de outils/mesure/attribution_preuve.py (compter_code, compter_familles) :
(codes[].compilation.statut, codes[].usage.appui_lexical), « direct » et « inclusion » réunis en « inclusion_entre_sens » ;
les quatre cases de l'étape 0 sont compilee|partielle x mot_egal_type|inclusion_entre_sens.

« Retiré » (§ 5 : « un code de la référence qui n'est plus rendu, ou plus rendu que comme candidat »). La spécification ne
dit pas ce qu'est « candidat » dans la sortie ; les DEUX lectures sont donc calculées, et un verdict qui diffère entre elles
est rendu « à arbitrer » :
  statut : rendu = présent dans codes[] ; candidat = satisfaction.statut « candidat » ou « etablissable » (codage.pl) ;
  appui  : rendu = au moins une preuve acceptée (usage.appui_lexical non null) ; en plus des candidats ci-dessus, un code
           qui n'a plus aucune preuve acceptée (§ 5, simulation : « aucune preuve ne garde tous ses appuis ») est retiré.

Usage : python3 mesure_figuration.py --reference REF.jsonl --avec AVEC.jsonl --textes TEXTES.jsonl --retenus RETENUS.txt
            --jugements JUGEMENTS.jsonl --json R.json --md R.md --interne JUSTES_PERDUS.jsonl
--interne est obligatoire, hors de tout dépôt : il porte des textes de notices.
Code de sortie : 0 ; 2 sur une entrée refusée (rien n'est alors écrit)."""
import argparse
import hashlib
import json
import os
import sys
from fractions import Fraction
from pathlib import Path

LANGUES_CASES = ("mot_egal_type", "inclusion_entre_sens")
CASES = tuple(f"{d} x {p}" for d in ("compilee", "partielle") for p in LANGUES_CASES)
HORS = "hors des quatre cases"
MEILLEURE = "compilee x mot_egal_type"                                          # § 5, C2
LECTURES = ("statut", "appui")
CANDIDATS = ("candidat", "etablissable")                                        # codage.pl, statuts
# satisfaction.statut : protocole.pl, statuts_noyau/1
STATUTS = ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation", "contradictoire",
           "non_certifie", "suffisante_ecartee", "incomplet", "rejete_par_le_verificateur", "sans_suffisante",
           "suffisante_mal_formee")
DEFINITIONS = ("compilee", "partielle", "non_prise_en_charge")
APPUIS = ("mot_egal_type", "direct", "inclusion", None)
REPONSES = ("juste", "fausse", "trop_generale", "indecidable")                  # trop_generale compte faux
SEUIL_C1 = Fraction(1, 2)                                                       # § 5, C1
SEUIL_C2 = Fraction(5, 100)                                                     # § 5, C2
SEUIL_C3 = 20                                                                   # § 5, C3
SEUIL_C5 = 10                                                                   # § 5, C5


class EntreeRefusee(Exception):
    """Aucun repli silencieux : une entrée inattendue arrête la mesure, rien n'est écrit."""


# --- Lecture -----------------------------------------------------------------------------------------------------------

def lire_jsonl(chemin, empreinte=None, parse_float=None):
    """(numéro, objet) en flux, ligne par ligne."""
    try:
        flux = open(chemin, "rb")
    except OSError as e:
        raise EntreeRefusee(f"{chemin} : illisible ({e.strerror})") from e
    with flux:
        for n, octets in enumerate(flux, 1):
            if empreinte is not None:
                empreinte.update(octets)
            if not octets.strip():
                continue
            try:
                o = json.loads(octets.decode("utf-8"), parse_float=parse_float)
            except ValueError as e:                                              # le message peut contenir du texte
                raise EntreeRefusee(f"{chemin}:{n} : ligne JSON illisible ({type(e).__name__})") from e
            if not isinstance(o, dict):
                raise EntreeRefusee(f"{chemin}:{n} : un objet JSON est attendu")
            yield n, o


def champ(objet, lieu, *chemin):
    """Le champ au chemin donné ; absent : erreur."""
    for k in chemin:
        if not isinstance(objet, dict) or k not in objet:
            raise EntreeRefusee(f"{lieu} : champ attendu absent : {'.'.join(chemin)}")
        objet = objet[k]
    return objet


def parmi(valeur, admises, lieu, nom):
    if not (valeur is None or isinstance(valeur, str)) or valeur not in admises:
        raise EntreeRefusee(f"{lieu} : {nom} : valeur inconnue")
    return valeur


def lire_retenus(chemin):
    ids = Path(chemin).read_text(encoding="utf-8").split()
    if not ids or len(ids) != len(set(ids)):
        raise EntreeRefusee(f"{chemin} : liste vide ou avec doublon")
    return set(ids)


def lire_textes(chemin, retenus):
    textes = {}
    for n, o in lire_jsonl(chemin):
        d = champ(o, f"{chemin}:{n}", "id")
        if d in retenus:
            if d in textes:
                raise EntreeRefusee(f"{chemin}:{n} : document en double")
            textes[d] = (champ(o, f"{chemin}:{n}", "langue"), champ(o, f"{chemin}:{n}", "texte"))
    absents = retenus - set(textes)
    if absents:
        raise EntreeRefusee(f"{chemin} : {len(absents)} document(s) retenu(s) sans texte")
    return textes


def lire_jugements(chemin):
    """{(document, notation): (reponse, poids)} ; poids : fraction en chaîne ou nombre > 0, 1 par défaut."""
    jugements, sans_poids = {}, 0
    for n, o in lire_jsonl(chemin, parse_float=Fraction):
        lieu = f"{chemin}:{n}"
        cle = (champ(o, lieu, "document"), champ(o, lieu, "notation"))
        reponse = parmi(champ(o, lieu, "reponse"), REPONSES, lieu, "reponse")
        sans_poids += "poids" not in o
        v = o.get("poids", 1)
        try:
            if isinstance(v, bool):
                raise ValueError
            poids = Fraction(v)
        except (ValueError, TypeError, ZeroDivisionError) as e:
            raise EntreeRefusee(f"{lieu} : poids illisible") from e
        if poids <= 0:
            raise EntreeRefusee(f"{lieu} : poids <= 0")
        if cle in jugements:
            raise EntreeRefusee(f"{lieu} : jugement en double")
        jugements[cle] = (reponse, poids)
    return jugements, sans_poids


def case_de(definition, appui):
    """La règle de outils/mesure/attribution_preuve.py (voir l'en-tête)."""
    preuve = "inclusion_entre_sens" if appui in ("direct", "inclusion") else appui
    case = f"{definition} x {preuve}"
    return case if case in CASES else HORS


def lire_sortie(chemin, retenus):
    """{document: {...}} des documents retenus ; une seule passe en flux."""
    h = hashlib.sha256()
    docs, figurations, vus_lignes = {}, set(), 0
    for n, o in lire_jsonl(chemin, h):
        lieu = f"{chemin}:{n}"
        vus_lignes += 1
        d = champ(o, lieu, "document")
        if d not in retenus:
            continue
        if d in docs:
            raise EntreeRefusee(f"{lieu} : document en double")
        if "usages_filtres" in o:                        # des codes omis se liraient comme retirés
            raise EntreeRefusee(f"{lieu} : sortie filtrée par `usages` : non comparable")
        erreur = champ(o, lieu, "erreur")
        codes = {}
        if erreur is None:
            for i, c in enumerate(champ(o, lieu, "codes")):
                ici = f"{lieu} : codes[{i}]"
                notation = champ(c, ici, "notation")
                if notation in codes:
                    raise EntreeRefusee(f"{ici} : notation en double")
                codes[notation] = (
                    parmi(champ(c, ici, "satisfaction", "statut"), STATUTS, ici, "satisfaction.statut"),
                    parmi(champ(c, ici, "compilation", "statut"), DEFINITIONS, ici, "compilation.statut"),
                    parmi(champ(c, ici, "usage", "appui_lexical"), APPUIS, ici, "usage.appui_lexical"))
        versions = o.get("versions")
        if erreur is None:
            versions = champ(o, lieu, "versions")
            reglages = dict(champ(versions, lieu, "reglages"))
            fig = reglages.pop("figuration", None)
            figurations.add(tuple(sorted(fig)) if fig is not None else None)
            versions = dict(versions, reglages=reglages)
            langue = champ(versions, lieu, "langues", "texte")
        else:
            versions, langue = None, None
        docs[d] = {"codes": codes, "erreur": None if erreur is None else champ(erreur, lieu, "code"),
                   "complet": o.get("complet"), "versions": versions, "langue": langue,
                   "lecture_ms": (o.get("couts_ms") or {}).get("lecture")}
    absents = retenus - set(docs)
    if absents:
        raise EntreeRefusee(f"{chemin} : {len(absents)} document(s) retenu(s) absent(s) : {sorted(absents)[:5]}")
    if len(figurations) > 1:
        raise EntreeRefusee(f"{chemin} : réglage `figuration` différent d'un document à l'autre")
    return docs, {"fichier": str(chemin), "sha256": h.hexdigest(), "lignes": vus_lignes,
                  "figuration": next(iter(figurations), None)}


# --- « Retiré » et « ajouté » ------------------------------------------------------------------------------------------

def rendu(lecture, code):
    return code is not None and (lecture == "statut" or code[2] is not None)


def retire(lecture, ref, avec):
    """§ 5 : None si le code n'est pas retiré ; sinon « absent », « candidat » ou « sans_appui »."""
    if not rendu(lecture, ref):
        return None
    if avec is None:
        return "absent"
    if avec[0] in CANDIDATS and ref[0] not in CANDIDATS:
        return "candidat"
    if not rendu(lecture, avec):
        return "sans_appui"
    return None


def ajoute(lecture, ref, avec):
    """§ 5, C5 : rendu avec l'option et pas dans la référence."""
    return rendu(lecture, avec) and not rendu(lecture, ref)


# --- Comptes -----------------------------------------------------------------------------------------------------------

class Cellule:
    def __init__(self):
        self.reference = self.ref_justes = self.ref_faux = self.ref_indecidables = self.ref_non_juges = 0
        self.w_ref_justes = self.w_ref_faux = Fraction(0)
        self.r = self.r_absents = self.r_candidats = self.r_sans_appui = 0
        self.justes = self.faux = self.indecidables = self.non_juges = self.r_incomplets = 0
        self.t = self.e = Fraction(0)
        self.ajoutes = self.ajoutes_non_juges = 0

    def plus(self, autre):
        for k, v in vars(autre).items():
            setattr(self, k, getattr(self, k) + v)
        return self

    def precision(self):
        base = self.w_ref_justes + self.w_ref_faux
        return self.w_ref_justes / base if base else None

    def rendre(self):
        def f(x):
            return None if x is None else {"exact": str(x), "valeur": float(x)}

        return {"codes_reference": self.reference, "justes_reference": self.ref_justes, "faux_reference": self.ref_faux,
                "indecidables_reference": self.ref_indecidables, "non_juges_reference": self.ref_non_juges,
                "justes_reference_ponderes": f(self.w_ref_justes), "precision_reference": f(self.precision()),
                "R": self.r, "R_absents": self.r_absents, "R_devenus_candidats": self.r_candidats,
                "R_sans_preuve_acceptee": self.r_sans_appui,
                "R_juges": self.justes + self.faux + self.indecidables, "R_justes": self.justes, "R_faux": self.faux,
                "R_indecidables": self.indecidables, "R_non_juges": self.non_juges,
                "R_de_documents_incomplets": self.r_incomplets,
                "T": f(self.t), "E": f(self.e), "T_sur_E": f(self.t / self.e) if self.e else None,
                "ajoutes": self.ajoutes, "ajoutes_non_juges": self.ajoutes_non_juges}


def accord(a, b):
    """Deux façons de lire un seuil : le verdict commun, ou None (à arbitrer)."""
    return a if a == b else None


def mesurer_lecture(lecture, ref, avec, jugements):
    langues = sorted({d["langue"] for d in ref.values() if d["langue"]})
    cellules = {lg: {c: Cellule() for c in CASES + (HORS,)} for lg in langues}
    # 1. la référence : la précision de chaque case (étape 0), sur les codes jugés des textes retenus
    for d, doc in ref.items():
        for notation, code in doc["codes"].items():
            if not rendu(lecture, code):
                continue
            g = cellules[doc["langue"]][case_de(code[1], code[2])]
            g.reference += 1
            j = jugements.get((d, notation))
            if j is None:
                g.ref_non_juges += 1
            elif j[0] == "juste":
                g.ref_justes += 1
                g.w_ref_justes += j[1]
            elif j[0] == "indecidable":
                g.ref_indecidables += 1
            else:
                g.ref_faux += 1
                g.w_ref_faux += j[1]
    precisions = {(lg, c): g.precision() for lg, ligne in cellules.items() for c, g in ligne.items()}
    # 2. les retraits et les ajouts
    perdus, liste_ajoutes = [], []
    for d, doc in ref.items():
        autre = avec[d]
        if doc["erreur"] or autre["erreur"]:
            continue                                    # listés à part ; le verdict est alors « non conclusif »
        incomplet = doc["complet"] is not True or autre["complet"] is not True
        for notation in sorted(set(doc["codes"]) | set(autre["codes"])):
            a, b = doc["codes"].get(notation), autre["codes"].get(notation)
            j = jugements.get((d, notation))
            if ajoute(lecture, a, b):
                g = cellules[doc["langue"]][case_de(b[1], b[2])]
                g.ajoutes += 1
                g.ajoutes_non_juges += j is None
                liste_ajoutes.append({"document": d, "notation": notation, "langue": doc["langue"], "statut": b[0],
                                      "case": case_de(b[1], b[2]), "reponse": None if j is None else j[0]})
                continue
            comment = retire(lecture, a, b)
            if comment is None:
                continue
            case = case_de(a[1], a[2])
            g = cellules[doc["langue"]][case]
            g.r += 1
            g.r_incomplets += incomplet
            if comment == "absent":
                g.r_absents += 1
            elif comment == "candidat":
                g.r_candidats += 1
            else:
                g.r_sans_appui += 1
            if j is None:
                g.non_juges += 1
                continue
            reponse, poids = j
            if reponse == "indecidable":
                g.indecidables += 1
                continue
            if reponse == "juste":
                g.justes += 1
                g.t += poids
                perdus.append({"document": d, "notation": notation, "langue": doc["langue"], "case": case,
                               "poids": str(poids)})
            else:
                g.faux += 1
            if case != HORS:                             # E n'est défini que pour les quatre cases (§ 5, C1)
                g.e += poids * precisions[(doc["langue"], case)]

    def somme(gs):
        s = Cellule()
        for g in gs:
            s.plus(g)
        return s

    par_langue = {lg: somme(ligne.values()) for lg, ligne in cellules.items()}
    total = somme(par_langue.values())
    criteres = criteres_de(cellules, total, liste_ajoutes)
    return ({"cellules": {lg: {c: g.rendre() for c, g in ligne.items()} for lg, ligne in cellules.items()},
             "par_langue": {lg: g.rendre() for lg, g in par_langue.items()},
             "total": total.rendre(), "criteres": criteres, "codes_ajoutes": liste_ajoutes}, perdus)


def criteres_de(cellules, total, liste_ajoutes):
    """§ 5, C1, C2, C3, C5. C4 (sorties de la CI inchangées, tests) n'est pas mesurable ici."""
    # C1 : T <= 0,5 x E. Les justes retirés hors des quatre cases n'ont pas d'E : les compter ou non dans T doit
    # donner le même verdict.
    t_cases = sum((g.t for l in cellules.values() for c, g in l.items() if c != HORS), Fraction(0))
    c1 = {"T_quatre_cases": str(t_cases), "T_tous": str(total.t), "E": str(total.e),
          "T_au_plus_la_moitie_de_E": accord(t_cases <= SEUIL_C1 * total.e, total.t <= SEUIL_C1 * total.e)}
    # C2 : « les justes retirés » : en nombre et en poids ; le texte ne dit pas lequel
    c2 = {}
    for lg, ligne in cellules.items():
        g = ligne[MEILLEURE]
        en_nombre = g.justes <= SEUIL_C2 * g.ref_justes
        en_poids = g.t <= SEUIL_C2 * g.w_ref_justes
        c2[lg] = {"justes_de_la_case": g.ref_justes, "justes_retires": g.justes,
                  "poids_justes_de_la_case": str(g.w_ref_justes), "poids_justes_retires": str(g.t),
                  "en_nombre": en_nombre, "en_poids": en_poids, "verdict": accord(en_nombre, en_poids)}
    v = [x["verdict"] for x in c2.values()]
    c2_global = False if False in v else (None if None in v else True)
    # C3 : « au moins 20 codes jugés » : un indécidable est-il un code jugé ? les deux comptes doivent s'accorder
    juges = total.justes + total.faux + total.indecidables
    c3 = {"codes_juges_retires": juges, "dont_indecidables": total.indecidables,
          "au_moins_20": accord(juges >= SEUIL_C3, juges - total.indecidables >= SEUIL_C3)}
    sans = sum(a["reponse"] is None for a in liste_ajoutes)
    c5 = {"ajoutes": len(liste_ajoutes), "sans_jugement": sans, "plus_de_10_sans_jugement": sans > SEUIL_C5}
    return {"C1": c1, "C2": {"par_langue": c2, "verdict": c2_global}, "C3": c3,
            "C4": "hors de l'outil : à vérifier séparément", "C5": c5}


def verdict_de(criteres):
    """§ 5 : C3 faux : non concluante, quoi que disent C1 et C2."""
    c1, c2 = criteres["C1"]["T_au_plus_la_moitie_de_E"], criteres["C2"]["verdict"]
    c3 = criteres["C3"]["au_moins_20"]
    if c3 is False:
        return "non concluante (C3) : reste désactivée"
    if c1 is False or c2 is False:
        return "échoue (" + ", ".join(n for n, v in (("C1", c1), ("C2", c2)) if v is False) + ") : reste désactivée"
    if None in (c1, c2, c3):
        return "à arbitrer : " + ", ".join(n for n, v in (("C1", c1), ("C2", c2), ("C3", c3)) if v is None)
    if criteres["C5"]["plus_de_10_sans_jugement"]:
        return "C1 à C3 tenus, mais non qualifiée avant le jugement des codes ajoutés (C5)"
    return "C1 à C3 tenus ; qualifiée pour activation seulement si C4 tient"


def mesurer(reference, avec_, textes_, retenus_, jugements_):
    retenus = lire_retenus(retenus_)
    textes = lire_textes(textes_, retenus)
    jugements, sans_poids = lire_jugements(jugements_)
    ref, meta_ref = lire_sortie(reference, retenus)
    avec, meta_avec = lire_sortie(avec_, retenus)
    if meta_ref["figuration"] is not None:
        raise EntreeRefusee("la référence déclare `figuration` : la référence est la sortie sans l'option (§ 5)")
    for d in retenus:
        a, b = ref[d], avec[d]
        for doc in (a, b):
            if doc["langue"] is not None and doc["langue"] != textes[d][0]:
                raise EntreeRefusee(f"document {d} : langue de la sortie différente de celle du texte")
            doc["langue"] = textes[d][0]
        # § 5, procédure : mêmes base, K, délai (le parallélisme n'est pas écrit dans les lignes : non contrôlé)
        if not a["erreur"] and not b["erreur"] and a["versions"] != b["versions"]:
            differents = sorted(k for k in set(a["versions"]) | set(b["versions"])
                                if a["versions"].get(k) != b["versions"].get(k))
            raise EntreeRefusee(f"document {d} : versions différentes entre les deux sorties : {differents}")

    transitions = {}
    for d in retenus:
        if ref[d]["erreur"] or avec[d]["erreur"]:
            continue
        for notation, code in ref[d]["codes"].items():
            b = avec[d]["codes"].get(notation)
            k = f"{code[0]} -> {'absent' if b is None else b[0]}"
            transitions[k] = transitions.get(k, 0) + 1

    lectures, perdus = {}, {}
    for l in LECTURES:
        lectures[l], p = mesurer_lecture(l, ref, avec, jugements)
        for x in p:
            perdus.setdefault((x["document"], x["notation"]), dict(x, lectures=[]))["lectures"].append(l)

    erreurs = [{"document": d, "sortie": nom, "code": s[d]["erreur"]}
               for nom, s in (("reference", ref), ("avec", avec)) for d in sorted(retenus) if s[d]["erreur"]]
    verdicts = {l: verdict_de(lectures[l]["criteres"]) for l in LECTURES}
    if erreurs:
        verdict = "non conclusif : documents retenus en erreur (leurs codes ne sont pas comparés)"
    elif meta_avec["figuration"] is None:
        verdict = "sans objet : la sortie `--avec` ne déclare aucune règle de figuration"
    elif len(set(verdicts.values())) > 1:
        verdict = "à arbitrer : les deux lectures de « candidat » ne concluent pas de même"
    else:
        verdict = verdicts[LECTURES[0]]

    def lecture_ms(s):
        v = [s[d]["lecture_ms"] for d in retenus]
        return None if any(x is None for x in v) else sum(v)

    ms_ref, ms_avec = lecture_ms(ref), lecture_ms(avec)
    resultat = {
        "outil": "mesure_figuration.py",
        "entrees": {"reference": meta_ref, "avec": meta_avec,
                    "jugements": {"fichier": str(jugements_), "jugements": len(jugements), "sans_poids": sans_poids},
                    "documents_retenus": len(retenus)},
        "documents": {"en_erreur": erreurs,
                      "incomplets_reference": sorted(d for d in retenus if ref[d]["complet"] is not True),
                      "incomplets_avec": sorted(d for d in retenus if avec[d]["complet"] is not True)},
        "temps_de_lecture_ms": {"reference": ms_ref, "avec": ms_avec,
                                "ajoute": None if None in (ms_ref, ms_avec) else ms_avec - ms_ref},
        "transitions_de_statut": dict(sorted(transitions.items())),
        "lectures": lectures,
        "verdicts_par_lecture": verdicts,
        "verdict": verdict,
    }
    lignes = [dict(x, texte=textes[x["document"]][1]) for _, x in sorted(perdus.items())]
    return resultat, lignes


# --- Sorties -----------------------------------------------------------------------------------------------------------

def markdown(r):
    def v(x):
        return "-" if x is None else f"{x['valeur']:.2f}"

    def p(x):
        return "-" if x is None else f"{100 * x['valeur']:.1f} %"

    def ok(x):
        return {True: "tenu", False: "non tenu", None: "à arbitrer"}[x]

    fig = r["entrees"]["avec"]["figuration"]
    m = ["# Effet de l'option --figuration (spécification § 5)", "",
         f"Règles déclarées : {', '.join(fig) if fig else 'aucune'}. Documents retenus : "
         f"{r['entrees']['documents_retenus']} ; en erreur : {len(r['documents']['en_erreur'])} ; incomplets : "
         f"{len(r['documents']['incomplets_reference'])} (référence), {len(r['documents']['incomplets_avec'])} (avec).",
         "", f"**Verdict : {r['verdict']}**", ""]
    ms = r["temps_de_lecture_ms"]["ajoute"]
    m += [f"Temps de lecture ajouté : {'-' if ms is None else f'{ms:.0f} ms'}.", ""]
    tetes = ["langue", "case", "codes réf.", "précision réf.", "R", "R justes", "R faux", "R indéc.", "R non jugés",
             "T", "E", "T/E", "ajoutés", "ajoutés non jugés"]
    for nom, l in r["lectures"].items():
        m += [f"## Lecture « {nom} »", "", f"Verdict de cette lecture : {r['verdicts_par_lecture'][nom]}.", "",
              "| " + " | ".join(tetes) + " |", "|" + "---|" * len(tetes)]
        lignes = [(lg, c, g) for lg, ligne in l["cellules"].items() for c, g in ligne.items()]
        lignes += [(lg, "toutes", g) for lg, g in l["par_langue"].items()]
        lignes += [("toutes", "toutes", l["total"])]
        for lg, c, g in lignes:
            cols = [lg, c, g["codes_reference"], p(g["precision_reference"]), g["R"], g["R_justes"], g["R_faux"],
                    g["R_indecidables"], g["R_non_juges"], v(g["T"]), v(g["E"]), v(g["T_sur_E"]), g["ajoutes"],
                    g["ajoutes_non_juges"]]
            m.append("| " + " | ".join(str(x).replace("|", "\\|") for x in cols) + " |")
        cr = l["criteres"]
        t = l["total"]
        m += ["", f"- |R| = {t['R']} (absents {t['R_absents']}, devenus candidats {t['R_devenus_candidats']}, sans "
                  f"preuve acceptée {t['R_sans_preuve_acceptee']}) ; dont de documents incomplets : "
                  f"{t['R_de_documents_incomplets']}.",
              f"- C1 : {ok(cr['C1']['T_au_plus_la_moitie_de_E'])} (T = {float(Fraction(cr['C1']['T_tous'])):.2f}, dont "
              f"quatre cases {float(Fraction(cr['C1']['T_quatre_cases'])):.2f} ; E = {float(Fraction(cr['C1']['E'])):.2f}).",
              f"- C2 : {ok(cr['C2']['verdict'])} (" + " ; ".join(
                  f"{lg} : {x['justes_retires']}/{x['justes_de_la_case']} justes, {ok(x['verdict'])}"
                  for lg, x in cr["C2"]["par_langue"].items()) + ").",
              f"- C3 : {ok(cr['C3']['au_moins_20'])} ({cr['C3']['codes_juges_retires']} codes jugés retirés).",
              f"- C4 : {cr['C4']}.",
              f"- C5 : {cr['C5']['ajoutes']} codes ajoutés, {cr['C5']['sans_jugement']} sans jugement"
              + (" : plus de 10, jugement requis." if cr["C5"]["plus_de_10_sans_jugement"] else "."), ""]
    m += ["## Statut dans la référence -> statut avec l'option", "", "| transition | codes |", "|---|---|"]
    m += [f"| {k} | {n} |" for k, n in r["transitions_de_statut"].items()]
    return "\n".join(m) + "\n"


def refuser_dans_un_depot(chemin):
    """Le fichier interne porte des textes : jamais dans un dépôt."""
    for parent in Path(chemin).resolve().parents:
        if (parent / ".git").exists():
            raise EntreeRefusee(f"{chemin} : --interne doit être hors de tout dépôt ({parent} en est un)")


def principal(argv=None):
    a = argparse.ArgumentParser(description="Mesure de --figuration (FIGURATION_ET_MENTION.md, § 5)")
    for nom in ("reference", "avec", "textes", "retenus", "jugements", "json", "md", "interne"):
        a.add_argument(f"--{nom}", required=True)
    o = a.parse_args(argv)
    try:
        refuser_dans_un_depot(o.interne)
        entrees = {Path(x).resolve() for x in (o.reference, o.avec, o.textes, o.retenus, o.jugements)}
        sorties = [Path(x).resolve() for x in (o.json, o.md, o.interne)]
        if len(set(sorties)) != 3 or entrees & set(sorties):
            raise EntreeRefusee("les fichiers de sortie doivent être distincts entre eux et des entrées")
        resultat, perdus = mesurer(o.reference, o.avec, o.textes, o.retenus, o.jugements)
    except EntreeRefusee as e:
        print(f"refus : {e}", file=sys.stderr)
        return 2
    fd = os.open(o.interne, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.writelines(json.dumps(x, ensure_ascii=False) + "\n" for x in perdus)
    Path(o.json).write_text(json.dumps(resultat, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    Path(o.md).write_text(markdown(resultat), encoding="utf-8")
    print(resultat["verdict"])
    return 0


if __name__ == "__main__":
    sys.exit(principal())
