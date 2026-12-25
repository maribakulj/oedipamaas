"""Règles de la spécification de l'évaluateur X7.6 / X7.7 / rôles (outils/sel/evaluer_x7_67.py), sur des jeux factices.

Sources des valeurs attendues : docs/mesures/SEL_X7_6_X7_7.md (§ 2.1, § 2.4, § 3, § 5.6) et sa préinscription (unité de
l'identité de sens ; bootstrap par texte ; « seconde passe : abandon si le ΔA@1 ponctuel de (cohérence, P1) contre P1
principale est < 0,02, lectures stricte et indulgente » ; « couverture : part des 400 occurrences de chaque langue ayant au
moins une restriction attendue non vide » ; personnifications : « A@1 sur le pivot des cas nr-019, nr-020, nr-021 : arrêt
s'il baisse » ; « McNemar exact […] correction de Holm sur les 6 comparaisons » ; succès et abandon du § 4.7) ;
docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 4.4, § 4.7 et § 5.3.

Graine des générateurs : fixée (20261225) et variable (OEDIPAMAAS_GRAINE_SEL, 7 par défaut)."""

import importlib.util
import json
import os
import random
import sys
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RACINE / "outils" / "sel"))
spec = importlib.util.spec_from_file_location("evaluer_x7_67_regles", RACINE / "outils" / "sel" / "evaluer_x7_67.py")
ev = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ev)

GRAINES = sorted({20261225, int(os.environ.get("OEDIPAMAAS_GRAINE_SEL", "7"))})
ANCIENNES = ("b2", "b3", "lesk", "lesk_puis_b2", "b2_puis_lesk")
POLITIQUES = ANCIENNES + ("selection", "selection_puis_b2", "b2_puis_selection", "roles", "roles_puis_b2", "b2_puis_roles",
                          "coh_lpb", "coh_puis_lpb", "lpb_puis_coh", "coh_bpl", "coh_puis_bpl", "bpl_puis_coh")
DRAPEAUX = ("aligne", "avec_frere", "selection_concernee", "selection_departage", "roles_concernee", "roles_departage")
# les têtes possibles : le premier sens (A, A), le deuxième (N, N), le troisième (P, P), ou les deux premiers ex æquo
TETES = {"bon": (0,), "mauvais": (1,), "possible": (2,), "egal": (0, 1)}
BASE = (("A", "A"), ("N", "N"), ("P", "P"))


def occurrence(oid, langue, texte=None, lemme="roi", cat="n", etiquettes=BASE, x=(False, False), groupes=None,
               drapeaux=()):
    return {"id": oid, "langue": langue, "texte": texte or f"t-{oid}", "lemme": lemme, "cat": cat,
            "etiquettes": etiquettes, "x": x, "groupes": groupes or {}, "drapeaux": set(drapeaux)}


def _tsv(chemin, lignes):
    chemin.write_text("\n".join("\t".join(str(c) for c in l) for l in lignes) + "\n", encoding="utf-8")


