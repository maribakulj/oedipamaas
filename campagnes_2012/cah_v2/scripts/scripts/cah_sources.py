"""Lecture des sources gelées (lecture seule) et construction des populations P1 et c5 du 19/12
(§ 2.4, point 1 : une ligne `id, statut, étiquette finale, strates, grappe`, triée par id).

Rien n'est modifié dans les sources. Aucune étiquette d'agent n'entre dans les fichiers de contenu (feuilles).
Sources :
  P1  : copie locale de la branche donnees/banc-graphes (sources_1412), comme en v1.
  c5  : /home/user/donnees/campagnes_1912/c5_ablations (campagne du 19/12 : échantillon/cle.json, reemplois.json, annotations/,
        adjudication/, reference.json, feuilles/) ; le seul réemploi du 14/12 prend son texte dans sources_1412 (entrées de la
        commande de production) et ses libellés dans la base Iconclass locale, comme en v1.
"""
import glob
import json
import os
import re
import collections

from cah_commun import nfc, encoder_cles, sha256_octets

P1_REL = "etudes/lexicalisation_fr_1412/qualification_couples/campagne"
C5_1412_REL = "bancs_phase1/v3/precision_codage_libre"
C5_ENTREES_REL = "bancs_phase1/v3/mesure_preference_c5f8ca7/brut/commande_production/entrees"
ICONCLASS_PL = "/home/user/donnees/base/iconclass.pl"

# Comptes attendus (contrat du 20/12 pour c5 ; § 1.1 pour P1) : l'écart arrête le calcul (escalade).
ATTENDU = {"P1": {"N": 915, "accord": 823, "adjudique": 92}, "C5": {"N": 334, "reemploi": 1}}


class EcartAuxComptes(Exception):
    pass


def _json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


# ---------------------------------------------------------------------------------------------------------------------
# P1 (identique à la v1 pour le contenu et le statut ; la colonne `grappe` porte désormais deux clés de dépendance)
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
    # accord complet = même réponse et même motif avant adjudication (§ 1.1 notes)
    statut = {}
    for i in final:
        a, b = rep["A"][i], rep["B"][i]
        accord = a["reponse"] == b["reponse"] and (a["reponse"] != "non" or a.get("motif") == b.get("motif"))
        statut[i] = "accord" if accord else "adjudique"
        attendu = "concordant" if accord else "adjudique"
        if final[i]["origine"] != attendu:
            raise EcartAuxComptes("P1 : statut incohérent avec p1_final pour %s" % i)
    cptes = collections.Counter(statut.values())
    if len(final) != ATTENDU["P1"]["N"] or cptes["accord"] != ATTENDU["P1"]["accord"] or cptes["adjudique"] != ATTENDU["P1"]["adjudique"]:
        raise EcartAuxComptes("P1 : comptes %s, attendus %s" % (dict(cptes), ATTENDU["P1"]))

    contenus, sources_contenu = {}, {}
    for s in "AB":
        for f in sorted(glob.glob(os.path.join(base, "annot", s, "lot_*.md"))):
            for i, bloc in _parse_feuille_md(f).items():
                c = _parse_bloc_p1(bloc)
                if i in contenus and contenus[i] != c:
                    raise EcartAuxComptes("P1 : contenus différents pour %s entre deux feuilles" % i)
                contenus[i] = c
                sources_contenu.setdefault(i, "annot/%s/%s" % (s, os.path.basename(f)))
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
        # CAH.Q14 : dépendances. Grappe principale = lemme français tel qu'écrit (majuscules comprises) ; seconde = synset
        # (identifié par sa glose et ses lemmes anglais, faute d'identifiant dans les sources). Sans texte disponible,
        # les deux clés sont des singletons opaques (aucune dépendance connue).
        if c:
            grappe = encoder_cles({"lemme": nfc(c["lemme_fr"]),
                                   "synset": "s" + sha256_octets(nfc(c["synset_glose"] + " | " + c["synset_lemmes"]).encode("utf-8"))[:12]})
        else:
            grappe = encoder_cles({"lemme": "inconnu:%s" % i, "synset": "inconnu:%s" % i})
        population.append({
            "id": i,
            "statut": statut[i],
            "etiquette_finale": final[i]["reponse"],
            "strates": encoder_cles({"categorie": c["categorie"] if c else "inconnue"}),
            "grappe": grappe,
        })
    attente = sorted(i for i in final if i not in contenus)
    notes = {"sans_texte": attente, "sources_contenu": sources_contenu}
    return population, contenus, notes


