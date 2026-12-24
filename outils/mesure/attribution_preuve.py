"""Attribution par la preuve : la précision et le volume des codes rendus, selon la définition compilée et la preuve.

Pourquoi en Python (docs/ARCHITECTURE_LANGAGES.md, § 5) : cet outil est un analyseur externe des sorties JSON de la
commande, indépendant du moteur, comme les autres outils de outils/mesure/. Il appartient à « la mesure et les
expériences » (§ 5, règle 4) : il n'importe rien de oedipamaas/, ne recalcule rien du moteur, et le moteur ne dépend
pas de lui.

Spécification : étape 0 de la V1, partie B (§§ B1 à B6), citée ci-dessous sous la forme « spéc. § Bn ».
Documentation : outils/mesure/ATTRIBUTION_PREUVE.md.

Usage : python3 outils/mesure/attribution_preuve.py SORTIE.jsonl [SORTIE2.jsonl ...]
            [--jugements JUGEMENTS.jsonl] --json RESULTAT.json --md RESULTAT.md
            [--echantillon-faux N --graine G [--faux-a-classer FAUX.jsonl]]

Les indicateurs par famille (spéc. § B6) disent qu'une prémisse est ouverte ou incomplète : un indicateur n'est pas une
cause.

Code de sortie : 0 ; 2 sur une entrée refusée (rien n'est alors écrit)."""
import argparse
import hashlib
import json
import sys
from fractions import Fraction
from pathlib import Path

DEFINITIONS = ("compilee", "partielle", "non_prise_en_charge")                      # spéc. § B2, compilation.statut
APPUIS = ("mot_egal_type", "direct", "inclusion", None)                             # spéc. § B2, usage.appui_lexical
# spéc. § B2 : « inclusion entre sens » regroupe direct et inclusion, rapportés aussi séparément ; null est à part
COLONNES = ("mot_egal_type", "inclusion_entre_sens", "direct", "inclusion", "aucune")
USAGES = ("certifie", "appui_lexical_direct", "exploratoire", "hors_usage")
REPONSES = ("juste", "fausse", "trop_generale", "indecidable")                      # spéc. § B1
CHAMPS_JUGEMENT = ("document", "notation", "reponse", "poids")
VERDICTS = ("accepte", "rejete", "non_verifie")                                     # vocabulaire du protocole

# spéc. § B6 : les familles du § 2 et leurs indicateurs, lus dans la preuve
COMPILATION = "compilation_des_definitions"
ALIGNEMENT = "alignement_lexical"
INTERPRETATION = "interpretation_syntaxique_et_semantique"
SENS = "selection_des_sens"
RAISONNEMENT = "raisonnement_formel"
NON_CLASSEE = "non_classee"
FAMILLES = (COMPILATION, ALIGNEMENT, INTERPRETATION, SENS, RAISONNEMENT)
FAMILLE_DE_NATURE = {"connaissance_non_attestee": ALIGNEMENT,                       # spéc. § B6
                     "designation": INTERPRETATION, "identite": INTERPRETATION,
                     "lecture_sens": SENS, "inventaire_non_exhaustif": SENS}
APPUIS_DE_SENS = ("direct", "inclusion")                                            # spéc. § B6 : un sens supposé
CASES = tuple((d, p) for d in ("compilee", "partielle") for p in ("mot_egal_type", "inclusion_entre_sens"))
AVERTISSEMENT = ("Un indicateur n'est pas une cause : il dit qu'une prémisse de cette famille est ouverte ou "
                 "incomplète. Un code peut porter plusieurs indicateurs, un code juste aussi. La cause d'un faux n'est "
                 "établie que par un classement manuel.")
NON_DETECTABLE = ("Les erreurs de lecture du texte (négation, complément de nom, support) ne laissent pas de trace dans "
                  "la preuve : non détectables ici.")
SANS_TRACE = ("Le raisonnement formel ne laisse aucune trace dans une preuve acceptée : il est compté à part (preuves "
              "rejetées, codes hors_usage), sans étiqueter de code ; voir les contre-modèles et les oracles "
              "indépendants. Le noyau n'est pas mis en cause quand une conclusion valide repose sur une prémisse fausse.")


class EntreeRefusee(Exception):
    """Spéc. § B4 : erreurs sans repli ; le message donne le fichier, la ligne et le chemin du champ."""


# --- Lecture -----------------------------------------------------------------------------------------------------------

def _constante_refusee(nom):
    raise ValueError(f"constante {nom} non admise")