def ecrire_jeu(d, occurrences):
    d.mkdir(parents=True, exist_ok=True)
    for n in (0, 1):
        for langue in ("fr", "en"):
            lignes = [("occurrence", "sens", "etiquette_A_P_N_I")]
            for o in (o for o in occurrences if o["langue"] == langue):
                lignes += [(o["id"], f"{o['id']}-s{i:02d}", "" if o["x"][n] else e[n])
                           for i, e in enumerate(o["etiquettes"], start=1)]
                lignes.append((o["id"], f"{o['id']}-M", "X" if o["x"][n] else "non"))
            (d / f"annotateur_{n + 1}").mkdir(exist_ok=True)
            _tsv(d / f"annotateur_{n + 1}" / f"sel_{langue}_lot1.tsv", lignes)
    _tsv(d / "arbitrage.tsv", [("sens", "etiquette")])
    classements = [("occurrence", "sens", "politique", "groupe")]
    occ = [("occurrence", "texte", "langue", "cat", "classe", "genre_groupe", "source", "poids")]
    infos = [("occurrence", "langue", "nb_candidats", "aligne", "cat", "avec_frere", "nb_freres", "selection_concernee",
              "selection_departage", "roles_concernee", "roles_departage")]
    noeuds = [("occurrence", "sens_fiche", "langue", "cat", "lemme", "noeud_k")]
    for o in occurrences:
        ids = [f"{o['id']}-s{i:02d}" for i in range(1, len(o["etiquettes"]) + 1)]
        for p in POLITIQUES:
            nom = o["groupes"].get(p)
            if p == "b3":                                       # l'ordre du nœud, total ; « egal » : s01 d'abord
                premier = {None: 0, "bon": 0, "egal": 0, "mauvais": 1, "possible": 2}[nom]
                ordre = [ids[premier]] + [s for i, s in enumerate(ids) if i != premier]
                rangs = {s: g for g, s in enumerate(ordre, start=1)}
            elif nom is None:
                rangs = {s: 1 for s in ids}
            else:
                rangs = {s: 1 if i in TETES[nom] else 2 for i, s in enumerate(ids)}
            classements += [(o["id"], s, p, rangs[s]) for s in ids]
        occ.append((o["id"], o["texte"], o["langue"], o["cat"], "2", "g", "s", "1.0"))
        oui = lambda c: "oui" if c in o["drapeaux"] else "non"
        infos.append((o["id"], o["langue"], len(ids), oui("aligne"), o["cat"], oui("avec_frere"), 0,
                      oui("selection_concernee"), oui("selection_departage"), oui("roles_concernee"),
                      oui("roles_departage")))
        noeuds += [(o["id"], s, o["langue"], o["cat"], o["lemme"], str(10 * i)) for i, s in enumerate(ids, start=1)]
    _tsv(d / "classements.tsv", classements)
    _tsv(d / "x7_34.tsv", [classements[0]] + [l for l in classements[1:] if l[2] in ANCIENNES])
    _tsv(d / "occ.tsv", occ)
    _tsv(d / "infos.tsv", infos)
    _tsv(d / "noeuds.tsv", noeuds)


def mesurer(d, occurrences, tirages=200):
    """La commande publique « mesurer ». tirages=None : les 10 000 de la préinscription (tests qui lisent un intervalle)."""
    ecrire_jeu(d, occurrences)
    specifie = ev.ev.TIRAGES
    ev.ev.TIRAGES = specifie if tirages is None else tirages
    try:
        ev.main(["mesurer", "--annotations", str(d), "--arbitrage", str(d / "arbitrage.tsv"),
                 "--classements", str(d / "classements.tsv"), "--classements-x7-34", str(d / "x7_34.tsv"),
                 "--infos", str(d / "infos.tsv"), "--occurrences", str(d / "occ.tsv"), "--noeuds", str(d / "noeuds.tsv"),
                 "--sortie", str(d / "r")])
    finally:
        ev.ev.TIRAGES = specifie
    return json.loads((d / "r" / "resultats.json").read_text(encoding="utf-8"))


def fond(*langues):
    return [occurrence(f"{l}-fond", l, lemme="fond") for l in langues or ("fr", "en")]


# ------------------------------------------------------------------ exclusion des X

def test_x_exclue_des_mesures_et_de_l_identite_mais_comptee_dans_la_couverture(tmp_path):
    occs = []
    for l in ("fr", "en"):
        occs += [occurrence(f"{l}-1", l, texte=f"{l}-t", drapeaux=["selection_concernee"]),
                 occurrence(f"{l}-2", l, texte=f"{l}-t"),
                 occurrence(f"{l}-3", l, texte=f"{l}-t", x=(False, True), groupes={"b2": "mauvais"})]
    r = mesurer(tmp_path, occs)
    assert r["mesures"]["fr"]["ensemble"]["ensemble"]["occurrences"] == 2
    assert r["tests"]["x7_7_fr"]["occurrences"] == 2
    assert r["identite"]["fr"]["strict_coupe"]["paires"] == 1
    c = r["couverture"]["fr"]
    assert (c["occurrences"], c["exclues_x"]) == (3, 1)        # « part des 400 occurrences » : X comprises
    assert c["selection_concernee"] == {"n": 1, "part": pytest.approx(1 / 3)}


