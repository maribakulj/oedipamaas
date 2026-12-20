"""Lecture des sources gelées (copies locales de la branche donnees/banc-graphes, lecture seule) et construction des
populations P1 et c5 (§ 2.4, point 1 : une ligne `id, statut, étiquette finale, strates, grappe`, triée par id).

Rien n'est modifié dans les sources. Aucune étiquette d'agent n'entre dans les fichiers de contenu (feuilles).
"""
import glob
import json
import os
import re
import collections

from cah_commun import nfc

P1_REL = "etudes/lexicalisation_fr_1412/qualification_couples/campagne"
C5_REL = "bancs_phase1/v3/precision_codage_libre"
C5_ENTREES_REL = "bancs_phase1/v3/mesure_preference_c5f8ca7/brut/commande_production/entrees"
ICONCLASS_PL = "/home/user/donnees/base/iconclass.pl"

# Comptes annoncés par docs/CONTRE_ANNOTATION_HUMAINE.md § 1.1 : l'écart arrête le calcul (escalade).
ATTENDU = {"P1": {"N": 915, "accord": 823, "adjudique": 92}, "C5": {"N": 200, "accord": 194, "adjudique": 6}}


class EcartAuxComptes(Exception):
    pass


def _json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


# ---------------------------------------------------------------------------------------------------------------------
# P1
# ---------------------------------------------------------------------------------------------------------------------
_RE_ELEM = re.compile(r"\n### \d+\. `([0-9a-f]{8})`\n")
_RE_MOT = re.compile(r"^- mot français : « (.*) » \((nom|verbe|adjectif)\)$")


def _parse_bloc_p1(bloc):
    """Un élément des feuilles gelées de P1 : lemme, catégorie, lemmes anglais, glose, relation (hyperonyme ou sens voisin).

    Seuls ces champs sont repris. Les lignes `nature du désaccord`, `avis 1`, `avis 2` de la feuille d'adjudication
    (étiquettes et justifications d'agents) sont ignorées (§ 3.1 : l'humain ne voit pas l'avis des agents).
    """
    champs = {}
    for l in bloc.split("\n"):
        m = _RE_MOT.match(l)
        if m:
            champs["lemme_fr"], champs["categorie"] = m.group(1), m.group(2)
        elif l.startswith("  - lemmes anglais : "):
            champs["synset_lemmes"] = l[len("  - lemmes anglais : "):]
        elif l.startswith("  - glose : "):
            champs["synset_glose"] = l[len("  - glose : "):]
        elif l.startswith("  - hyperonyme : ") or l.startswith("  - sens voisin ("):
            champs["synset_relation"] = l[len("  - "):]
    manquants = {"lemme_fr", "categorie", "synset_lemmes", "synset_glose", "synset_relation"} - set(champs)
    if manquants:
        raise ValueError("élément P1 incomplet : %s" % sorted(manquants))
    return {k: nfc(v).strip() for k, v in champs.items()}


def _parse_feuille_md(chemin):
    t = open(chemin, encoding="utf-8").read()
    parts = _RE_ELEM.split(t)
    return {parts[i]: parts[i + 1] for i in range(1, len(parts), 2)}


