#!/usr/bin/env python3
"""Contrôle de conformité structurelle des fiches du banc de compilation : règle R-F1.

Justification du langage (Python) : analyseur externe des fiches JSON, indépendant du moteur, comme le validateur de
schéma. Bibliothèque standard seulement.

Sources de la règle (guide d'annotation v2.1, `etudes/compilation_A_1412/banc/guide_v2_1/`) :
  - GUIDE_ANNOTATION.md § 3.1 (`enumeration`) : « Dans Φ. Un seul référent, dont le type est l'union des termes » ;
    « une figure qui relève d'un seul terme suffit ».
  - GUIDE_ANNOTATION.md § 3.2 (`variante_alternative`) : « Synonymes : l'union des termes sur un même référent.
    Alternative entre deux structures : une disjonction de groupes d'éléments (`disjonctions`, § 5.12) ».
  - GUIDE_ANNOTATION.md § 5.12 : les deux formes d'écriture. Forme `schema_controle` : éléments conjoints et
    `disjonctions` ; forme `nr1` : l'équivalent de `disjonctions` est le connecteur `ou`, celui d'une union de types
    est un type `{"union": [...]}` (« les deux formes se convertissent l'une dans l'autre »).
  - GUIDE_ANNOTATION.md § 2.2 : l'étendue d'une construction D1 va du premier mot du premier terme au dernier mot du
    dernier terme ; § 5.13 : les `mots` d'un élément sont une sous-chaîne exacte du libellé.
  - CHANGEMENTS_V2_1.md § 6, point F1 : « une construction `enumeration` ou `variante_alternative` doit produire une
    union ou une disjonction ».

R-F1. Pour chaque construction dont la fonction choisie (`lectures[].choix[cid].fonction`, ou l'unique fonction de la
construction) est `enumeration` ou `variante_alternative`, le Φ de la lecture doit contenir :
  (a) une union de types d'au moins deux termes, portée par un élément dont les `mots` sont l'étendue ; ou
  (b) une disjonction (`disjonctions` ; `ou` en nr1) dont au moins deux branches contiennent chacune un élément dont
      les `mots` sont dans l'étendue.

Le rattachement d'un élément à une construction se fait par le texte : le schéma ne donne ni lien d'identifiant entre
une construction et un élément, ni position dans le libellé ; il donne l'étendue de la construction et les `mots` de
l'élément, deux sous-chaînes exactes du libellé (§ 2.2, § 5.13). Voir LISEZMOI.md pour les limites.

Verdicts : conforme | non_conforme | indetermine | sans_objet.
"""
import argparse
import collections
import json
import pathlib
import re
import sys

REGLE = "R-F1"
FONCTIONS_VISEES = ("enumeration", "variante_alternative")  # guide § 3.1, § 3.2

# Exceptions prévues par le guide (et aucune autre).
EXC_TITRE = ("Exception guide § 3.10 (titre d'une œuvre) : la catégorie dont le titre est l'espèce garde ses "
             "constructions mais n'est pas un référent ; elle entre dans la `reference` du `source_texte`, reprise "
             "telle quelle. L'énumération n'est donc pas exprimée par une union de Φ.")
EXC_FACULTATIF = ("Exception guide § 5.9 (partie facultative ou d'exemples) : cette partie va dans "
                  "`elements_facultatifs`, hors de Φ, et ne donne aucune construction ; l'alternative n'a pas à "
                  "être exprimée dans Φ.")

CHAMPS_TYPE = ("type", "predicat", "relation", "propriete")  # champs `type_lex` des éléments schema_controle


# --------------------------------------------------------------------------------------------------------------
# Texte : rattachement par les mots
# --------------------------------------------------------------------------------------------------------------
def _norm(s):
    return re.sub(r"\s+", " ", s).strip()