# ------------------------------------------------------------------ unité du bootstrap : le texte

def test_bootstrap_des_mesures_par_texte(tmp_path):
    occs = []
    for l in ("fr", "en"):
        occs += [occurrence(f"{l}-{i}", l, texte=f"{l}-t{i % 2}", lemme=f"m{i}",
                            groupes={"b2": "bon" if i % 2 == 0 else "mauvais"}) for i in range(16)]
    r = mesurer(tmp_path, occs, tirages=None)
    e = r["mesures"]["fr"]["ensemble"]["ensemble"]
    assert e["textes"] == 2
    assert e["politiques"]["b2"]["sans_poids"]["a_strict"] == {"valeur": 0.5, "ic95": [0.0, 1.0], "n": 16}
    assert r["bootstrap"]["unite"] == "texte" and r["bootstrap"]["tirages"] == 10000


def paires_de(texte, n, concordant):
    """n occurrences d'un même lemme dans un texte : toutes le même sens A, ou chacune un sens A différent."""
    res = []
    for i in range(n):
        a = 0 if concordant else i
        etiquettes = tuple(("A", "A") if j == a else ("N", "N") for j in range(n))
        res.append(occurrence(f"{texte}-{i}", "fr", texte=texte, etiquettes=etiquettes))
    return res


def identite(occs):
    reference = {o["id"]: {"langue": o["langue"], "x": False,
                           "sens": {f"{o['id']}-{i}": e for i, e in enumerate(o["etiquettes"])}} for o in occs}
    mots_de = {o["id"]: ((o["langue"], o["cat"], o["lemme"]),
                         {f"{o['id']}-{i}": str(i) for i in range(len(o["etiquettes"]))}) for o in occs}
    paires = ev.identite_paires(reference, {o["id"]: {"texte": o["texte"]} for o in occs}, mots_de)
    lignes = ev.mesurer_identite(paires, reference, mots_de)
    return lignes, ev.resumer_identite(lignes)


def test_bootstrap_de_l_identite_par_texte_et_non_par_paire():
    """Deux textes de six paires chacun, l'un tout concordant, l'autre tout discordant : par texte, l'intervalle va de 0
    à 1."""
    _, res = identite(paires_de("t1", 4, True) + paires_de("t2", 4, False))
    m = res["fr"]["strict_coupe"]
    assert (m["paires"], m["textes"], m["valeur"], m["ic95"]) == (12, 2, 0.5, [0.0, 1.0])


def test_bootstrap_de_l_identite_un_seul_texte():
    _, res = identite(paires_de("t1", 4, True))
    assert res["fr"]["strict_coupe"]["ic95"] == [1.0, 1.0]


# ------------------------------------------------------------------ X7.6 (i) : unité de la paire et mesures

@pytest.mark.parametrize("champ, autre", [("texte", "t2"), ("langue", "en"), ("cat", "v"), ("lemme", "reine")])
def test_paire_de_meme_texte_langue_categorie_et_lemme(champ, autre):
    """« unité : paire d'occurrences annotées de même (texte, langue, catégorie, lemme) »."""
    a = occurrence("a", "fr", texte="t1")
    b = occurrence("b", "fr", texte="t1")
    assert len(identite([a, b])[0]) == 1
    assert identite([a, dict(b, **{champ: autre})])[0] == []


@pytest.mark.parametrize("graine", GRAINES)
def test_paires_propriete(graine):
    rng = random.Random(graine)
    for essai in range(50):
        occs = [occurrence(f"o{i}", rng.choice(["fr", "en"]), texte=rng.choice(["t1", "t2"]),
                           cat=rng.choice(["n", "v"]), lemme=rng.choice(["x", "y"])) for i in range(rng.randint(2, 12))]
        cle = lambda o: (o["texte"], o["langue"], o["cat"], o["lemme"])
        attendu = sorted((a["id"], b["id"]) for i, a in enumerate(occs) for b in occs[i + 1:] if cle(a) == cle(b))
        assert sorted((l["a"], l["b"]) for l in identite(occs)[0]) == attendu, f"graine {graine}, essai {essai}"


