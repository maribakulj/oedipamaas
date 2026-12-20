"""Programme d'analyse de la contre-annotation humaine (PROTOCOLE_ANALYSE.md, fixé avant tout retour) : lecture des feuilles remplies,
rapprochement avec la clé, tableaux, intervalles, résultats du premier lecteur seul, critère CAH.Q10.

Spécification : docs/CONTRE_ANNOTATION_HUMAINE.md § 3.2, § 3.3, § 4.1 à § 4.5, § 6 (réception), annexe C ; décisions du 20/12 : CAH.Q10,
CAH.Q13, CAH.Q14 ; choix techniques de l'orchestrateur du 20/12 (JOURNAL.md, entrée 7). Bibliothèque standard seule. Les estimateurs sont
ceux de cah_analyse.py (testés) ; ce module les applique aux feuilles et écrit les résultats. Il N'A ÉTÉ EXÉCUTÉ QUE SUR DES FEUILLES
SYNTHÉTIQUES (tests) : aucune feuille réelle n'existe.

Entrées : OUT (dossier cah_v2 : cle/, population/), CAMP (P1 ou C5), feuilles remplies de H1 (obligatoire), de H2, de H3, de H4 (facultatives).
Aucun repli silencieux : une feuille invalide, un élément manquant, une sélection de H2 ou de H3 différente de celle que la règle impose
arrête l'analyse avec la liste des écarts. Les feuilles remplies sont hachées (SHA-256) avant tout rapprochement avec la clé
(§ 6, « Réception ») ; les empreintes sont écrites dans DEST/empreintes_entrees.json.

Sorties (DEST/) : <camp>_elements.tsv, <camp>_h1_seul.tsv, <camp>_reference_finale.tsv, <camp>_confusion.tsv, <camp>_kappa.tsv,
<camp>_retest.tsv, <camp>_lecteurs.tsv, <camp>_c5_estimande_secondaire.tsv (c5), <camp>_q10.json, resultats_<camp>.md, empreintes_entrees.json.
"""
import json
import os

import cah_commun as C
import cah_analyse as A
import cah_lecteurs as L
import cah_reception as E
from fractions import Fraction

CLASSES = {"P1": ["oui", "non", "indecidable"], "C5": ["juste", "fausse", "indecidable"]}
GRAPPES = {"P1": ["lemme", "synset"], "C5": ["texte", "famille"]}     # PROTOCOLE_ANALYSE.md § 7 ; la première est la grappe principale
LIBELLE_PALIER = {"10": "10 % (cœur seul)", "15": "15 % (cœur + extension)"}
ROLES = ("H1", "H2", "H3", "H4")


class Arret(SystemExit):
    """Arrêt de l'analyse (aucun repli silencieux)."""


def arreter(titre, details):
    raise Arret("ARRÊT : %s\n  %s" % (titre, "\n  ".join(str(d) for d in details[:20]) + ("\n  … (%d au total)" % len(details) if len(details) > 20 else "")))


# ---------------------------------------------------------------------------------------------------------------------
# lecture des feuilles remplies
# ---------------------------------------------------------------------------------------------------------------------
def lire_feuilles(camp, fichiers, code, idf_connus):
    """Lit les feuilles remplies d'un lecteur : colonnes exactement celles de la liste blanche, id_feuille connu et unique, valeurs
    permises (cah_reception.erreurs_ligne, code d'annotateur attendu). Retourne ({id_feuille: ligne}, [empreintes])."""
    rep, emp, ecarts = {}, [], []
    for f in fichiers:
        emp.append({"fichier": os.path.basename(f), "role": code, "sha256": C.sha256_fichier(f)})
        cols, rows = C.lire_tsv(f)
        if cols != C.COLONNES_FEUILLE[camp]:
            ecarts.append("%s : colonnes différentes de la liste blanche %s" % (os.path.basename(f), cols))
            continue
        for r in rows:
            i = r["id_feuille"]
            if i not in idf_connus:
                ecarts.append("%s : id_feuille inconnu de la clé : %s" % (os.path.basename(f), i))
            elif i in rep:
                ecarts.append("%s : id_feuille en double : %s" % (os.path.basename(f), i))
            else:
                rep[i] = r
                for champ, det in E.erreurs_ligne(camp, r, code):
                    ecarts.append("%s %s : %s = %r" % (os.path.basename(f), i, champ, det))
    if ecarts:
        arreter("feuilles de %s invalides" % code, ecarts)
    return rep, emp


def poids_exact(r, palier):
    """w = 1/π exact de la clé (fraction n_h/N_h) au palier lu."""
    pi = Fraction(r["pi_10_exact"] if palier == "10" else r["pi_15_exact"])
    return float(1 / pi)