def lire_jsonl(chemin, empreinte):
    """(numéro de ligne, objet) pour chaque ligne non vide ; `empreinte` reçoit tous les octets du fichier (spéc. § B3)."""
    try:
        flux = open(chemin, "rb")
    except OSError as e:
        raise EntreeRefusee(f"{chemin} : illisible ({e.strerror})") from e
    with flux:
        for n, octets in enumerate(flux, 1):
            empreinte.update(octets)
            if not octets.strip():
                continue
            try:
                # parse_float=Fraction : un poids écrit 0.1 vaut exactement 1/10
                objet = json.loads(octets.decode("utf-8"), parse_float=Fraction, parse_constant=_constante_refusee)
            except ValueError as e:
                raise EntreeRefusee(f"{chemin}:{n} : ligne JSON illisible ({type(e).__name__})") from e
            if not isinstance(objet, dict):
                raise EntreeRefusee(f"{chemin}:{n} : un objet JSON est attendu")
            yield n, objet


TYPES = {str: "une chaîne", dict: "un objet", list: "une liste", bool: "un booléen"}


def champ(objet, nom, type_attendu, lieu, chemin):
    """Spéc. § B4 : un champ attendu absent (ou d'un autre type) est une erreur qui donne son chemin."""
    ici = f"{chemin}.{nom}" if chemin else nom
    if not isinstance(objet, dict) or nom not in objet:
        raise EntreeRefusee(f"{lieu} : champ attendu absent : {ici}")
    v = objet[nom]
    if type_attendu is not None and not isinstance(v, type_attendu):
        raise EntreeRefusee(f"{lieu} : {ici} : {TYPES[type_attendu]} est attendu")
    return v


def parmi(valeur, admises, lieu, chemin):
    if not (valeur is None or isinstance(valeur, str)) or valeur not in admises:
        raise EntreeRefusee(f"{lieu} : {chemin} : valeur inconnue : {valeur!r}")
    return valeur


def poids_de(v, lieu):
    """Spéc. §§ B1 et B4 : fraction en chaîne ou nombre > 0."""
    if isinstance(v, bool) or not isinstance(v, (int, str, Fraction)):
        raise EntreeRefusee(f"{lieu} : poids : un nombre ou une fraction en chaîne est attendu")
    try:
        p = Fraction(v)
    except (ValueError, ZeroDivisionError) as e:
        raise EntreeRefusee(f"{lieu} : poids illisible : {v!r}") from e
    if p <= 0:
        raise EntreeRefusee(f"{lieu} : poids {v} : il doit être > 0")
    return p


def lire_jugements(chemin):
    """Spéc. § B1 : {(document, notation): (reponse, poids)} et la description du fichier.
    ATTRIBUTION_PREUVE.md, § Entrées (revue de l'étape 0, R4, option a) : les lignes sans champ `poids` (elles valent 1) sont
    comptées (`sans_poids`) ; `melange_pondere` dit qu'un même fichier en a et a aussi des lignes pondérées. Ni refus, ni
    changement des estimations."""
    h = hashlib.sha256()
    jugements, ignores, pondere, sans_poids = {}, {}, False, 0
    for n, o in lire_jsonl(chemin, h):
        lieu = f"{chemin}:{n}"
        cle = (champ(o, "document", str, lieu, ""), champ(o, "notation", str, lieu, ""))
        reponse = parmi(champ(o, "reponse", str, lieu, ""), REPONSES, lieu, "reponse")
        if "poids" in o:
            pondere = True
        else:
            sans_poids += 1
        poids = poids_de(o.get("poids", 1), lieu)
        if cle in jugements:                                                        # spéc. § B4
            raise EntreeRefusee(f"{lieu} : jugement en double : document {cle[0]}, notation {cle[1]}")
        jugements[cle] = (reponse, poids)
        for k in o:
            if k not in CHAMPS_JUGEMENT:                                            # dits, jamais ignorés en silence
                ignores[k] = ignores.get(k, 0) + 1
    description = {"fichier": str(chemin), "sha256": h.hexdigest(), "jugements": len(jugements),
                   "poids_donnes": pondere, "sans_poids": sans_poids, "melange_pondere": pondere and sans_poids > 0,
                   "champs_ignores": ignores}
    return jugements, description


def avertissement_melange(j):
    """ATTRIBUTION_PREUVE.md, § Entrées : la ligne écrite dans le .md et sur stderr ; None sans mélange."""
    if j is None or not j["melange_pondere"]:
        return None
    return (f"Avertissement : le fichier de jugements mêle des lignes pondérées et non pondérées ; {j['sans_poids']} sur "
            f"{j['jugements']} n'ont pas de champ poids et valent 1 dans les estimations pondérées.")