def test_ensembles_a_egaux_n_est_pas_inclus():
    """Secondaires : « ensembles de sens A égaux » ; « indulgente : ensembles A ou P (des deux) »."""
    a = occurrence("a", "fr", texte="t", etiquettes=(("A", "A"), ("N", "N"), ("N", "N")))
    b = occurrence("b", "fr", texte="t", etiquettes=(("A", "A"), ("A", "A"), ("N", "N")))
    l = identite([a, b])[0][0]
    assert (l["strict_coupe"], l["strict_egal"], l["indulgent_coupe"]) == (1.0, 0.0, 1.0)
    l = identite([b, a])[0][0]
    assert l["strict_egal"] == 0.0


# ------------------------------------------------------------------ X7.6 : critères d'arrêt

def jeu_identite(concordantes, total=20):
    """Par langue : `total` textes de deux occurrences ; dans les `concordantes` premiers les ensembles A se coupent sans
    être égaux ({1} et {1, 2}) ; dans les autres ils sont disjoints ({1} et {2}), mais les ensembles A ou P se coupent."""
    occs = []
    for l in ("fr", "en"):
        for t in range(total):
            un = (("A", "A"), ("P", "P"), ("N", "N"))
            deux = (("A", "A"), ("A", "A"), ("N", "N")) if t < concordantes else (("P", "P"), ("A", "A"), ("N", "N"))
            occs += [occurrence(f"{l}-{t}-a", l, texte=f"{l}-{t}", etiquettes=un),
                     occurrence(f"{l}-{t}-b", l, texte=f"{l}-{t}", etiquettes=deux)]
    return occs


@pytest.mark.parametrize("concordantes, sous_le_seuil", [(19, False), (17, False), (16, True), (0, True)])
def test_seuil_d_identite_85_pour_cent(tmp_path, concordantes, sous_le_seuil):
    """« si la mesure principale de (i) est < 0,85 » ; cas limite 17/20 = 0,85 : pas sous le seuil."""
    r = mesurer(tmp_path, jeu_identite(concordantes))
    for l in ("fr", "en"):
        v = r["verdicts"]["x7_6"][l]
        assert v["identite"] == pytest.approx(concordantes / 20)
        assert v["identite_sous_le_seuil"] is sous_le_seuil


def jeu_passe(gain, tete_du_gain="bon", n=100):
    """Par langue : n occurrences. B2 se trompe partout ; la première passe (Lesk, B2) a raison sur la première moitié ; la
    seconde (cohérence, P1) y ajoute `gain` occurrences, qui n'ont pas de frère. Les autres ordres n'ajoutent rien."""
    occs = []
    for l in ("fr", "en"):
        for i in range(n):
            p1 = "bon" if i < n // 2 else "mauvais"
            coh = tete_du_gain if n // 2 <= i < n // 2 + gain else p1
            occs.append(occurrence(f"{l}-{i:03d}", l, lemme=f"m{i}", drapeaux=["avec_frere"] if i < n // 2 else [],
                                   groupes={"b2": "mauvais", "lesk_puis_b2": p1, "coh_puis_lpb": coh,
                                            "lpb_puis_coh": p1, "b2_puis_lesk": "mauvais", "coh_puis_bpl": "mauvais",
                                            "bpl_puis_coh": "mauvais"}))
    return occs


@pytest.mark.parametrize("gain, abandon", [(0, True), (1, True), (2, False), (10, False)])
def test_seconde_passe_contre_sa_premiere_passe_seuil_2_points(tmp_path, gain, abandon):
    """(cohérence, P1) contre P1, non contre B2 (+0,50 et plus ici) ; cas limite : +0,02 exactement n'est pas < 0,02."""
    r = mesurer(tmp_path, jeu_passe(gain))
    for l in ("fr", "en"):
        v = r["verdicts"]["x7_6"][l]
        assert v["delta_seconde_passe"]["a_strict"]["valeur"] == pytest.approx(gain / 100)
        assert v["delta_seconde_passe"]["a_strict"]["n"] == 100           # toutes, avec ou sans frère
        assert v["abandon_seconde_passe"] == {"a_strict": abandon, "a_indulgent": abandon}