# ---------------------------------------------------------------------------------------------------------------------
# construction des éléments (rapprochement avec la clé)
# ---------------------------------------------------------------------------------------------------------------------
def construire(out, camp, f1, f2=(), f3=(), f4=(), palier=None):
    """Rapproche les feuilles de la clé. Retourne un dict : palier, elements (premières présentations, y compris sans texte), retests,
    lectures par lecteur, drapeaux d'étape, empreintes."""
    nom = C.NOM_CAMPAGNE[camp]
    cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))[1]
    par_idf = {r["id_feuille"]: r for r in cle}
    pop = {r["id"]: r for r in C.lire_tsv(os.path.join(out, "population", "%s_population.tsv" % nom))[1]}
    h1, emp1 = lire_feuilles(camp, f1, "H1", set(par_idf))
    lus = {i for i in h1}
    coeur = [r for r in cle if r["echantillon"] == "coeur"]
    ext = [r for r in cle if r["echantillon"] == "extension"]
    texte_ok = lambda r: r["texte_disponible"] == "1"        # noqa: E731
    manque_c = [r["id_feuille"] for r in coeur if texte_ok(r) and r["id_feuille"] not in lus]
    manque_e = [r["id_feuille"] for r in ext if texte_ok(r) and r["id_feuille"] not in lus]
    if palier is None:
        n_ext = sum(1 for r in ext if texte_ok(r))
        if not manque_e:
            palier = "15"                  # extension entièrement lue (ou inexistante)
        elif len(manque_e) == n_ext:
            palier = "10"                  # cœur seul : décision de budget, jamais de résultat (§ 2.3)
        else:
            arreter("extension lue partiellement (palier indéterminé) : lire tout ou rien", manque_e)
    if palier not in ("10", "15"):
        arreter("palier inconnu", [palier])
    if manque_c or (palier == "15" and manque_e):
        arreter("éléments absents des feuilles de H1 (palier %s %%)" % palier, manque_c + (manque_e if palier == "15" else []))
    hors = [i for i in lus if par_idf[i]["echantillon"] == "extension"] if palier == "10" else []
    if hors:
        arreter("palier 10 % demandé mais des éléments de l'extension figurent dans les feuilles de H1", hors)
    dans = lambda r: palier == "15" or r["echantillon"] == "coeur"    # noqa: E731
    premiers = [r for r in cle if r["temoin"] == "0" and dans(r)]
    doublons = [r for r in cle if r["temoin"] == "1" and dans(r)]
    ids_doublons = {r["id_feuille"] for r in doublons}
    # H2, H3, H4 : sélection imposée par la règle (jamais de doublon du retest) et couverture exacte
    rep = {"H1": h1}
    emp = list(emp1)
    attendu_h2 = attendu_h3 = None
    etape = "H1"
    if f2:
        h2, e2 = lire_feuilles(camp, f2, "H2", set(par_idf))
        emp += e2
        _, groupe2, _ = L.selection_h2(out, camp, list(f1), palier)
        attendu_h2 = set(groupe2)
        if set(h2) & ids_doublons:
            arreter("H2 a lu des doublons du test-retest (interdit, § 3.2)", sorted(set(h2) & ids_doublons))
        if set(h2) != attendu_h2:
            arreter("la sélection de H2 diffère de celle que la règle impose (§ 3.2, § 3.3)",
                    ["manquants : %s" % sorted(attendu_h2 - set(h2))[:10], "en trop : %s" % sorted(set(h2) - attendu_h2)[:10]])
        rep["H2"] = h2
        etape = "H2"
        choisis3, motif3, _, _ = L.selection_h3(out, camp, list(f1), list(f2), palier)
        attendu_h3 = {r["id_feuille"] for r in choisis3}
        if f3:
            h3, e3 = lire_feuilles(camp, f3, "H3", set(par_idf))
            emp += e3
            if set(h3) != attendu_h3:
                arreter("la sélection de H3 diffère de celle que la règle impose (CAH.Q13)",
                        ["manquants : %s" % sorted(attendu_h3 - set(h3))[:10], "en trop : %s" % sorted(set(h3) - attendu_h3)[:10]])
            rep["H3"] = h3
            etape = "H3"
        if f4:
            h4, e4 = lire_feuilles(camp, f4, "H4", set(par_idf))
            emp += e4
            if not set(h4) <= attendu_h3:
                arreter("H4 a lu des éléments qui n'allaient pas à l'arbitrage", sorted(set(h4) - attendu_h3)[:10])
            rep["H4"] = h4
            etape = "H4"
    elif f3 or f4:
        arreter("H3 ou H4 fournis sans H2", [])
    elements = []
    for r in premiers:
        a = r["etiquette_finale"]
        i = r["id_feuille"]
        el = {"id": r["id_origine"], "id_feuille": i, "groupe": r["echantillon"], "cellule": r["cellule"], "statut": r["statut"], "a": a,
              "grappes": C.decoder_cles(r["grappe"]), "w": poids_exact(r, palier), "sans_texte": not texte_ok(r),
              "w_c5": (Fraction(r["poids_c5_fraction"]) if camp == "C5" else None)}
        if el["sans_texte"]:
            el.update({"h1": None, "h2": None, "h3": None, "h4": None, "ref": None, "st_ref": "sans_texte", "e": None})
        else:
            el["h1"] = L.lecture(h1[i])
            el["h2"] = L.lecture(rep["H2"].get(i)) if "H2" in rep else None
            el["h3"] = L.lecture(rep["H3"].get(i)) if "H3" in rep else None
            el["h4"] = L.lecture(rep["H4"].get(i)) if "H4" in rep else None
            if "H2" in rep:
                el["ref"], el["st_ref"] = A.reference_finale(a, el["h1"], el["h2"], el["h3"], el["h4"])
                el["e"] = None if el["ref"] is None else int(el["ref"] != a)
            else:
                el["ref"], el["st_ref"], el["e"] = None, "h2_absent", None
            el["spec_h1"] = h1[i]["specificite"] if camp == "C5" else ""
            el["motif_h1"] = h1[i]["motif"] if camp == "P1" else ""
        elements.append(el)
    # test-retest de H1 : première présentation et doublon
    retests = []
    premier_de = {r["id_origine"]: r["id_feuille"] for r in premiers}
    for d in doublons:
        retests.append((premier_de[d["id_origine"]], d["id_feuille"]))
    return {"palier": palier, "elements": elements, "retests": retests, "rep": rep, "empreintes": emp, "etape": etape, "attendu_h2": attendu_h2,
            "attendu_h3": attendu_h3, "pop": pop}