# --- Comptes -----------------------------------------------------------------------------------------------------------

class Groupe:
    """Les compteurs d'une case (spéc. § B3, « mêmes colonnes »)."""

    def __init__(self):
        self.codes = self.preuves = self.juges = 0
        self.justes = self.faux = self.trop_generales = self.indecidables = 0
        self.w_juges = self.w_justes = self.w_faux = Fraction(0)

    def ajouter(self, preuves, jugement):
        self.codes += 1
        self.preuves += preuves
        if jugement is None:
            return
        reponse, poids = jugement
        self.juges += 1
        self.w_juges += poids
        if reponse == "juste":
            self.justes += 1
            self.w_justes += poids
        elif reponse == "indecidable":                                              # spéc. § B1 : hors dénominateur
            self.indecidables += 1
        else:                                                                       # spéc. § B1 : trop_generale compte faux
            self.faux += 1
            self.w_faux += poids
            if reponse == "trop_generale":
                self.trop_generales += 1

    def rendre(self, total, avec_jugements, pondere):
        def part(a, b):
            return float(Fraction(a) / b) if b else None

        r = {"codes": self.codes,
             "part_du_volume": part(self.codes, total.codes),
             "part_du_volume_ponderee": part(self.w_juges, total.w_juges) if pondere else None,
             "preuves_acceptees": self.preuves}
        if avec_jugements:
            r.update({"juges": self.juges, "justes": self.justes, "faux": self.faux,
                      "dont_trop_generales": self.trop_generales, "indecidables": self.indecidables,
                      "precision_ponderee": part(self.w_justes, self.w_justes + self.w_faux),
                      "part_des_justes": part(self.w_justes, total.w_justes)})
        return r

    def rendre_indicateur(self, total, avec_jugements, pondere):
        """Spéc. § B6 : les colonnes de la case, plus la part des faux jugés de la langue qui portent l'indicateur."""
        r = self.rendre(total, avec_jugements, pondere)
        if avec_jugements:
            r["part_des_faux"] = float(Fraction(self.faux, total.faux)) if total.faux else None
            r["part_des_faux_ponderee"] = float(self.w_faux / total.w_faux) if pondere and total.w_faux else None
        return r


class Langue:
    def __init__(self):
        self.documents = 0
        self.total = Groupe()
        self.certifies = Groupe()
        self.tableau = {d: {c: Groupe() for c in COLONNES} for d in DEFINITIONS}
        self.usages = {u: Groupe() for u in USAGES}
        self.natures = {}
        self.raisons = {}
        self.omis = {}
        # spéc. § B6
        self.familles = {f: Groupe() for f in FAMILLES if f != RAISONNEMENT}
        self.indicateurs = {}
        self.combinaisons = {}
        self.non_classees = {}
        self.verdicts = {v: 0 for v in VERDICTS}
        self.faux_rejetees = 0
        self.faux_par_case = {case: [] for case in CASES}

    def rendre_familles(self, avec_jugements, pondere):
        """Spéc. § B6 : les tableaux des familles, par langue."""
        def r(g):
            return g.rendre_indicateur(self.total, avec_jugements, pondere)

        hors_usage = self.usages["hors_usage"]
        formel = {"preuves_rejetees": self.verdicts["rejete"], "preuves_non_verifiees": self.verdicts["non_verifie"],
                  "codes_hors_usage": hors_usage.codes}
        if avec_jugements:
            formel.update({"preuves_rejetees_de_codes_faux": self.faux_rejetees, "codes_hors_usage_faux": hors_usage.faux})
        ordre = [f for f in FAMILLES + (NON_CLASSEE,) if f in self.indicateurs]
        return {"par_famille": {f: r(g) for f, g in self.familles.items()},
                "par_indicateur": {f: {k: r(self.indicateurs[f][k]) for k in sorted(self.indicateurs[f])} for f in ordre},
                "par_combinaison": {k: r(self.combinaisons[k]) for k in sorted(self.combinaisons)},
                "raisonnement_formel": formel,
                "natures_non_classees": dict(sorted(self.non_classees.items()))}

    def rendre(self, avec_jugements, pondere):
        def r(g):
            return g.rendre(self.total, avec_jugements, pondere)

        d = {"documents": self.documents,
             "total": r(self.total),
             "tableau": {d_: {c: r(g) for c, g in ligne.items()} for d_, ligne in self.tableau.items()},
             "certifies": r(self.certifies),
             "par_usage": {u: r(g) for u, g in self.usages.items()},
             "par_natures_hypotheses": {k: r(self.natures[k]) for k in sorted(self.natures)},
             "raisons_de_compilation": {k: dict(sorted(v.items())) for k, v in sorted(self.raisons.items())},
             "familles": self.rendre_familles(avec_jugements, pondere),
             "codes_omis_par_usage": dict(sorted(self.omis.items()))}
        if avec_jugements:
            d["jointure"] = {"codes_juges_retrouves": self.total.juges,
                             "codes_sans_jugement": self.total.codes - self.total.juges}
        return d