def _contenu(petit, grand):
    """`petit` est une sous-chaîne de `grand`, sur des frontières de mots (§ 5.13 : sous-chaînes exactes)."""
    petit, grand = _norm(petit), _norm(grand)
    if not petit:
        return False
    motif = re.escape(petit)
    if re.match(r"\w", petit[0]):
        motif = r"(?<!\w)" + motif
    if re.match(r"\w", petit[-1]):
        motif = motif + r"(?!\w)"
    return re.search(motif, grand) is not None


def rattachement(mots, etendue):
    """'egal' : les mots sont l'étendue ; 'dans' : les mots sont une partie de l'étendue ; 'englobe' : l'étendue
    est dans des mots plus longs (non décidable) ; 'sans_mots' : élément hérité ou sans mots (non décidable) ;
    'hors' : sans lien."""
    if not isinstance(mots, str) or not mots.strip():
        return "sans_mots"
    if _norm(mots).strip(" .,;:") == _norm(etendue).strip(" .,;:"):
        return "egal"
    if _contenu(mots, etendue):
        return "dans"
    if _contenu(etendue, mots):
        return "englobe"
    return "hors"


# --------------------------------------------------------------------------------------------------------------
# Unions de types
# --------------------------------------------------------------------------------------------------------------
def termes_union(t):
    """Les termes de la première union d'au moins deux termes trouvée dans un type `type_lex` (§ 5.2), sinon None."""
    if isinstance(t, dict):
        u = t.get("union")
        if isinstance(u, list) and len(u) >= 2:
            return [x if isinstance(x, str) else json.dumps(x, ensure_ascii=False) for x in u]
        for v in t.values():
            if isinstance(v, list):
                for x in v:
                    r = termes_union(x)
                    if r:
                        return r
    return None


# --------------------------------------------------------------------------------------------------------------
# Extraction : porteurs d'union et disjonctions, dans les deux formes (§ 5.12)
# --------------------------------------------------------------------------------------------------------------
def extraire_schema_controle(phi):
    """-> (porteurs, disjonctions, facultatifs_source_texte). porteur = (étiquette, mots, termes) ;
    disjonction = liste de branches, une branche = liste de (étiquette, mots) ; ou lève ValueError."""
    elements = phi.get("elements")
    if not isinstance(elements, list):
        raise ValueError("phi.elements absent")
    par_id = {e.get("id"): e for e in elements if isinstance(e, dict)}
    porteurs, sources = [], []
    for e in par_id.values():
        for champ in CHAMPS_TYPE:
            termes = termes_union(e.get(champ))
            if termes:
                porteurs.append((e["id"], e.get("mots"), termes))
                break
        if e.get("nature") == "source_texte":
            sources.append((e["id"], e.get("mots"), e.get("reference")))
    disjonctions = []
    for d in phi.get("disjonctions") or []:
        branches = []
        for b in d.get("branches", []):
            branche = []
            for i in b:
                if i not in par_id:
                    branche.append((i, "<id inconnu>"))
                    continue
                branche.append((i, par_id[i].get("mots")))
            branches.append(branche)
        disjonctions.append(branches)
    return porteurs, disjonctions, sources


def _atomes(f, sortie):
    """Parcours d'une formule nr1 : remplit `sortie` = {'porteurs', 'disjonctions', 'sources'}."""
    if not isinstance(f, dict):
        return []
    if "pred" in f:  # atome
        etiq = f["pred"] + "(" + ",".join(f.get("args", [])) + ")"
        termes = termes_union(f.get("type"))
        if termes:
            sortie["porteurs"].append((etiq, f.get("mots"), termes))
        return [(etiq, f.get("mots"))]
    if "et" in f:
        r = []
        for g in f["et"]:
            r += _atomes(g, sortie)
        return r
    if "ou" in f:
        branches = [_atomes(g, sortie) for g in f["ou"]]
        sortie["disjonctions"].append(branches)
        return [a for b in branches for a in b]
    if "non" in f:
        return _atomes(f["non"], sortie)
    if "existe" in f:
        return _atomes(f["existe"].get("corps"), sortie)
    if "compte" in f:
        c = f["compte"]
        r = []
        for a in c.get("restriction", []):
            r += _atomes(a, sortie)
        if "portee" in c:
            r += _atomes(c["portee"], sortie)
        return r
    return []