# ---------------------------------------------------------------------------------------------------------------------
# estimations
# ---------------------------------------------------------------------------------------------------------------------
def domaines(camp, elements):
    """Domaines publiés (§ 4.1) : accords, adjudiqués, ensemble (repondéré) et chaque classe d'étiquette finale (ensemble et accords)."""
    d = [("accord", lambda e: e["statut"] == "accord"), ("adjudique", lambda e: e["statut"] == "adjudique"), ("ensemble", lambda e: True)]
    for c in CLASSES[camp]:
        d.append(("classe:%s" % c, lambda e, c=c: e["a"] == c))
    for c in CLASSES[camp]:
        d.append(("accord/classe:%s" % c, lambda e, c=c: e["statut"] == "accord" and e["a"] == c))
    return d


def unite(camp, el, e, w=None):
    return {"id": el["id"], "w": el["w"] if w is None else w, "e": e, "grappes": el["grappes"], "cellule": el["cellule"]}


def estimation(camp, unites, extras, B, w_c5=False):
    """Estimation d'un domaine : taux pondéré, intervalle, variances candidates, sensibilités. `extras` : unités exclues de l'estimateur
    principal (ne_sait_pas non résolus, sans texte) ; les unités marquées `incertain` (non tranchés, référence = agents par la règle) y sont
    comprises. Bornes de sensibilité : extras et incertains tous comptés en accords, puis tous en erreurs (§ 3.3, PROTOCOLE_ANALYSE.md § 3, point 4)."""
    croiser = camp == "C5"
    noms = GRAPPES[camp]
    est = A.estimer(unites, noms, croiser=croiser)
    est10 = A.estimer(unites, noms, rho_sans_issue=0.10, croiser=croiser) if unites else {}
    n = len(unites)
    res = {"n": n, "k_brut": est.get("k_brut"), "taux_non_pondere": (est["k_brut"] / n) if n else None, "p": est.get("p"),
           "ic_bas": est.get("ic_bas"), "ic_haut": est.get("ic_haut"), "methode": est.get("methode"), "n_eff": est.get("n_eff"),
           "deff": est.get("deff"), "origine_n_eff": est.get("origine_n_eff"), "grappe_retenue": est.get("grappe_retenue"),
           "ic_bas_unilateral": est.get("ic_bas_unilateral"), "ic_haut_rho_010": est10.get("ic_haut"),
           "variances": est.get("variances", {}), "petit_effectif": n < 5}
    if n:
        bs = A.bootstrap_taux_stratifie(unites, lambda u: u["cellule"], lambda u: u["grappes"][noms[0]], B)
        res["bootstrap_bas"], res["bootstrap_haut"] = bs[0], bs[1]
        res["n_extras"] = len(extras) + sum(1 for u in unites if u.get("incertain"))
        for nom, e in (("p_borne_basse", 0), ("p_borne_haute", 1)):
            res[nom] = A.proportion_ponderee([dict(u, e=e) if u.get("incertain") else u for u in unites] + [dict(u, e=e) for u in extras])
    res["grappes_principales"] = len({u["grappes"][noms[0]] for u in unites})
    return res


COLONNES_ESTIMATION = ["domaine", "n", "k_brut", "taux_non_pondere", "p_pondere", "ic_bas", "ic_haut", "methode", "n_eff", "deff", "origine_n_eff",
                       "grappe_retenue", "ic_bas_unilateral", "ic_haut_rho_010", "bootstrap_bas", "bootstrap_haut", "n_exclus_ou_non_tranches",
                       "p_borne_basse_exclus_en_accord", "p_borne_haute_exclus_en_erreur", "grappes_principales", "petit_effectif_moins_de_5"]


def f6(x):
    return "" if x is None else "%.6f" % x


def ligne_estimation(nom, r):
    if not r["n"]:
        return [nom, 0] + [""] * (len(COLONNES_ESTIMATION) - 3) + ["oui"]
    return [nom, r["n"], r["k_brut"], f6(r["taux_non_pondere"]), f6(r["p"]), f6(r["ic_bas"]), f6(r["ic_haut"]), r["methode"], f6(r["n_eff"]),
            f6(r["deff"]), r["origine_n_eff"], r["grappe_retenue"] or "", f6(r["ic_bas_unilateral"]), f6(r["ic_haut_rho_010"]),
            f6(r["bootstrap_bas"]), f6(r["bootstrap_haut"]), r["n_extras"], f6(r["p_borne_basse"]), f6(r["p_borne_haute"]), r["grappes_principales"],
            "oui" if r["petit_effectif"] else "non"]