def compter_code(code, langue, document, jugements, vus, lieu, chemin):
    """Spéc. § B2 : lit un code, sans rien recalculer du moteur."""
    notation = champ(code, "notation", str, lieu, chemin)
    if notation in vus:
        raise EntreeRefusee(f"{lieu} : {chemin}.notation : notation en double dans le document {document} : {notation}")
    vus.add(notation)

    compilation = champ(code, "compilation", dict, lieu, chemin)
    definition = parmi(champ(compilation, "statut", str, lieu, f"{chemin}.compilation"), DEFINITIONS, lieu,
                       f"{chemin}.compilation.statut")
    raisons = champ(compilation, "raisons", list, lieu, f"{chemin}.compilation")

    usage = champ(code, "usage", dict, lieu, chemin)
    classe = parmi(champ(usage, "classe", str, lieu, f"{chemin}.usage"), USAGES, lieu, f"{chemin}.usage.classe")
    appui = parmi(champ(usage, "appui_lexical", None, lieu, f"{chemin}.usage"), APPUIS, lieu,
                  f"{chemin}.usage.appui_lexical")

    exploitabilite = champ(code, "exploitabilite", dict, lieu, chemin)
    exploitable = champ(exploitabilite, "exploitable", bool, lieu, f"{chemin}.exploitabilite")
    if exploitable != (classe == "certifie"):                                       # spéc. § A1 : certifie ⇔ exploitable
        raise EntreeRefusee(f"{lieu} : {chemin} : usage.classe {classe} contredit exploitabilite.exploitable "
                            f"{str(exploitable).lower()}")

    natures = set()                                                                 # spéc. § B2 : telles qu'écrites
    for i, h in enumerate(champ(code, "hypotheses", list, lieu, chemin)):
        natures.add(champ(h, "nature", str, lieu, f"{chemin}.hypotheses[{i}]"))
        champ(h, "contenu", None, lieu, f"{chemin}.hypotheses[{i}]")
    combinaison = " + ".join(sorted(natures)) or "aucune"

    tetes = set()
    for r in raisons:
        if not isinstance(r, str):
            raise EntreeRefusee(f"{lieu} : {chemin}.compilation.raisons : des chaînes sont attendues")
        tete = r.split("(", 1)[0]                                                   # la tête du terme, sans ses arguments
        if not tete.isidentifier():                                                 # sinon du texte pourrait sortir
            raise EntreeRefusee(f"{lieu} : {chemin}.compilation.raisons : un terme est attendu")
        tetes.add(tete)

    satisfaction = champ(code, "satisfaction", dict, lieu, chemin)
    verdicts = {v: 0 for v in VERDICTS}
    for i, p in enumerate(champ(satisfaction, "preuves", list, lieu, f"{chemin}.satisfaction")):
        ici = f"{chemin}.satisfaction.preuves[{i}]"
        verdicts[parmi(champ(p, "verificateur", str, lieu, ici), VERDICTS, lieu, f"{ici}.verificateur")] += 1
    preuves = verdicts["accepte"]

    jugement = jugements.get((document, notation)) if jugements is not None else None

    groupes = [langue.total, langue.usages[classe], langue.natures.setdefault(combinaison, Groupe()),
               langue.tableau[definition][appui or "aucune"]]
    if appui in ("direct", "inclusion"):
        groupes.append(langue.tableau[definition]["inclusion_entre_sens"])
    if classe == "certifie":
        groupes.append(langue.certifies)
    for g in groupes:
        g.ajouter(preuves, jugement)

    compter_familles(langue, document, notation, definition, appui, natures, tetes, verdicts, preuves, jugement)
    compte = langue.raisons.setdefault(definition, {})
    for t in tetes:
        compte[t] = compte.get(t, 0) + 1
    return (document, notation)