def extraire_nr1(phi):
    sortie = {"porteurs": [], "disjonctions": [], "sources": []}
    _atomes(phi.get("formule"), sortie)
    return sortie["porteurs"], sortie["disjonctions"], []


def extraire(phi):
    forme = phi.get("forme")
    if forme == "schema_controle":
        return extraire_schema_controle(phi)
    if forme == "nr1":
        return extraire_nr1(phi)
    raise ValueError("forme de Φ inconnue : %r" % (forme,))


# --------------------------------------------------------------------------------------------------------------
# Évaluation d'une construction dans une lecture
# --------------------------------------------------------------------------------------------------------------
def evaluer(etendue, phi, facultatifs):
    """-> (verdict, raison, appui)."""
    try:
        porteurs, disjonctions, sources = extraire(phi)
    except (ValueError, KeyError, TypeError, AttributeError) as ex:
        return "indetermine", "Φ illisible : %s" % ex, {}

    # (a) union portée par un élément dont les mots sont l'étendue (§ 3.1, § 3.2, § 5.2) : « un seul référent, dont
    # le type est l'union des termes ». Une union dont les mots n'occupent qu'une partie de l'étendue ne porte pas
    # sûrement tous les termes : elle est douteuse (plus bas).
    sures = [p for p in porteurs if rattachement(p[1], etendue) == "egal"]
    if sures:
        p = sures[0]
        return ("conforme",
                "union de %d termes (%s) portée par %s, dont les mots sont l'étendue (§ 3.1, § 3.2)."
                % (len(p[2]), ", ".join(p[2]), p[0]),
                {"union": p[2], "element": p[0]})

    # (b) disjonction dont au moins deux branches contiennent un élément de l'étendue (§ 3.2, § 5.12).
    douteuses = []
    for k, branches in enumerate(disjonctions, 1):
        etats = [{rattachement(m, etendue) if m != "<id inconnu>" else "inconnu" for (_, m) in b} for b in branches]
        sures_b = [i for i, s in enumerate(etats) if s & {"dans", "egal"}]
        possibles_b = [i for i, s in enumerate(etats) if s & {"dans", "egal", "englobe", "sans_mots", "inconnu"}]
        if len(sures_b) >= 2:
            return ("conforme",
                    "disjonction n°%d : les branches %s contiennent chacune un élément dont les mots sont dans "
                    "l'étendue (§ 3.2, § 5.12)." % (k, ", ".join(str(i + 1) for i in sures_b)),
                    {"disjonction": k, "branches": [i + 1 for i in sures_b]})
        if len(possibles_b) >= 2:
            douteuses.append("disjonction n°%d : %d branche(s) rattachée(s) sûrement, d'autres seulement possibles "
                             "(mots englobants, absents ou id inconnu)" % (k, len(sures_b)))

    # Exceptions prévues par le guide.
    for (i, mots, reference) in sources:
        if (isinstance(reference, str) and _contenu(etendue, reference)) or \
           (isinstance(mots, str) and _contenu(etendue, mots)):
            return "sans_objet", EXC_TITRE + " Élément source_texte : %s." % i, {"exception": "3.10", "element": i}
    for f in facultatifs or []:
        if isinstance(f, dict) and isinstance(f.get("mots"), str) and _contenu(etendue, f["mots"]):
            return ("sans_objet", EXC_FACULTATIF + " Marqueur : « %s »." % f.get("marqueur"),
                    {"exception": "5.9", "mots": f["mots"]})

    # Rattachement non décidable.
    for p in porteurs:
        r = rattachement(p[1], etendue)
        if r == "dans":
            douteuses.append("union de %d termes sur %s dont les mots « %s » n'occupent qu'une partie de l'étendue : "
                             "elle ne porte pas sûrement tous les termes" % (len(p[2]), p[0], p[1]))
        elif r == "englobe":
            douteuses.append("union de %d termes sur %s dont les mots « %s » englobent l'étendue : le schéma ne dit "
                             "pas si elle porte sur les termes de la construction" % (len(p[2]), p[0], p[1]))
        elif r == "sans_mots":
            douteuses.append("union de %d termes sur %s, sans mots (élément hérité ?) : rien ne la rattache à "
                             "l'étendue" % (len(p[2]), p[0]))
    if douteuses:
        return "indetermine", "; ".join(douteuses) + ".", {}

    n_u, n_d = len(porteurs), len(disjonctions)
    return ("non_conforme",
            "aucune union ni disjonction de Φ ne correspond à l'étendue « %s » (%d union(s) et %d disjonction(s) "
            "dans Φ, sans lien avec elle) : l'alternative n'est pas exprimée (§ 3.1, § 3.2, § 5.12 ; "
            "CHANGEMENTS_V2_1 F1)." % (etendue, n_u, n_d), {})