def test_seconde_passe_les_deux_lectures_sont_separees(tmp_path):
    """Un gain d'un sens P seulement : abandon en lecture stricte, pas en lecture indulgente."""
    r = mesurer(tmp_path, jeu_passe(5, "possible"))
    assert r["verdicts"]["x7_6"]["fr"]["abandon_seconde_passe"] == {"a_strict": True, "a_indulgent": False}


# ------------------------------------------------------------------ X7.7 : couverture

def jeu_couverture(concernees, total=20, x=0):
    """Par langue : `total` occurrences dont `x` marquées X ; `concernees` (hors X) ont une restriction attendue. La
    politique « départage » sur la moitié : cette colonne n'est pas la couverture."""
    occs = []
    for l in ("fr", "en"):
        for i in range(total):
            drapeaux = (["selection_concernee"] if i < concernees else []) + (["selection_departage"] if i % 2 else [])
            occs.append(occurrence(f"{l}-{i:03d}", l, lemme=f"m{i}", drapeaux=drapeaux, x=(i >= total - x, False)))
    return occs


@pytest.mark.parametrize("concernees, x, arret", [(0, 0, True), (1, 0, True), (2, 0, False), (8, 0, False),
                                                  (1, 10, True), (2, 10, False)])
def test_arret_x7_7_couverture_sous_10_pour_cent_des_occurrences_du_jeu(tmp_path, concernees, x, arret):
    """« arrêt si la couverture est < 10 % des occurrences du jeu, par langue » ; cas limite 2/20 ; le dénominateur compte
    les occurrences X (1 sur 20 dont 10 X reste 5 %)."""
    r = mesurer(tmp_path, jeu_couverture(concernees, x=x))
    for l in ("fr", "en"):
        v = r["verdicts"]["x7_7"][l]
        assert v["couverture"] == {"n": concernees, "part": pytest.approx(concernees / 20)}
        assert v["arret_couverture"] is arret


def test_arret_x7_7_couverture_par_langue(tmp_path):
    occs = [o for o in jeu_couverture(8) if o["langue"] == "fr"] + [o for o in jeu_couverture(1) if o["langue"] == "en"]
    r = mesurer(tmp_path, occs)
    assert (r["verdicts"]["x7_7"]["fr"]["arret_couverture"], r["verdicts"]["x7_7"]["en"]["arret_couverture"]) == (False, True)


# ------------------------------------------------------------------ § 4.7 : bornes

@pytest.mark.parametrize("valeur, ic, succes, abandon", [
    (0.05, [0.001, 0.09], True, False),       # Δ = 0,05 suffit
    (0.0499, [0.001, 0.09], False, False),
    (0.10, [0.0, 0.2], False, False),         # borne inférieure nulle : pas strictement positive
    (0.01, [-0.01, 0.03], False, False),      # borne supérieure = 0,03 : pas < 0,03
    (0.01, [-0.01, 0.0299], False, True),
])
def test_succes_et_abandon_aux_bornes(valeur, ic, succes, abandon):
    assert ev.succes_abandon({"valeur": valeur, "ic95": ic}) == {"succes_4_7": succes, "abandon_4_7": abandon}


# ------------------------------------------------------------------ McNemar et Holm sur les six comparaisons

PRINCIPALES = {"x7_6": "coh_puis_lpb", "x7_7": "selection_puis_b2", "roles": "roles_puis_b2"}


def jeu_mcnemar(gagnees):
    """gagnees : {(famille, langue): k}. Par langue, 12 occurrences ; B2 se trompe partout ; la politique principale de la
    famille a raison sur k d'entre elles. Les compositions secondaires ont raison partout (elles ne doivent pas compter)."""
    occs = []
    for l in ("fr", "en"):
        for i in range(12):
            g = {"b2": "mauvais", "lpb_puis_coh": "bon", "b2_puis_selection": "bon", "b2_puis_roles": "bon",
                 "coh_lpb": "bon", "selection": "bon", "roles": "bon"}
            g.update({p: "bon" if i < gagnees.get((f, l), 0) else "mauvais" for f, p in PRINCIPALES.items()})
            occs.append(occurrence(f"{l}-{i:02d}", l, lemme=f"m{i}", groupes=g))
    return occs