def indicateurs_de(definition, appui, natures, tetes):
    """Spéc. § B6 : {famille: [indicateurs]} d'un code ; une nature inconnue va en « non classée », jamais ignorée.
    Le raisonnement formel n'a pas d'indicateur par code (compté à part, voir Langue.rendre_familles)."""
    r = {}
    if definition != "compilee":
        r[COMPILATION] = [f"compilation_{definition}"] + [f"raison:{t}" for t in sorted(tetes)]
    for n in sorted(natures):
        r.setdefault(FAMILLE_DE_NATURE.get(n, NON_CLASSEE), []).append(f"hypothese:{n}")
    if appui in APPUIS_DE_SENS:
        r.setdefault(SENS, []).append(f"appui:{appui}")
    return {f: r[f] for f in FAMILLES + (NON_CLASSEE,) if f in r}


def compter_familles(langue, document, notation, definition, appui, natures, tetes, verdicts, preuves, jugement):
    """Spéc. § B6 : multi-étiquettes ; un code compte une fois par famille et une fois par indicateur."""
    indicateurs = indicateurs_de(definition, appui, natures, tetes)
    for famille, noms in indicateurs.items():
        langue.familles.setdefault(famille, Groupe()).ajouter(preuves, jugement)
        groupes = langue.indicateurs.setdefault(famille, {})
        for nom in noms:
            groupes.setdefault(nom, Groupe()).ajouter(preuves, jugement)
    combinaison = " + ".join(indicateurs) or "aucune"
    langue.combinaisons.setdefault(combinaison, Groupe()).ajouter(preuves, jugement)
    for n in natures:
        if n not in FAMILLE_DE_NATURE:
            langue.non_classees[n] = langue.non_classees.get(n, 0) + 1
    for v, k in verdicts.items():
        langue.verdicts[v] += k
    if jugement is not None and jugement[0] in ("fausse", "trop_generale"):         # spéc. § B1 : trop_generale compte faux
        langue.faux_rejetees += verdicts["rejete"]
        case = (definition, "inclusion_entre_sens" if appui in APPUIS_DE_SENS else appui)
        if case in langue.faux_par_case:
            langue.faux_par_case[case].append((document, notation, indicateurs))


def tirer_faux(langues, n, graine):
    """Spéc. § B6 : par langue et par case des quatre cases, N faux jugés (tous s'il y en a moins), tirés par la graine
    publique : les N plus petits SHA-256 de « graine, document, notation ». Uniforme (le poids n'intervient pas),
    reproductible, indépendant de l'ordre des entrées. La ligne ne porte aucun texte."""
    def rang(f):
        return hashlib.sha256(json.dumps([graine, f[0], f[1]], ensure_ascii=False).encode("utf-8")).digest()

    lignes, comptes = [], {}
    for nom in sorted(langues):
        comptes[nom] = {}
        for case in CASES:
            faux = langues[nom].faux_par_case[case]
            tires = sorted(faux, key=rang)[:n]
            etiquette = " x ".join(case)
            comptes[nom][etiquette] = {"faux": len(faux), "tires": len(tires)}
            lignes += [{"document": d, "notation": c, "langue": nom, "case": etiquette, "indicateurs": i}
                       for d, c, i in tires]
        total = langues[nom].total.faux
        comptes[nom]["hors_des_quatre_cases"] = {"faux": total - sum(len(v) for v in langues[nom].faux_par_case.values()),
                                                 "tires": 0}
    return {"n": n, "graine": graine, "cases": comptes, "lignes": lignes}