def fonction_choisie(construction, lecture):
    """-> (fonction | None, motif). § 3 préambule : une construction a une fonction ; plusieurs seulement si
    l'ambiguïté est intrinsèque, et chaque lecture dit la sienne dans `choix`."""
    choix = (lecture.get("choix") or {}).get(construction.get("id"))
    if isinstance(choix, dict) and choix.get("fonction"):
        return choix["fonction"], None
    fonctions = construction.get("fonctions") or []
    if len(fonctions) == 1:
        return fonctions[0], None
    return None, ("la construction a %d fonctions (%s) et la lecture %s n'en choisit aucune dans `choix`"
                  % (len(fonctions), ", ".join(fonctions), lecture.get("id")))


def controler_fiche(fiche):
    """-> dict de sortie d'une unité."""
    unite = fiche.get("unite") if isinstance(fiche, dict) else None
    unite = unite if isinstance(unite, dict) else {}
    sortie = {"id": unite.get("id"), "notation": unite.get("notation"), "langue": unite.get("langue"),
              "annotateur": fiche.get("annotateur") if isinstance(fiche, dict) else None, "regle": REGLE}
    constructions = fiche.get("constructions") if isinstance(fiche, dict) else None
    lectures = fiche.get("lectures") if isinstance(fiche, dict) else None
    if not isinstance(constructions, list) or not isinstance(lectures, list):
        sortie.update(verdict="indetermine", construction=[], raison="fiche sans `constructions` ou sans `lectures`.")
        return sortie

    items = []
    for lecture in lectures:
        if not isinstance(lecture, dict):
            continue
        for c in constructions:
            if not isinstance(c, dict):
                continue
            fonction, motif = fonction_choisie(c, lecture)
            base = {"id": c.get("id"), "lecture": lecture.get("id"), "etendue": c.get("etendue")}
            if fonction is None:
                if set(c.get("fonctions") or []) & set(FONCTIONS_VISEES):
                    items.append(dict(base, fonction=None, verdict="indetermine", raison="fonction choisie inconnue : " + motif + "."))
                continue
            if fonction not in FONCTIONS_VISEES:
                continue
            if not isinstance(c.get("etendue"), str) or not isinstance(lecture.get("phi"), dict):
                items.append(dict(base, fonction=fonction, verdict="indetermine", raison="étendue ou Φ absent."))
                continue
            verdict, raison, appui = evaluer(c["etendue"], lecture["phi"], lecture.get("elements_facultatifs"))
            items.append(dict(base, fonction=fonction, verdict=verdict, raison=raison, appui=appui))

    sortie["construction"] = items
    verdicts = {i["verdict"] for i in items}
    if not items:
        sortie["verdict"] = "sans_objet"
        sortie["raison"] = "aucune construction `enumeration` ou `variante_alternative` dans le choix des lectures."
    else:
        for v in ("non_conforme", "indetermine", "conforme", "sans_objet"):
            if v in verdicts:
                sortie["verdict"] = v
                break
        pires = [i for i in items if i["verdict"] == sortie["verdict"]]
        sortie["raison"] = " | ".join("%s (%s, lecture %s) : %s" % (i["id"], i["fonction"], i["lecture"], i["raison"])
                                      for i in pires)
    return sortie