def test_holm_sur_six_comparaisons_des_politiques_principales(tmp_path):
    """fr X7.6 : 6 gagnées, 0 perdue (p = 2/64) ; en X7.7 : 5 (p = 2/32) ; les quatre autres : p = 1.
    Holm sur six : 6 × 2/64 = 0,1875 ; puis 5 × 2/32 = 0,3125 ; le reste 1."""
    r = mesurer(tmp_path, jeu_mcnemar({("x7_6", "fr"): 6, ("x7_7", "en"): 5}))
    t = r["tests"]
    assert sorted(t) == sorted(f"{f}_{l}" for f in PRINCIPALES for l in ("fr", "en"))
    assert {t[n]["politique"] for n in t} == set(PRINCIPALES.values())
    assert (t["x7_6_fr"]["occurrences"], t["x7_6_fr"]["gagnees"], t["x7_6_fr"]["perdues"]) == (12, 6, 0)
    assert t["x7_6_fr"]["p"] == pytest.approx(2 / 64) and t["x7_6_fr"]["p_holm"] == pytest.approx(6 * 2 / 64)
    assert t["x7_7_en"]["p"] == pytest.approx(2 / 32) and t["x7_7_en"]["p_holm"] == pytest.approx(5 * 2 / 32)
    assert [t[n]["p_holm"] for n in ("x7_6_en", "x7_7_fr", "roles_fr", "roles_en")] == [1.0] * 4


def test_mcnemar_departage_par_le_noeud_et_denominateur_a_strict(tmp_path):
    """Une tête ex æquo (A, N) compte comme gagnée quand le nœud place le A en premier ; une occurrence sans sens A strict
    est hors du test."""
    occs = jeu_mcnemar({})
    occs.append(occurrence("fr-ex", "fr", lemme="ex", groupes={"b2": "mauvais", "roles_puis_b2": "egal"}))
    occs.append(occurrence("fr-sans-A", "fr", lemme="sa", etiquettes=(("P", "P"), ("N", "N"), ("P", "P")),
                           groupes={"b2": "mauvais", "roles_puis_b2": "bon"}))
    r = mesurer(tmp_path, occs)
    t = r["tests"]["roles_fr"]
    assert (t["occurrences"], t["gagnees"], t["perdues"]) == (13, 1, 0)


# ------------------------------------------------------------------ B2 et Lesk recalculés = ceux de X7.3 / X7.4

ENTETE = "occurrence\tsens\tpolitique\tgroupe\n"


@pytest.mark.parametrize("politique", ANCIENNES)
def test_reproduction_controle_chacune_des_politiques_communes(tmp_path, politique):
    a, n = tmp_path / "a.tsv", tmp_path / "n.tsv"
    a.write_text(ENTETE + f"o\to-a\t{politique}\t1\n", encoding="utf-8")
    n.write_text(ENTETE + f"o\to-a\t{politique}\t2\n", encoding="utf-8")
    with pytest.raises(ev.Erreur, match="diffèrent"):
        ev.controler_reproduction(n, a)


@pytest.mark.parametrize("ancien, nouveau", [
    ("o\to-a\tb2\t1\no\to-b\tb2\t2\n", "o\to-a\tb2\t1\n"),          # un couple a disparu
    ("o\to-a\tb2\t1\n", "o\to-a\tb2\t1\no\to-b\tb2\t2\n"),          # un couple est apparu
])
def test_reproduction_refuse_un_couple_en_plus_ou_en_moins(tmp_path, ancien, nouveau):
    a, n = tmp_path / "a.tsv", tmp_path / "n.tsv"
    a.write_text(ENTETE + ancien, encoding="utf-8")
    n.write_text(ENTETE + nouveau, encoding="utf-8")
    with pytest.raises(ev.Erreur):
        ev.controler_reproduction(n, a)


# ------------------------------------------------------------------ personnifications (sous-commande nr)