def unites_reference(camp, elements, dom, poids=None):
    """(unités de l'estimateur principal, extras) pour un domaine, contre la référence finale. PROTOCOLE_ANALYSE.md § 2 : un élément non tranché a
    pour référence les agents (e = 0), reste distinct (`incertain`) et entre dans l'estimateur ; les éléments hors estimateur (tous les lecteurs
    ne_sait_pas) et sans texte sont des extras."""
    poids = poids or (lambda e: e["w"])
    unites, extras = [], []
    for e in elements:
        if not dom(e):
            continue
        if e["st_ref"].startswith("non_tranche"):
            unites.append(dict(unite(camp, e, 0, poids(e)), incertain=True))
        elif e["e"] is not None:
            unites.append(unite(camp, e, e["e"], poids(e)))
        else:
            extras.append(unite(camp, e, 0, poids(e)))
    return unites, extras


def estimations_reference(camp, elements, B):
    """Erreur des agents contre la référence finale (§ 4.1), par domaine."""
    res = {}
    for nom, dom in domaines(camp, elements):
        unites, extras = unites_reference(camp, elements, dom)
        res[nom] = estimation(camp, unites, extras, B)
    return res


def estimations_h1_seul(camp, elements, B):
    """Résultats du premier lecteur seul (CAH.Q13, PROTOCOLE_ANALYSE.md § 3 point 1) : e = 1 si H1 diffère de l'étiquette finale des agents ;
    ne_sait_pas exclus ; bornes de sensibilité : les ne_sait_pas toutes en erreurs, puis toutes en accords."""
    res = {}
    for nom, dom in domaines(camp, elements):
        lus = [e for e in elements if dom(e) and not e["sans_texte"]]
        unites = [unite(camp, e, int(e["h1"] != e["a"])) for e in lus if e["h1"] != A.NS]
        extras = [unite(camp, e, 0) for e in lus if e["h1"] == A.NS]
        res[nom] = estimation(camp, unites, extras, B)
    return res


def principale(camp):
    return GRAPPES[camp][0]


def tableaux_xy(camp, elements, source):
    """(agents, humain, poids, grappe, élément) pour la source « H1 » ou « reference »."""
    out = []
    for e in elements:
        if e["sans_texte"]:
            continue
        h = e["h1"] if source == "H1" else e["ref"]
        if h is None or h == A.NS:
            continue
        out.append((e["a"], h, e["w"], e["grappes"][principale(camp)], e))
    return out


def confusion(camp, xy):
    """Matrices agents (lignes) × humain (colonnes), non pondérée et pondérée, pour les domaines accord, adjudiqué, ensemble."""
    cl = CLASSES[camp]
    lignes = []
    for nom, f in (("ensemble", lambda e: True), ("accord", lambda e: e["statut"] == "accord"), ("adjudique", lambda e: e["statut"] == "adjudique")):
        sous = [t for t in xy if f(t[4])]
        for a in cl:
            for typ in ("effectif", "somme_des_poids"):
                lignes.append([nom, a, typ] + [("%d" % sum(1 for t in sous if t[0] == a and t[1] == h)) if typ == "effectif"
                                               else "%.4f" % sum(t[2] for t in sous if t[0] == a and t[1] == h) for h in cl])
    return ["domaine", "agents (étiquette finale)", "mesure"] + ["humain=%s" % h for h in cl], lignes


def kappas(camp, elements, source, B):
    xy = tableaux_xy(camp, elements, source)
    if not xy:
        return None
    tp, tn = {}, {}
    for x, y, w, g, e in xy:
        tp[(x, y)] = tp.get((x, y), 0.0) + w
        tn[(x, y)] = tn.get((x, y), 0) + 1
    kp, po_p = A.kappa_table(tp)
    kn, po_n = A.kappa_table(tn)
    boot = A.bootstrap_kappa([(x, y, w, g) for x, y, w, g, _ in xy], lambda u: u, B)
    spe = {c: A.sensibilite_specificite([(x, y, w) for x, y, w, _, _ in xy], c) for c in CLASSES[camp]}
    return {"n": len(xy), "kappa_pondere": kp, "accord_pondere": po_p, "kappa_non_pondere": kn, "accord_non_pondere": po_n, "bootstrap": boot, "sens_spec": spe}


def accord_entre_lecteurs(donnees):
    """H1–H2 sur les éléments lus par les deux (ni l'un ni l'autre ne_sait_pas) : accord brut, κ de Cohen, α de Krippendorff nominal (§ 4.4).
    Non pondéré : H2 lit un sous-ensemble ciblé (contestés + 20 % de témoins), l'accord n'est pas celui de la population."""
    paires = [(e["h1"], e["h2"]) for e in donnees["elements"]
              if not e["sans_texte"] and e["h2"] not in (None, A.NS) and e["h1"] != A.NS]
    if not paires:
        return None
    return {"n": len(paires), "accord_brut": sum(1 for x, y in paires if x == y) / len(paires), "kappa": A.kappa_cohen(paires),
            "alpha_nominal": A.krippendorff_alpha_nominal(paires)}