def calculer(sorties, chemin_jugements=None, echantillon_faux=None, graine=None):
    """Spéc. § B3 : le résultat, en un dict prêt pour JSON. Une seule passe, ligne par ligne."""
    if echantillon_faux is None:
        if graine is not None:
            raise EntreeRefusee("--graine ne sert qu'avec --echantillon-faux")
    else:                                                                           # spéc. § B6
        if echantillon_faux <= 0:
            raise EntreeRefusee("--echantillon-faux : un entier > 0 est attendu")
        if graine is None:
            raise EntreeRefusee("--echantillon-faux demande une graine publique (--graine)")
        if chemin_jugements is None:
            raise EntreeRefusee("--echantillon-faux demande des jugements (--jugements) : sans eux, aucun faux")
    jugements, desc_jugements = (None, None)
    if chemin_jugements is not None:
        jugements, desc_jugements = lire_jugements(chemin_jugements)
    langues, protocoles, erreurs, entrees = {}, {}, [], []
    documents_vus, retrouves, total_documents = {}, set(), 0
    for chemin in sorties:
        h = hashlib.sha256()
        lignes = 0
        for n, o in lire_jsonl(chemin, h):
            lieu = f"{chemin}:{n}"
            lignes += 1
            total_documents += 1
            protocole = champ(o, "protocole", str, lieu, "")
            protocoles[protocole] = protocoles.get(protocole, 0) + 1
            erreur = champ(o, "erreur", None, lieu, "")
            document = champ(o, "document", None, lieu, "")
            if document is not None:
                if not isinstance(document, str):
                    raise EntreeRefusee(f"{lieu} : document : une chaîne est attendue")
                if document in documents_vus:
                    raise EntreeRefusee(f"{lieu} : document en double : {document} (déjà en {documents_vus[document]})")
                documents_vus[document] = lieu
            if erreur is not None:                                                  # spéc. § B4 : compté et listé
                # le message n'est pas recopié : il peut contenir le texte du document
                erreurs.append({"document": document, "fichier": str(chemin), "ligne": n,
                                "code": champ(erreur, "code", str, lieu, "erreur")})
                continue
            if document is None:
                raise EntreeRefusee(f"{lieu} : document : une chaîne est attendue")
            versions = champ(o, "versions", dict, lieu, "")
            ls = champ(versions, "langues", dict, lieu, "versions")
            nom = champ(ls, "texte", str, lieu, "versions.langues")                  # spéc. § B3 : par langue (du texte)
            langue = langues.setdefault(nom, Langue())
            langue.documents += 1
            vus = set()
            for i, code in enumerate(champ(o, "codes", list, lieu, "")):
                cle = compter_code(code, langue, document, jugements, vus, lieu, f"codes[{i}]")
                if jugements is not None and cle in jugements:
                    retrouves.add(cle)
            if "usages_filtres" in o:                                               # une sortie filtrée le dit
                filtres = champ(o, "usages_filtres", dict, lieu, "")
                for k, v in champ(filtres, "omis", dict, lieu, "usages_filtres").items():
                    if isinstance(v, bool) or not isinstance(v, int):
                        raise EntreeRefusee(f"{lieu} : usages_filtres.omis.{k} : un entier est attendu")
                    langue.omis[k] = langue.omis.get(k, 0) + v
        entrees.append({"fichier": str(chemin), "sha256": h.hexdigest(), "documents": lignes})

    avec = jugements is not None
    pondere = avec and desc_jugements["poids_donnes"]
    resultat = {
        "outil": "outils/mesure/attribution_preuve.py",
        "entrees": {"sorties": entrees, "jugements": desc_jugements},
        "protocoles_lus": dict(sorted(protocoles.items())),
        "documents": {"total": total_documents, "en_erreur": len(erreurs), "liste_en_erreur": erreurs},
        "familles": {"avertissement": AVERTISSEMENT, "non_detectable": NON_DETECTABLE, "raisonnement_formel": SANS_TRACE},
        "langues": {nom: langues[nom].rendre(avec, pondere) for nom in sorted(langues)},
    }
    if avec:                                                                        # spéc. § B3 : comptes de jointure
        sans_code = [{"document": d, "notation": c} for d, c in sorted(set(jugements) - retrouves)]
        resultat["jointure"] = {"jugements": len(jugements), "codes_juges_retrouves": len(retrouves),
                                "jugements_sans_code": len(sans_code), "liste_jugements_sans_code": sans_code,
                                "codes_sans_jugement": sum(l.total.codes - l.total.juges for l in langues.values())}
    if echantillon_faux is not None:
        resultat["echantillon_faux"] = tirer_faux(langues, echantillon_faux, graine)
    return resultat


# --- Markdown ----------------------------------------------------------------------------------------------------------

def cellule(v):
    return str(v).replace("|", "\\|").replace("\n", " ")


def pourcent(v):
    return "-" if v is None else f"{100 * v:.1f} %"


def table(entetes, lignes):
    sortie = ["| " + " | ".join(entetes) + " |", "|" + "---|" * len(entetes)]
    sortie += ["| " + " | ".join(cellule(x) for x in ligne) + " |" for ligne in lignes]
    return sortie + [""]


def colonnes(g, avec, pondere):
    c = [g["codes"], pourcent(g["part_du_volume"])]
    if pondere:
        c.append(pourcent(g["part_du_volume_ponderee"]))
    c.append(g["preuves_acceptees"])
    if avec:
        c += [g["juges"], g["justes"], g["faux"], g["indecidables"], pourcent(g["precision_ponderee"]),
              pourcent(g["part_des_justes"])]
    return c