def lire_p1(src):
    """Retourne (population, contenus, notes) pour P1."""
    base = os.path.join(src, P1_REL)
    final = _json(os.path.join(base, "p1_gel", "p1_final.json"))
    rep = {s: {r["id"]: r for r in _json(os.path.join(base, "reponses", "p1_%s.json" % s))} for s in "AB"}
    if set(final) != set(rep["A"]) or set(final) != set(rep["B"]):
        raise EcartAuxComptes("P1 : p1_final, p1_A et p1_B n'ont pas les mêmes identifiants")
    # accord complet = même réponse et même motif avant adjudication (consigne de la tâche ; § 1.1 notes)
    statut = {}
    for i in final:
        a, b = rep["A"][i], rep["B"][i]
        accord = a["reponse"] == b["reponse"] and (a["reponse"] != "non" or a.get("motif") == b.get("motif"))
        statut[i] = "accord" if accord else "adjudique"
        # recoupement avec la colonne `origine` du gel
        attendu = "concordant" if accord else "adjudique"
        if final[i]["origine"] != attendu:
            raise EcartAuxComptes("P1 : statut incohérent avec p1_final pour %s" % i)
    cptes = collections.Counter(statut.values())
    if len(final) != ATTENDU["P1"]["N"] or cptes["accord"] != ATTENDU["P1"]["accord"] or cptes["adjudique"] != ATTENDU["P1"]["adjudique"]:
        raise EcartAuxComptes("P1 : comptes %s, attendus %s" % (dict(cptes), ATTENDU["P1"]))

    # contenu : lots des feuilles d'annotation (A et B ; chacune des deux séries est incomplète dans la copie locale)
    contenus, sources_contenu = {}, {}
    for s in "AB":
        for f in sorted(glob.glob(os.path.join(base, "annot", s, "lot_*.md"))):
            for i, bloc in _parse_feuille_md(f).items():
                c = _parse_bloc_p1(bloc)
                if i in contenus and contenus[i] != c:
                    raise EcartAuxComptes("P1 : contenus différents pour %s entre deux feuilles" % i)
                contenus[i] = c
                sources_contenu.setdefault(i, "annot/%s/%s" % (s, os.path.basename(f)))
    # contenu des adjudiqués : feuille d'adjudication, identifiants d'adjudication reliés par cle_adjudication.json
    cle_adj = _json(os.path.join(base, "adjudication", "cle", "cle_adjudication.json"))
    adj = _parse_feuille_md(os.path.join(base, "adjudication", "auditeur", "feuille_adjudication.md"))
    for ia, bloc in adj.items():
        i = cle_adj[ia]["id_p1"]
        c = _parse_bloc_p1(bloc)
        if i in contenus and contenus[i] != c:
            raise EcartAuxComptes("P1 : contenu de la feuille d'adjudication différent pour %s" % i)
        contenus[i] = c
        sources_contenu.setdefault(i, "adjudication/auditeur/feuille_adjudication.md")
    inconnus = set(contenus) - set(final)
    if inconnus:
        raise EcartAuxComptes("P1 : contenus pour des identifiants hors population : %s" % sorted(inconnus)[:3])

    population = []
    for i in sorted(final):
        c = contenus.get(i)
        population.append({
            "id": i,
            "statut": statut[i],
            "etiquette_finale": final[i]["reponse"],
            "strates": "categorie=%s" % (c["categorie"] if c else "inconnue"),
            # grappe = lemme français (§ 2.5 et § 4.5) ; sans texte disponible, la grappe est un singleton opaque
            "grappe": nfc(c["lemme_fr"]) if c else "inconnue:%s" % i,
        })
    attente = sorted(i for i in final if i not in contenus)
    notes = {"sans_texte": attente, "sources_contenu": sources_contenu}
    return population, contenus, notes