def retest(camp, donnees):
    """Fiabilité de H1 (§ 4.4) : accord de la première et de la seconde présentation, κ de Cohen ; c5 : accord sur la spécificité ; P1 : sur le motif."""
    h1 = donnees["rep"]["H1"]
    paires, ns, spec, motif = [], 0, [], []
    for a, b in donnees["retests"]:
        x, y = L.lecture(h1[a]), L.lecture(h1[b])
        if A.NS in (x, y):
            ns += 1
            continue
        paires.append((x, y))
        if camp == "C5" and x == "juste" and y == "juste":
            spec.append((h1[a]["specificite"], h1[b]["specificite"]))
        if camp == "P1" and x == "non" and y == "non":
            motif.append((h1[a]["motif"], h1[b]["motif"]))
    if not paires:
        return {"n_doublons": len(donnees["retests"]), "n_paires": 0, "n_ne_sait_pas": ns}
    return {"n_doublons": len(donnees["retests"]), "n_paires": len(paires), "n_ne_sait_pas": ns,
            "accord_brut": sum(1 for x, y in paires if x == y) / len(paires), "kappa": A.kappa_cohen(paires),
            "n_paires_specificite": len(spec), "accord_specificite": (sum(1 for x, y in spec if x == y) / len(spec)) if spec else None,
            "n_paires_motif": len(motif), "accord_motif": (sum(1 for x, y in motif if x == y) / len(motif)) if motif else None}


def lecteurs(donnees):
    """Taux de ne_sait_pas par lecteur (toutes lignes lues par ce lecteur) et nombre de lignes."""
    res = {}
    for role in ROLES:
        rows = donnees["rep"].get(role)
        if rows:
            ns = sum(1 for r in rows.values() if L.lecture(r) == A.NS)
            res[role] = {"lignes": len(rows), "ne_sait_pas": ns, "taux_ne_sait_pas": ns / len(rows)}
    return res


def reponses_h1(camp, elements):
    """c5 : répartition de la spécificité des `juste` de H1 (la spécificité des agents n'est pas dans la clé : pas de comparaison) ;
    P1 : répartition des motifs des `non` de H1 (le motif des agents n'est pas dans la clé : pas de comparaison, § 4.1 mesure secondaire)."""
    lus = [e for e in elements if not e["sans_texte"] and e["h1"] != A.NS]
    if camp == "C5":
        j = [e for e in lus if e["h1"] == "juste"]
        tg = [e for e in j if e["spec_h1"] == "trop_generale"]
        W = sum(e["w"] for e in j)
        return {"n_juste_h1": len(j), "n_trop_generale": len(tg), "part_trop_generale": (len(tg) / len(j)) if j else None,
                "part_trop_generale_ponderee": (sum(e["w"] for e in tg) / W) if W else None}
    non = [e for e in lus if e["h1"] == "non"]
    rep = {}
    for e in non:
        rep[e["motif_h1"]] = rep.get(e["motif_h1"], 0) + 1
    return {"n_non_h1": len(non), "motifs": dict(sorted(rep.items()))}


def critere_q10(camp, donnees, ref, h1s, elements):
    """CAH.Q10 : T = borne basse de l'intervalle bilatéral à 95 % de l'erreur sur les ACCORDS contre la référence finale (lecture retenue,
    PROTOCOLE_ANALYSE.md § 6) ; déclenchement si et seulement si T > 0,05. La lecture unilatérale, les résultats de H1 seul et la borne
    « exclus comptés en erreurs » sont rapportés à côté, sans effet sur la décision."""
    if donnees["etape"] == "H1":
        return {"campagne": camp, "evaluable": False, "declenche": None, "note": "H2 absent : référence finale non construite (critère non évaluable)"}
    acc = ref["accord"]
    h1a = h1s["accord"]
    out = {"campagne": camp, "palier": donnees["palier"], "domaine": "accord", "reference": "finale", "seuil": C.SEUIL_Q10,
           "n": acc["n"], "p": acc["p"], "ic_haut": acc["ic_haut"], "methode": acc["methode"]}
    non_tranches = sum(1 for e in elements if e["st_ref"].startswith("non_tranche") and e["statut"] == "accord")
    hors = sum(1 for e in elements if e["st_ref"] in ("hors_estimateur", "sans_texte") and e["statut"] == "accord")
    manques = []
    if donnees["etape"] == "H2" and donnees["attendu_h3"]:
        manques.append("H3 attendu pour %d élément(s) non remis" % len(donnees["attendu_h3"]))
    if non_tranches:
        manques.append("%d accord(s) non tranché(s) (référence = agents par la règle)" % non_tranches)
    out["reference_complete"] = not manques
    out["motifs_reference_incomplete"] = manques
    out["n_accords_exclus"] = hors
    if acc["n"] == 0 or acc["p"] is None:
        out.update({"evaluable": False, "declenche": False, "note": "domaine vide : critère non évaluable"})
        return out
    if acc["grappes_principales"] < 2:
        out.update({"evaluable": False, "declenche": False, "note": "un seul groupe de grappes (G < 2) : critère non évaluable"})
        return out
    c = A.critere_q10({"p": acc["p"], "ic_bas": acc["ic_bas"], "ic_bas_unilateral": acc["ic_bas_unilateral"]}, out["seuil"])
    out.update({"evaluable": True, "declenche": c["declenche"], "borne_basse_bilaterale": c["borne_basse"],
                "borne_basse_unilaterale": c["borne_basse_unilaterale"], "declencherait_en_unilateral": c["declencherait_en_unilateral"]})
    # sensibilité : exclus et non tranchés comptés en erreurs
    dom_acc = [e for e in elements if e["statut"] == "accord"]
    u_err = [unite(camp, e, 1 if (e["e"] is None or e["st_ref"].startswith("non_tranche")) else e["e"]) for e in dom_acc]
    e_err = A.estimer(u_err, GRAPPES[camp], croiser=camp == "C5")
    out["borne_basse_si_exclus_et_non_tranches_en_erreur"] = e_err.get("ic_bas")
    out["declencherait_si_exclus_et_non_tranches_en_erreur"] = (e_err.get("ic_bas", 0.0) > out["seuil"]) if e_err.get("p") is not None else None
    # H1 seul (rapporté, sans modifier la décision)
    if h1a["n"] and h1a["p"] is not None:
        ch = A.critere_q10({"p": h1a["p"], "ic_bas": h1a["ic_bas"], "ic_bas_unilateral": h1a["ic_bas_unilateral"]}, out["seuil"])
        out["h1_seul"] = {"n": h1a["n"], "p": h1a["p"], "borne_basse_bilaterale": ch["borne_basse"], "declencherait": ch["declenche"],
                          "ecart_avec_la_reference_finale": ch["declenche"] != c["declenche"]}
    else:
        out["h1_seul"] = None
    return out