def table_familles(l, avec, pondere):
    """Spéc. § B6 : les tableaux d'une langue (mêmes colonnes pour les familles, les indicateurs, les combinaisons)."""
    f = l["familles"]
    tetes = ["codes", "part des codes"]
    if avec:
        tetes += ["jugés", "justes", "faux", "précision pondérée", "part des justes", "part des faux"]
        if pondere:
            tetes.append("part des faux pondérée")

    def c(g):
        r = [g["codes"], pourcent(g["part_du_volume"])]
        if avec:
            r += [g["juges"], g["justes"], g["faux"], pourcent(g["precision_ponderee"]), pourcent(g["part_des_justes"]),
                  pourcent(g["part_des_faux"])]
            if pondere:
                r.append(pourcent(g["part_des_faux_ponderee"]))
        return r

    m = ["### Familles d'erreurs : indicateurs", "", f"**{AVERTISSEMENT}**", "", NON_DETECTABLE, "",
         "Multi-étiquettes : les parts ne s'additionnent pas à 100 %.", ""]
    m += table(["famille"] + tetes, [[k] + c(g) for k, g in f["par_famille"].items()])
    m += ["#### Raisonnement formel (compté à part)", "", SANS_TRACE, ""]
    m += table(["compte", "valeur"], list(f["raisonnement_formel"].items()))
    m += ["#### Par indicateur", ""]
    m += table(["famille", "indicateur"] + tetes,
               [[fam, k] + c(g) for fam, groupes in f["par_indicateur"].items() for k, g in groupes.items()])
    m += ["#### Par combinaison de familles", ""]
    m += table(["familles"] + tetes, [[k] + c(g) for k, g in f["par_combinaison"].items()])
    non = f["natures_non_classees"]
    m += ["Natures d'hypothèses non classées : "
          + (", ".join(f"{k} ({n} codes)" for k, n in non.items()) if non else "aucune") + ".", ""]
    return m


def rendre_markdown(r):
    avec = r["entrees"]["jugements"] is not None
    pondere = avec and r["entrees"]["jugements"]["poids_donnes"]
    tetes = ["codes", "part du volume"] + (["part du volume pondérée (codes jugés)"] if pondere else [])
    tetes += ["preuves acceptées"]
    if avec:
        tetes += ["jugés", "justes", "faux", "indécidables", "précision pondérée", "part des justes"]
    m = ["# Attribution par la preuve", "",
         "Aucun intervalle de confiance : les précisions par case sont descriptives. La décision de qualification reste "
         "au § 7.3 du banc comparatif, sur la sortie certifiée. Les mesures hors de la ligne « certifiés » portent sur "
         "des propositions, sans garantie.", "", "## Entrées", ""]
    fichiers = [(e["fichier"], e["sha256"]) for e in r["entrees"]["sorties"]]
    if avec:
        fichiers.append((r["entrees"]["jugements"]["fichier"], r["entrees"]["jugements"]["sha256"]))
    m += table(["fichier", "SHA-256"], fichiers)
    m += ["Protocole lu : " + (", ".join(f"{p} ({n} documents)" for p, n in r["protocoles_lus"].items()) or "aucun") + ".",
          "", f"Documents : {r['documents']['total']}, dont en erreur : {r['documents']['en_erreur']}.", ""]
    if r["documents"]["liste_en_erreur"]:
        m += table(["document", "fichier", "ligne", "code d'erreur"],
                   [(e["document"], e["fichier"], e["ligne"], e["code"]) for e in r["documents"]["liste_en_erreur"]])
    if avec:
        j = r["jointure"]
        m += ["## Jointure", "",
              f"Jugements : {j['jugements']} ; codes jugés retrouvés : {j['codes_juges_retrouves']} ; jugements sans "
              f"code : {j['jugements_sans_code']} ; codes sans jugement : {j['codes_sans_jugement']}.", ""]
        alerte = avertissement_melange(r["entrees"]["jugements"])
        if alerte:
            m += [f"**{alerte}**", ""]
        ignores = r["entrees"]["jugements"]["champs_ignores"]
        if ignores:
            m += ["Champs des jugements non lus : " + ", ".join(f"{k} ({n})" for k, n in sorted(ignores.items())) + ".", ""]
        if j["liste_jugements_sans_code"]:
            m += table(["document", "notation"],
                       [(e["document"], e["notation"]) for e in j["liste_jugements_sans_code"]])
    for nom, l in r["langues"].items():
        m += [f"## Langue : {nom}", "", f"Documents : {l['documents']} ; codes : {l['total']['codes']}.", ""]
        if l["codes_omis_par_usage"]:
            m += ["**Sortie filtrée (option usages) : des codes ne sont pas écrits et ne sont pas comptés ici** : "
                  + ", ".join(f"{k} {n}" for k, n in l["codes_omis_par_usage"].items()) + ".", ""]
        m += ["### Définition × preuve", "",
              "Les quatre cases : compilee et partielle × mot_egal_type et inclusion_entre_sens. Les lignes direct et "
              "inclusion détaillent inclusion_entre_sens ; « aucune » : sans appui lexical (null).", ""]
        m += table(["définition", "preuve"] + tetes,
                   [[d, c] + colonnes(l["tableau"][d][c], avec, pondere) for d in DEFINITIONS for c in COLONNES])
        m += ["### Sortie certifiée", ""]
        m += table(tetes, [colonnes(l["certifies"], avec, pondere)])
        m += ["### Par usage", ""]
        m += table(["usage"] + tetes, [[u] + colonnes(g, avec, pondere) for u, g in l["par_usage"].items()])
        m += ["### Par natures d'hypothèses", ""]
        m += table(["natures"] + tetes,
                   [[k] + colonnes(g, avec, pondere) for k, g in l["par_natures_hypotheses"].items()])
        m += table_familles(l, avec, pondere)
    e = r.get("echantillon_faux")
    if e:
        m += ["## Échantillon de faux à classer à la main", "",
              f"N = {e['n']} par langue et par case, graine {e['graine']}. L'outil prépare la liste, il ne classe rien.",
              ""]
        m += table(["langue", "case", "faux jugés", "tirés"],
                   [[nom, case, v["faux"], v["tires"]] for nom, cases in e["cases"].items() for case, v in cases.items()])
    return "\n".join(m)