# ---------------------------------------------------------------------------------------------------------------------
# c5 : campagne du 19/12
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


def famille_notation(notation):
    """CAH.Q14 : famille de notations = les deux premiers caractères de la notation (31 familles dans c5).
    Justification : Iconclass range la notation par division (1 caractère) puis groupe (2e caractère) ; deux notations d'un
    même groupe (« 31 : l'homme comme être naturel », « 71 : Ancien Testament »…) partagent le vocabulaire et les règles de
    lecture (parties du corps, personnages bibliques), donc, plausiblement, des erreurs corrélées (hypothèse non mesurée ; le
    protocole d'analyse en tient compte par la variance, pas par le tirage)."""
    return notation[:2]


def lire_c5(src_p1, src_c5):
    """Retourne (population, contenus, notes) pour c5 (19/12). Les 333 couples nouveaux et le réemploi du 14/12."""
    ech = os.path.join(src_c5, "echantillon")
    cle = _json(os.path.join(ech, "cle.json"))
    reemplois = _json(os.path.join(ech, "reemplois.json"))
    ref = _json(os.path.join(src_c5, "reference.json"))
    ann = {(l, s): {r["id"]: r for r in _json(os.path.join(src_c5, "annotations", "%s_%s.json" % (l, s)))}
           for l in ("fr", "en") for s in "AB"}
    if len(cle) + len(reemplois) != ATTENDU["C5"]["N"] or len(reemplois) != ATTENDU["C5"]["reemploi"]:
        raise EcartAuxComptes("c5 : %d couples nouveaux + %d réemplois, attendus 333 + 1" % (len(cle), len(reemplois)))
    if set(ref) != set(cle):
        raise EcartAuxComptes("c5 : reference.json et cle.json n'ont pas les mêmes identifiants")
    statut, finale, specif_finale = {}, {}, {}
    for i, v in cle.items():
        a, b = ann[(v["langue"], "A")][i], ann[(v["langue"], "B")][i]
        # définition du contrat du 20/12 : accord = même réponse ET même spécificité avant adjudication
        accord = a["reponse"] == b["reponse"] and a.get("specificite") == b.get("specificite")
        statut[i] = "accord" if accord else "adjudique"
        finale[i] = ref[i]["reponse"]
        if (ref[i]["origine"] == "accord") != accord:
            raise EcartAuxComptes("c5 : statut incohérent avec reference.json pour %s" % i)
        if accord and ref[i]["reponse"] != a["reponse"]:
            raise EcartAuxComptes("c5 : référence différente d'un accord pour %s" % i)
    r1412 = reemplois[0]
    id_re = r1412["id_1412"]
    if id_re in cle:
        raise EcartAuxComptes("c5 : le réemploi du 14/12 a le même identifiant qu'un couple nouveau")
    if r1412["origine_reference_1412"] != "accord" or not r1412["reemploi_1412"]:
        raise EcartAuxComptes("c5 : le réemploi du 14/12 n'est pas un accord du 14/12")
    statut[id_re], finale[id_re] = "accord", r1412["reponse"]   # il garde sa référence du 14/12

    # textes : feuilles du 19/12 (ce que les agents ont lu) ; le réemploi : entrées de la commande de production (14/12)
    textes, elements = {}, {}
    for lg in ("fr", "en"):
        for e in _json(os.path.join(src_c5, "feuilles", "%s.json" % lg))["elements"]:
            textes[e["id"]], elements[e["id"]] = e["texte"], e
    entrees = {}
    for f in sorted(glob.glob(os.path.join(src_p1, C5_ENTREES_REL, "*.jsonl"))):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            entrees[r["id"]] = r
    k_re = "%s-%s-%s" % (r1412["langue"], r1412["fiche"], r1412["type_de_texte"])
    if k_re not in entrees:
        raise EcartAuxComptes("c5 : texte du réemploi du 14/12 introuvable (%s)" % k_re)
    textes[id_re] = entrees[k_re]["texte"]
    manquants = sorted(i for i in list(cle) + [id_re] if i not in textes)
    if manquants:
        raise EcartAuxComptes("c5 : textes manquants (le contrat les dit tous disponibles) : %s" % manquants[:5])
    for i, v in cle.items():           # contrôle : le texte de la feuille est celui de la commande de production
        k = "%s-%s-%s" % (v["langue"], v["fiche"], v["type_de_texte"])
        if k in entrees and entrees[k]["texte"] != textes[i]:
            raise EcartAuxComptes("c5 : texte de la feuille différent de celui de la commande de production pour %s" % i)

    # libellés et ancêtres : ceux des feuilles du 19/12 (ce que les agents ont lu) ; le réemploi : base Iconclass locale + arbre
    parents = {}
    for l in open(os.path.join(ech, "parents.tsv"), encoding="utf-8"):
        n, p = l.rstrip("\n").split("\t")
        parents[n] = None if p == "-" else p

    def ancetres(n):
        out = []
        while parents[n] is not None:
            n = parents[n]
            out.append(n)
        return out[::-1]

    besoin = {r1412["notation"], *ancetres(r1412["notation"])}
    lib = _lire_libelles(besoin)

    def lib_texte(n, lg):
        return lib[(n, "fr")] + " (en : " + lib[(n, "en")] + ")" if lg == "fr" else lib[(n, "en")]

    def libelle_feuille(d, lg):
        return d["libelle_langue_du_texte"] + " (en : " + d["libelle_en"] + ")" if lg == "fr" else d["libelle_en"]

    ids = sorted(list(cle) + [id_re])
    population, contenus, poids = [], {}, {}
    for i in ids:
        v = cle[i] if i in cle else r1412
        lg = v["langue"]
        k = "%s-%s-%s" % (lg, v["fiche"], v["type_de_texte"])
        population.append({
            "id": i,
            "statut": statut[i],
            "etiquette_finale": finale[i],
            # variables d'équilibrage (clé seulement) : type de texte, division du code ; le « genre » des textes est
            # constant (« description » pour les 334) : sans information, non retenu. Aucune sortie du moteur dans les strates.
            "strates": encoder_cles({"langue": lg, "S": v["strate"], "type_texte": v["type_de_texte"], "division_code": v["notation"][0]}),
            # CAH.Q14 : deux clés de dépendance croisées, le texte et la famille de notations (JOURNAL.md, entrée 2)
            "grappe": encoder_cles({"texte": k, "famille": famille_notation(v["notation"])}),
        })
        if i in cle:
            e = elements[i]
            if e["notation"] != v["notation"]:
                raise EcartAuxComptes("c5 : notation de la feuille différente de la clé pour %s" % i)
            contenus[i] = {
                "langue": lg, "texte": nfc(e["texte"]).strip(), "notation": v["notation"],
                "libelle": nfc(libelle_feuille(e, lg)),
                "libelles_ancetres": " > ".join("%s — %s" % (a["notation"], nfc(libelle_feuille(a, lg))) for a in e["ancetres"]),
            }
            poids[i] = (v["poids"], v["poids_fraction"], v["phase"])
        else:
            contenus[i] = {
                "langue": lg, "texte": nfc(textes[i]).strip(), "notation": v["notation"], "libelle": nfc(lib_texte(v["notation"], lg)),
                "libelles_ancetres": " > ".join("%s — %s" % (a, nfc(lib_texte(a, lg))) for a in ancetres(v["notation"])),
            }
            poids[i] = (v["poids"], v["poids_fraction"], v["phase"])
    # contrôle : les libellés des feuilles = ceux de la base Iconclass locale (sinon on le dit, sans arrêter)
    ecarts_libelles = []
    toutes = {i: (cle[i] if i in cle else r1412) for i in ids}
    besoin_tous = set()
    for i, v in toutes.items():
        besoin_tous.add(v["notation"])
        besoin_tous.update(ancetres(v["notation"]))
    lib_tous = _lire_libelles(besoin_tous)
    for i, v in toutes.items():
        attendu = lib_tous[(v["notation"], "fr")] + " (en : " + lib_tous[(v["notation"], "en")] + ")" if v["langue"] == "fr" else lib_tous[(v["notation"], "en")]
        if nfc(attendu) != contenus[i]["libelle"]:
            ecarts_libelles.append(i)
    notes = {"sans_texte": [], "reemploi": id_re, "poids_c5": poids, "ecarts_libelles_vs_base": sorted(ecarts_libelles),
             "reference_reemploi": {"reponse": r1412["reponse"], "specificite": r1412["specificite"], "origine": r1412["origine_reference_1412"]},
             "adjudiques_specificite_seule": sorted(i for i in cle if statut[i] == "adjudique" and ann[(cle[i]["langue"], "A")][i]["reponse"]
                                                    == ann[(cle[i]["langue"], "B")][i]["reponse"])}
    return population, contenus, notes