def estimande_secondaire_c5(elements, B):
    """Estimande secondaire de c5 (PROTOCOLE_ANALYSE.md § 1) : population du codage libre du 19/12, poids w × poids_c5. Variance conditionnelle à
    l'échantillon annoté du 19/12 : DESCRIPTIF, jamais un critère."""
    res = {}
    for nom, dom in domaines("C5", elements):
        if nom in ("accord", "adjudique", "ensemble"):
            unites, extras = unites_reference("C5", elements, dom, lambda e: e["w"] * float(e["w_c5"]))
            res[nom] = estimation("C5", unites, extras, B)
    return res


# ---------------------------------------------------------------------------------------------------------------------
# écriture
# ---------------------------------------------------------------------------------------------------------------------
def num(x, d=3):
    """Nombre à virgule décimale française ; « – » si indéfini."""
    return "–" if x is None else ("%.*f" % (d, x)).replace(".", ",")


def pct(x, d=1):
    return "–" if x is None else ("%.*f %%" % (d, 100 * x)).replace(".", ",")


def analyser(out, camp, dest, f1, f2=(), f3=(), f4=(), palier=None, B=A.N_BOOTSTRAP):
    """Chaîne complète. Retourne un dict de résultats (voir les fichiers écrits dans `dest`)."""
    donnees = construire(out, camp, f1, f2, f3, f4, palier)
    el = donnees["elements"]
    C.ecrire_json(os.path.join(dest, "empreintes_entrees.json"), {"campagne": camp, "palier": donnees["palier"], "feuilles_remplies": donnees["empreintes"]})
    pref = os.path.join(dest, camp)
    noms_el = ["id_feuille", "id_origine", "groupe", "cellule", "statut", "etiquette_agents", "h1", "h2", "h3", "h4", "reference", "statut_reference",
               "erreur", "poids", "sans_texte"]
    C.ecrire_tsv(pref + "_elements.tsv", noms_el, [[e["id_feuille"], e["id"], e["groupe"], e["cellule"], e["statut"], e["a"], e["h1"] or "", e["h2"] or "",
                                                    e["h3"] or "", e["h4"] or "", e["ref"] or "", e["st_ref"], "" if e["e"] is None else e["e"], f6(e["w"]),
                                                    int(e["sans_texte"])] for e in el])
    res = {"palier": donnees["palier"], "etape": donnees["etape"]}
    h1s = estimations_h1_seul(camp, el, B)
    C.ecrire_tsv(pref + "_h1_seul.tsv", COLONNES_ESTIMATION, [ligne_estimation(n, r) for n, r in h1s.items()])
    res["h1_seul"] = h1s
    ref = None
    if donnees["etape"] != "H1":
        ref = estimations_reference(camp, el, B)
        C.ecrire_tsv(pref + "_reference_finale.tsv", COLONNES_ESTIMATION, [ligne_estimation(n, r) for n, r in ref.items()])
        res["reference_finale"] = ref
    q10 = critere_q10(camp, donnees, ref, h1s, el)
    C.ecrire_json(pref + "_q10.json", q10)
    res["q10"] = q10
    # confusion (H1 et référence), κ
    cf_lignes, ent = [], None
    kap_lignes, kap = [], {}
    sources = [("H1", "H1")] + ([("reference_finale", "reference")] if ref is not None else [])
    for nom, src in sources:
        xy = tableaux_xy(camp, el, src)
        ent, lg = confusion(camp, xy)
        cf_lignes += [[nom] + l for l in lg]
        k = kappas(camp, el, src, B)
        kap[nom] = k
        if k:
            b = k["bootstrap"]
            kap_lignes.append([nom, "ensemble", k["n"], f6(k["kappa_pondere"]), f6(b["pondere"][0] if b["pondere"] else None), f6(b["pondere"][1] if b["pondere"] else None),
                               f6(k["kappa_non_pondere"]), f6(b["non_pondere"][0] if b["non_pondere"] else None),
                               f6(b["non_pondere"][1] if b["non_pondere"] else None), f6(k["accord_pondere"]), f6(k["accord_non_pondere"]), "", ""])
            for c, (se, sp) in k["sens_spec"].items():
                kap_lignes.append([nom, "classe:%s" % c, "", "", "", "", "", "", "", "", "", f6(se), f6(sp)])
    C.ecrire_tsv(pref + "_confusion.tsv", ["source_humaine"] + ent, cf_lignes)
    C.ecrire_tsv(pref + "_kappa.tsv", ["source_humaine", "portee", "n", "kappa_pondere", "boot_bas", "boot_haut", "kappa_non_pondere", "boot_bas_non_pondere",
                                      "boot_haut_non_pondere", "accord_observe_pondere", "accord_observe_non_pondere", "sensibilite_agents", "specificite_agents"],
                 kap_lignes)
    res["kappa"] = kap
    rt = retest(camp, donnees)
    h12 = accord_entre_lecteurs(donnees)
    lec = lecteurs(donnees)
    rh1 = reponses_h1(camp, el)
    lignes_rt = [["retest_H1", k, "" if v is None else v] for k, v in rt.items()]
    if h12:
        lignes_rt += [["H1_H2", k, "" if v is None else v] for k, v in h12.items()]
    lignes_rt += [["reponses_H1", k, json.dumps(v, ensure_ascii=False) if isinstance(v, dict) else ("" if v is None else v)] for k, v in rh1.items()]
    C.ecrire_tsv(pref + "_retest.tsv", ["serie", "mesure", "valeur"], lignes_rt)
    C.ecrire_tsv(pref + "_lecteurs.tsv", ["lecteur", "lignes", "ne_sait_pas", "taux_ne_sait_pas"],
                 [[r, d["lignes"], d["ne_sait_pas"], f6(d["taux_ne_sait_pas"])] for r, d in lec.items()])
    res.update({"retest": rt, "h1_h2": h12, "lecteurs": lec, "reponses_h1": rh1})
    if camp == "C5" and ref is not None:
        sec = estimande_secondaire_c5(el, B)
        C.ecrire_tsv(pref + "_c5_estimande_secondaire.tsv", COLONNES_ESTIMATION, [ligne_estimation(n, r) for n, r in sec.items()])
        res["c5_secondaire"] = sec
    C.ecrire_texte(os.path.join(dest, "resultats_%s.md" % camp), rapport_md(camp, donnees, res))
    return res