# --- Commande ----------------------------------------------------------------------------------------------------------

def main(argv=None):
    ap = argparse.ArgumentParser(description="Attribution par la preuve (outils/mesure/ATTRIBUTION_PREUVE.md).")
    ap.add_argument("sorties", nargs="+", metavar="SORTIE.jsonl", help="sorties JSONL de la commande")
    ap.add_argument("--jugements", metavar="J.jsonl", help="{document, notation, reponse, poids}, un par ligne")
    ap.add_argument("--json", required=True, metavar="R.json", help="résultat pour la machine")
    ap.add_argument("--md", required=True, metavar="R.md", help="résultat pour la lecture")
    ap.add_argument("--echantillon-faux", type=int, metavar="N", help="faux à classer à la main, N par case")
    ap.add_argument("--graine", metavar="G", help="graine publique du tirage des faux")
    ap.add_argument("--faux-a-classer", metavar="F.jsonl",
                    help="fichier du tirage (défaut : faux_a_classer.jsonl à côté de --json)")
    a = ap.parse_args(argv)
    try:
        lus = {Path(p).resolve() for p in a.sorties + ([a.jugements] if a.jugements else [])}
        ecrits = [Path(a.json).resolve(), Path(a.md).resolve()]
        faux = None
        if a.echantillon_faux is not None:
            faux = Path(a.faux_a_classer or Path(a.json).parent / "faux_a_classer.jsonl")
            ecrits.append(faux.resolve())
        elif a.faux_a_classer is not None:
            raise EntreeRefusee("--faux-a-classer ne sert qu'avec --echantillon-faux")
        if len(set(ecrits)) != len(ecrits) or lus & set(ecrits):
            raise EntreeRefusee("les fichiers écrits doivent être distincts entre eux et des entrées")
        # spéc. § B5 : une seule commande
        r = calculer(a.sorties, a.jugements, a.echantillon_faux, a.graine)
        if faux is not None:
            octets = "".join(json.dumps(x, ensure_ascii=False) + "\n"
                             for x in r["echantillon_faux"].pop("lignes")).encode("utf-8")
            faux.write_bytes(octets)
            r["echantillon_faux"].update({"fichier": str(faux), "sha256": hashlib.sha256(octets).hexdigest()})
        Path(a.json).write_text(json.dumps(r, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        Path(a.md).write_text(rendre_markdown(r), encoding="utf-8")
        alerte = avertissement_melange(r["entrees"]["jugements"])
        if alerte:
            print(alerte, file=sys.stderr)
    except EntreeRefusee as e:
        print(f"erreur : {e}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