# ---------------------------------------------------------------------------------------------------------------------
# c5
# ---------------------------------------------------------------------------------------------------------------------
_PAT_LIB = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(fr|en)', '((?:[^'\\]|\\.)*)'\)\.$")


def _lire_libelles(besoin):
    lib = {}
    with open(ICONCLASS_PL, encoding="utf-8") as f:
        for l in f:
            if l.startswith("libelle("):
                m = _PAT_LIB.match(l.rstrip("\n"))
                if m:
                    n = m.group(1).replace("\\'", "'")
                    if n in besoin:
                        k = (n, m.group(2))
                        if k in lib:
                            raise EcartAuxComptes("libellé en double : %s" % (k,))
                        lib[k] = m.group(3).replace("\\'", "'")
    manq = sorted((n, lg) for n in besoin for lg in ("fr", "en") if (n, lg) not in lib)
    if manq:
        raise EcartAuxComptes("libellés Iconclass absents : %s" % manq[:5])
    return lib


def lire_c5(src):
    """Retourne (population, contenus, notes) pour c5. Les contenus (texte, notation, libellés) n'existent que pour les
    éléments dont le texte est disponible (aucun texte n'est inventé ni reconstitué)."""
    base = os.path.join(src, C5_REL)
    cle = _json(os.path.join(base, "echantillon", "cle.json"))
    ann = {(l, s): {r["id"]: r for r in _json(os.path.join(base, "annotations", "%s_%s.json" % (l, s)))}
           for l in ("fr", "en") for s in "AB"}
    dec = {d["id"]: d for d in _json(os.path.join(base, "adjudication", "decisions.json"))}
    statut, finale = {}, {}
    for i, v in cle.items():
        l = v["langue"]
        a, b = ann[(l, "A")][i], ann[(l, "B")][i]
        accord = a["reponse"] == b["reponse"] and a.get("specificite") == b.get("specificite")
        if accord:
            statut[i], finale[i] = "accord", a["reponse"]
        else:
            if i not in dec:
                raise EcartAuxComptes("c5 : désaccord sans décision d'adjudication : %s" % i)
            statut[i], finale[i] = "adjudique", dec[i]["reponse"]
    cptes = collections.Counter(statut.values())
    if len(cle) != ATTENDU["C5"]["N"] or cptes["accord"] != ATTENDU["C5"]["accord"] or cptes["adjudique"] != ATTENDU["C5"]["adjudique"]:
        raise EcartAuxComptes("c5 : comptes %s, attendus %s" % (dict(cptes), ATTENDU["C5"]))
    if set(dec) != {i for i, s in statut.items() if s == "adjudique"}:
        raise EcartAuxComptes("c5 : les décisions d'adjudication ne couvrent pas exactement les désaccords")

    # textes disponibles : fr = feuilles/fr.json ; en = entrées « indetermine » de la commande de production, et les 3
    # textes en des désaccords (adjudication_en.json). Les textes en positifs et négatifs manquent (retenue hors branche).
    entrees = {}
    for f in sorted(glob.glob(os.path.join(src, C5_ENTREES_REL, "*.jsonl"))):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            if r["id"] in entrees and entrees[r["id"]] != r:
                raise EcartAuxComptes("c5 : entrée en double et différente : %s" % r["id"])
            entrees[r["id"]] = r
    textes, source_texte, genre = {}, {}, {}
    for e in _json(os.path.join(base, "feuilles", "fr.json"))["elements"]:
        textes[e["id"]], source_texte[e["id"]] = e["texte"], "feuilles/fr.json"
    for i, v in cle.items():
        k = "%s-%s-%s" % (v["langue"], v["fiche"], v["type_de_texte"])
        if k in entrees:
            t = entrees[k]["texte"]
            if i in textes and textes[i] != t:
                raise EcartAuxComptes("c5 : texte fr différent entre feuille et entrée de production pour %s" % i)
            if i not in textes:
                textes[i], source_texte[i] = t, "entrees/%s" % k
            genre[i] = entrees[k].get("genre", "inconnu")
    for nom in ("adjudication_fr.json", "adjudication_en.json"):
        for e in _json(os.path.join(base, "adjudication", nom))["elements"]:
            if e["id"] in textes and textes[e["id"]] != e["texte"]:
                raise EcartAuxComptes("c5 : texte différent dans %s pour %s" % (nom, e["id"]))
            if e["id"] not in textes:
                textes[e["id"]], source_texte[e["id"]] = e["texte"], "adjudication/%s" % nom

    # ancêtres (arbre canonique gelé de l'étude : echantillon/parents.tsv) et libellés (base Iconclass)
    parents = {}
    for l in open(os.path.join(base, "echantillon", "parents.tsv"), encoding="utf-8"):
        n, p = l.rstrip("\n").split("\t")
        parents[n] = None if p == "-" else p

    def ancetres(n):
        out = []
        while parents[n] is not None:
            n = parents[n]
            out.append(n)
        return out[::-1]

    besoin = set()
    for v in cle.values():
        besoin.add(v["notation"])
        besoin.update(ancetres(v["notation"]))
    lib = _lire_libelles(besoin)

    def texte_libelle(n, lg):
        # feuilles gelées : libellé dans la langue du texte puis « (en : libellé anglais) » ; pour un texte en, un seul libellé
        return lib[(n, "fr")] + " (en : " + lib[(n, "en")] + ")" if lg == "fr" else lib[(n, "en")]

    population, contenus = [], {}
    for i in sorted(cle):
        v = cle[i]
        lg = v["langue"]
        k = "%s-%s-%s" % (lg, v["fiche"], v["type_de_texte"])
        population.append({
            "id": i,
            "statut": statut[i],
            "etiquette_finale": finale[i],
            # variables d'équilibrage (clé seulement) : genre du texte (si connu), catégorie du code (division de tête)
            "strates": "langue=%s;S=%s;type_texte=%s;genre=%s;division_code=%s" % (
                lg, v["strate"], v["type_de_texte"], genre.get(i, "inconnu"), v["notation"][0]),
            # grappe = texte (§ 4.5 : deux grappes croisées, texte et code ; on retient la plus prudente, celle de plus grande
            # taille moyenne : le texte, voir JOURNAL.md)
            "grappe": k,
        })
        if i in textes:
            contenus[i] = {
                "langue": lg,
                "texte": nfc(textes[i]).strip(),
                "notation": v["notation"],
                "libelle": nfc(texte_libelle(v["notation"], lg)),
                "libelles_ancetres": " > ".join("%s — %s" % (a, nfc(texte_libelle(a, lg))) for a in ancetres(v["notation"])),
            }
    # poids de la population d'origine de c5 (informatif, hors tirage ; § 1.1 : « à recalculer »)
    eff = _json(os.path.join(base, "echantillon", "population_effectifs.json"))["effectifs"]
    quota = collections.Counter("%s|%s|%s" % (v["langue"], v["strate"], v["type_de_texte"]) for v in cle.values())
    poids_origine = {i: eff["%s|%s|%s" % (v["langue"], v["strate"], v["type_de_texte"])] / quota["%s|%s|%s" % (v["langue"], v["strate"], v["type_de_texte"])]
                     for i, v in cle.items()}
    notes = {"sans_texte": sorted(i for i in cle if i not in textes), "source_texte": source_texte,
             "poids_origine": poids_origine, "fiche": {i: v["fiche"] for i, v in cle.items()}}
    return population, contenus, notes