def rapport_md(camp, d, res):
    """Rapport lisible : tout est publié, y compris les résultats défavorables. Les chiffres viennent des tableaux écrits à côté."""
    el = d["elements"]
    md = ["# Résultats de la contre-annotation humaine, campagne %s (palier %s)" % (camp, LIBELLE_PALIER[d["palier"]]), "",
          "> Produit par `scripts/10_analyse.py` selon `PROTOCOLE_ANALYSE.md`. Étape atteinte : **%s**. %d éléments (premières présentations), dont %d sans texte."
          % (res["etape"], len(el), sum(1 for e in el if e["sans_texte"])),
          "> Un humain n'est pas la vérité (§ 4.7) ; la précision seule est mesurée ; tous les intervalles sont publiés, y compris sans déclenchement.", ""]
    q = res["q10"]
    md += ["## Critère CAH.Q10", ""]
    if not q.get("evaluable", False):
        md += ["Critère **non évaluable** : %s." % q.get("note", "voir `%s_q10.json`" % camp), ""]
    else:
        md += ["Erreur sur les **accords** entre agents contre la référence finale : n = %d, p̂ pondéré = %s ; intervalle bilatéral à 95 %% (%s) : [%s ; %s]."
              % (q["n"], pct(q["p"]), q["methode"], pct(q["borne_basse_bilaterale"]), pct(q["ic_haut"])),
              "Borne basse bilatérale (lecture retenue) = **%s** pour un seuil de %s : **%s**." % (pct(q["borne_basse_bilaterale"]), pct(q["seuil"]),
                                                                                                  "DÉCLENCHÉ : réviser la consigne et réannoter" if q["declenche"] else "non déclenché"),
              "Lecture unilatérale (rapportée, sans effet) : borne basse %s, %s." % (pct(q["borne_basse_unilaterale"]),
                                                                                    "déclencherait" if q["declencherait_en_unilateral"] else "ne déclencherait pas"),
              "Exclus et non tranchés comptés en erreurs : borne basse %s (%s)." % (pct(q["borne_basse_si_exclus_et_non_tranches_en_erreur"]),
                                                                                  "déclencherait" if q["declencherait_si_exclus_et_non_tranches_en_erreur"] else "ne déclencherait pas")]
        if q.get("h1_seul"):
            h = q["h1_seul"]
            md.append("Premier lecteur seul (rapporté) : p̂ = %s, borne basse %s, %s%s." % (pct(h["p"]), pct(h["borne_basse_bilaterale"]),
                      "déclencherait" if h["declencherait"] else "ne déclencherait pas", " (écart avec la référence finale)" if h["ecart_avec_la_reference_finale"] else ""))
        if not q["reference_complete"]:
            md.append("**Référence finale incomplète** : %s." % " ; ".join(q["motifs_reference_incomplete"]))
        md.append("")
    md += ["## Taux d'erreur par domaine, contre la référence finale", ""]
    if "reference_finale" in res:
        md += ["Tableau complet (bornes de sensibilité, bootstrap, variances) : `%s_reference_finale.tsv`." % camp, "",
               "| domaine | n | non pondéré | p̂ pondéré | IC 95 % | méthode | n_eff | deff |", "|---|---|---|---|---|---|---|---|"]
        for nom, r in res["reference_finale"].items():
            md.append("| %s | %d | %s | %s | [%s ; %s] | %s | %s | %s |" % (nom, r["n"], pct(r["taux_non_pondere"]), pct(r["p"]), pct(r["ic_bas"]), pct(r["ic_haut"]),
                                                                             r["methode"] or "–", num(r["n_eff"], 1), num(r["deff"], 2)))
    else:
        md.append("Référence finale non construite (feuilles de H2 absentes) : seuls les résultats du premier lecteur sont donnés.")
    md += ["", "## Résultats du premier lecteur seul (CAH.Q13 ; désaccord H1–agents, ne_sait_pas exclus)", "",
           "| domaine | n | non pondéré | p̂ pondéré | IC 95 % | méthode | n_eff | deff |", "|---|---|---|---|---|---|---|---|"]
    for nom, r in res["h1_seul"].items():
        md.append("| %s | %d | %s | %s | [%s ; %s] | %s | %s | %s |" % (nom, r["n"], pct(r["taux_non_pondere"]), pct(r["p"]), pct(r["ic_bas"]), pct(r["ic_haut"]),
                                                                         r["methode"] or "–", num(r["n_eff"], 1), num(r["deff"], 2)))
    md += ["", "Les cellules de moins de 5 éléments sont rapportées telles quelles, sans fusion décidée après coup (§ 4.3). Bornes de sensibilité, bootstrap et variances candidates : tableaux TSV.", "",
           "## Fiabilité et accord", ""]
    rt = res["retest"]
    if rt.get("n_paires"):
        md.append("Test-retest de H1 : %d paires lues (dont %d ne_sait_pas écartées), accord brut %s, κ = %s." % (rt["n_paires"], rt["n_ne_sait_pas"], pct(rt["accord_brut"]),
                  num(rt["kappa"])))
    else:
        md.append("Test-retest de H1 : aucune paire exploitable.")
    if res["h1_h2"]:
        h = res["h1_h2"]
        md.append("H1–H2 (éléments lus par les deux ; sous-ensemble ciblé, non représentatif) : n = %d, accord brut %s, κ = %s, α de Krippendorff = %s." % (
            h["n"], pct(h["accord_brut"]), num(h["kappa"]), num(h["alpha_nominal"])))
    for nom, k in res["kappa"].items():
        if k:
            md.append("κ humain–agents (%s) : pondéré %s, non pondéré %s, accord observé %s (pondéré), n = %d." % (
                nom, num(k["kappa_pondere"]), num(k["kappa_non_pondere"]),
                pct(k["accord_pondere"]), k["n"]))
    md += ["", "ne_sait_pas par lecteur : " + (" ; ".join("%s %d/%d (%s)" % (r, v["ne_sait_pas"], v["lignes"], pct(v["taux_ne_sait_pas"])) for r, v in res["lecteurs"].items()) or "–"), ""]
    if camp == "C5":
        r = res["reponses_h1"]
        md.append("Spécificité (H1) : %d réponses `juste`, dont %d `trop_generale` (%s). La spécificité des agents n'est pas dans la clé : aucune comparaison." % (
            r["n_juste_h1"], r["n_trop_generale"], pct(r["part_trop_generale"])))
    else:
        md.append("Motifs des `non` de H1 : %s. Le motif des agents n'est pas dans la clé : aucune comparaison (mesure secondaire § 4.1 non couverte)." % res["reponses_h1"]["motifs"])
    md += ["", "## Limites", "",
           "- Un humain n'est pas la vérité (§ 4.7) ; le dispositif A est biaisé vers les agents (§ 3.2) ; la précision seule est mesurée.",
           "- Les non tranchés (référence = agents par la règle), les `ne_sait_pas` non résolus et les éléments sans texte ne sont pas dans l'estimateur ; leurs bornes de sensibilité sont dans les TSV.",
           "- Le bootstrap est un contrôle (stratifié par cellule, grappe principale) ; il ne reproduit pas la corrélation entre cellules.", ""]
    return "\n".join(md)