# --------------------------------------------------------------------------------------------------------------
# Entrées-sorties
# --------------------------------------------------------------------------------------------------------------
def lire_fiches(chemin):
    with open(chemin, encoding="utf-8") as fh:
        d = json.load(fh)
    if isinstance(d, dict):
        return [d]
    if isinstance(d, list):
        return d
    raise ValueError("%s : ni une fiche ni une liste de fiches" % chemin)


def nom_sur_disque(uid):
    return re.sub(r"[^A-Za-z0-9_.-]", "_", str(uid))


def main(argv=None):
    ap = argparse.ArgumentParser(description="Contrôle de conformité structurelle R-F1 des fiches du banc.")
    ap.add_argument("--fiches", nargs="+", required=True, help="un ou plusieurs fichiers de fiches (liste ou fiche seule)")
    ap.add_argument("--sortie", required=True, help="dossier de sortie (un JSON par unité, plus _RESUME.json)")
    ap.add_argument("--echec-si-non-conforme", action="store_true", help="code de sortie 1 s'il y a un non conforme")
    args = ap.parse_args(argv)

    sortie_dir = pathlib.Path(args.sortie)
    sortie_dir.mkdir(parents=True, exist_ok=True)
    resultats, vus = [], {}
    for chemin in args.fiches:
        try:
            fiches = lire_fiches(chemin)
        except (OSError, ValueError) as ex:
            print("erreur : %s" % ex, file=sys.stderr)
            return 2
        for fiche in fiches:
            r = controler_fiche(fiche)
            r["fichier_source"] = str(chemin)
            nom = nom_sur_disque(r["id"])
            if nom == "_RESUME" or nom in vus:
                print("erreur : identifiant d'unité en double ou réservé : %r (%s, %s)"
                      % (r["id"], chemin, vus.get(nom)), file=sys.stderr)
                return 2
            vus[nom] = chemin
            (sortie_dir / (nom + ".json")).write_text(json.dumps(r, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            resultats.append(r)

    comptes = collections.Counter(r["verdict"] for r in resultats)
    items = collections.Counter(i["verdict"] for r in resultats for i in r["construction"])
    resume = {
        "regle": REGLE, "fichiers": [str(c) for c in args.fiches], "unites": len(resultats),
        "comptes_unites": {v: comptes.get(v, 0) for v in ("conforme", "non_conforme", "indetermine", "sans_objet")},
        "comptes_constructions_evaluees": dict(items),
        "non_conformes": [{"id": r["id"], "notation": r["notation"], "langue": r["langue"],
                           "constructions": [i["id"] + "@" + str(i["lecture"]) for i in r["construction"] if i["verdict"] == "non_conforme"]}
                          for r in resultats if r["verdict"] == "non_conforme"],
        "indetermines": [{"id": r["id"], "notation": r["notation"], "langue": r["langue"], "raison": r["raison"]}
                         for r in resultats if r["verdict"] == "indetermine"],
    }
    (sortie_dir / "_RESUME.json").write_text(json.dumps(resume, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"unites": resume["unites"], "comptes_unites": resume["comptes_unites"],
                      "non_conformes": [n["notation"] for n in resume["non_conformes"]],
                      "indetermines": [n["notation"] for n in resume["indetermines"]]}, ensure_ascii=False))
    return 1 if (args.echec_si_non_conforme and comptes.get("non_conforme")) else 0


if __name__ == "__main__":
    sys.exit(main())