PERSONNE, JUGE, INSTANCE, ABSTRAIT, FORCE_ABSTRAITE = "00007846", "10225219", "10000001", "04000000", "04000001"
CAS = [{"id": i, "pivot": {"lemme": l, "cle_de_sens": f"{l}%1:07:00::"}}
       for i, l in (("nr-016", "justice"), ("nr-019", "fortitude"), ("nr-020", "justice"), ("nr-021", "charity"))]


def wordnet_factice(d):
    w = d / "wn"
    w.mkdir(parents=True)
    lignes = ["  1 en-tête de licence factice"]
    for offset, ptrs in ((PERSONNE, []), (JUGE, [("@", PERSONNE)]), (INSTANCE, [("@i", PERSONNE)]), (ABSTRAIT, []),
                         (FORCE_ABSTRAITE, [])):
        p = "".join(f"{s} {o} n 0000 " for s, o in ptrs)
        lignes.append(f"{offset} 05 n 01 mot 0 {len(ptrs):03d} {p}| glose")
    (w / "data.noun").write_text("\n".join(lignes) + "\n", encoding="latin-1")
    (w / "index.sense").write_text("".join(
        f"{c['pivot']['cle_de_sens']} {FORCE_ABSTRAITE} 1 0\n" for c in CAS if c["id"] != "nr-016"), encoding="latin-1")
    return w


def nr(d, occurrences):
    """occurrences : [(texte, lemme, {politique: [identifiants de tête]})] ; rend le résumé de la commande « nr »."""
    d.mkdir(parents=True, exist_ok=True)
    w = wordnet_factice(d)
    (d / "cas.json").write_text(json.dumps(CAS), encoding="utf-8")
    ids = [f"wn30:{o}-n" for o in (PERSONNE, JUGE, INSTANCE, ABSTRAIT, FORCE_ABSTRAITE)]
    noeuds = [("occurrence", "sens_fiche", "lemme", "identifiant")]
    occ = [("occurrence", "texte")]
    infos = [ev.COLONNES_INFOS]
    classements = [("occurrence", "sens", "politique", "groupe")]
    for n, (texte, lemme, tetes) in enumerate(occurrences):
        o = f"o{n}"
        noeuds += [(o, f"{o}-{i}", lemme, x) for i, x in enumerate(ids)]
        occ.append((o, texte))
        infos.append((o, "en", len(ids), "oui", "n", "non", 0, "oui", "oui", "non", "non"))
        for p in ("b2", "selection_puis_b2", "roles_puis_b2"):
            tete = tetes.get(p, tetes.get("b2"))
            classements += [(o, f"{o}-{i}", p, 1 if x in tete else 2) for i, x in enumerate(ids)]
    for nom, lignes in (("noeuds", noeuds), ("occ", occ), ("infos", infos), ("classements", classements)):
        _tsv(d / f"{nom}.tsv", lignes)
    ev.main(["nr", "--cas", str(d / "cas.json"), "--wordnet", str(w), "--classements", str(d / "classements.tsv"),
             "--infos", str(d / "infos.tsv"), "--occurrences", str(d / "occ.tsv"), "--noeuds", str(d / "noeuds.tsv"),
             "--sortie", str(d / "r")])
    return json.loads((d / "r" / "nr_resultats.json").read_text(encoding="utf-8"))


PIVOT, AUTRE = f"wn30:{FORCE_ABSTRAITE}-n", f"wn30:{ABSTRAIT}-n"


@pytest.mark.parametrize("cas, lemme", [("nr-019", "fortitude"), ("nr-019", "force"), ("nr-020", "justice"),
                                        ("nr-021", "charity"), ("nr-021", "charité"), ("nr-021", "Charity")])
def test_nr_une_baisse_du_pivot_arrete_x7_7(tmp_path, cas, lemme):
    r = nr(tmp_path, [(f"{cas}#v1", lemme, {"b2": [PIVOT], "selection_puis_b2": [AUTRE]})])
    assert r["pivot_x7_7_en_baisse"] is True
    assert r["mots_de_personnification"]["b2_pivot"] == {"n": 1, "somme": 1.0}


@pytest.mark.parametrize("b2, selection", [([PIVOT], [PIVOT]), ([AUTRE], [AUTRE]), ([AUTRE], [PIVOT])])
def test_nr_un_pivot_stable_ou_en_hausse_n_arrete_pas(tmp_path, b2, selection):
    r = nr(tmp_path, [("nr-019#v1", "fortitude", {"b2": b2, "selection_puis_b2": selection})])
    assert r["pivot_x7_7_en_baisse"] is False


def test_nr_pivot_en_esperance_sur_les_ex_aequo(tmp_path):
    """Cas limite : le pivot reste en tête mais à égalité : A@1 passe de 1 à 0,5 (§ 4.4 : espérance sur les ex æquo)."""
    r = nr(tmp_path, [("nr-019#v1", "fortitude", {"b2": [PIVOT], "selection_puis_b2": [PIVOT, AUTRE]})])
    assert r["mots_de_personnification"]["selection_puis_b2_pivot"] == {"n": 1, "somme": 0.5}
    assert r["pivot_x7_7_en_baisse"] is True


def test_nr_seuls_les_cas_a_pivot_et_la_selection_comptent(tmp_path):
    """Une baisse dans nr-016 (hors des trois cas), ou une baisse des seuls rôles, n'arrête pas X7.7."""
    r = nr(tmp_path, [("nr-016#v1", "justice", {"b2": [PIVOT], "selection_puis_b2": [AUTRE]}),
                      ("nr-020#v1", "justice", {"b2": [PIVOT], "roles_puis_b2": [AUTRE]})])
    assert r["pivot_x7_7_en_baisse"] is False
    assert r["mots_de_personnification"]["b2_pivot"]["n"] == 1


def test_nr_sens_de_personne_par_hyperonymie_et_instance(tmp_path):
    """§ 2.2 : « sa fermeture par hyperonymie (et instance) »."""
    r = nr(tmp_path, [("nr-019#v1", "fortitude", {"b2": [f"wn30:{JUGE}-n"]}),
                      ("nr-019#v2", "fortitude", {"b2": [f"wn30:{INSTANCE}-n"]}),
                      ("nr-019#v3", "fortitude", {"b2": [f"wn30:{JUGE}-n", AUTRE]}),
                      ("nr-019#v4", "fortitude", {"b2": [AUTRE]})])
    assert r["mots_de_personnification"]["b2_tete_de_personne"] == 2.5


# ------------------------------------------------------------------ X décidé à l'arbitrage

def test_x_decide_a_l_arbitrage_est_accepte(tmp_path):
    """Préinscription : occurrence marquée X par un annotateur ou par l'arbitrage (ligne « <occurrence>-M » à X)."""
    occs = [occurrence(f"{l}-{i}", l, texte=f"{l}-t", drapeaux=["selection_concernee"]) for l in ("fr", "en")
            for i in (1, 2)]
    ecrire_jeu(tmp_path, occs)
    _tsv(tmp_path / "arbitrage.tsv", [("sens", "etiquette"), ("fr-2-M", "X")])
    specifie = ev.ev.TIRAGES
    ev.ev.TIRAGES = 200
    try:
        ev.main(["mesurer", "--annotations", str(tmp_path), "--arbitrage", str(tmp_path / "arbitrage.tsv"),
                 "--classements", str(tmp_path / "classements.tsv"), "--classements-x7-34", str(tmp_path / "x7_34.tsv"),
                 "--infos", str(tmp_path / "infos.tsv"), "--occurrences", str(tmp_path / "occ.tsv"),
                 "--noeuds", str(tmp_path / "noeuds.tsv"), "--sortie", str(tmp_path / "r")])
    finally:
        ev.ev.TIRAGES = specifie
    r = json.loads((tmp_path / "r" / "resultats.json").read_text(encoding="utf-8"))
    assert r["couverture"]["fr"]["exclues_x"] == 1 and r["couverture"]["en"]["exclues_x"] == 0
    assert r["mesures"]["fr"]["ensemble"]["ensemble"]["occurrences"] == 1
