"""Tests de O2 (tests/oracle/oracle_monde_t2.py), campagne A, lot A4.

Source : SPEC_CAMPAGNE_A.md, § 2.0 (mondes admissibles), § 2.1 (S-1 à S-4, AFF-2, AFF-3), § 2.3 (F3-P2), § 2.5 (cas
nommés), § 4.2 (contrat de O2). Les attendus sont recalculés à la main dans les commentaires, d'après § 2.0 seul : ils
ne viennent d'aucune sortie du noyau. Ce fichier n'importe ni le noyau ni l'oracle O1.

Convention de compte (voir l'en-tête du module) : ``nb_mondes`` compte les mondes à isomorphisme près des personnes, sur
les personnes de l'image de ι et de ρ, et sur les clés de V, du graphe et de la requête ; un bit (clé, personne) libre
double l'effectif.
"""

import ast
import itertools
import json
import os
import random
import sys

import pytest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "oracle"))
import oracle_monde_t2 as o2  # noqa: E402

CHEMIN_O2 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "oracle", "oracle_monde_t2.py")

ATT = {"genre": "attestee"}
HYP = {"genre": "hypothese"}


def POST(p):
    return {"genre": "postulat", "id": p}


def F(type_, *args, f=ATT):
    return {"type": type_, "args": list(args), "fondement": f}


def clos(L, C, f=ATT):
    return F("exhaustif", L, C, f=f)


def nom(a, e, n, porteur="p_2", **kw):
    return dict({"t": "nom", "id": a, "entite": e, "nom": n, "porteur": porteur}, **kw)


def ent(e):
    return {"t": "entite", "id": e}


def N(x, *cles):
    return {"op": "nom", "x": x, "cles": list(cles)}


def cas(vue, graphe, requete, LT="en", LQ="en", cles=None, **kw):
    c = {"id": "t", "LT": LT, "LQ": LQ, "vue": vue, "graphe": graphe, "requete": requete,
         "cles": cles if cles is not None else {"david": "DAVID"}}
    c.update(kw)
    return c


G_D = [ent("e1"), nom("n1", "e1", "david")]


# ---------------------------------------------------------------------------------------------------------------------
# Indépendance (§ 4.2, § 7 A4 : « n'importe ni O1 ni le noyau »)
# ---------------------------------------------------------------------------------------------------------------------

def test_independance_imports():
    arbre = ast.parse(open(CHEMIN_O2, encoding="utf-8").read())
    modules = set()
    for n in ast.walk(arbre):
        if isinstance(n, ast.Import):
            modules |= {a.name.split(".")[0] for a in n.names}
        elif isinstance(n, ast.ImportFrom):
            modules.add((n.module or "").split(".")[0])
    assert modules <= {"argparse", "itertools", "json", "sys", "collections"}, modules
    texte = open(CHEMIN_O2, encoding="utf-8").read()
    for interdit in ("import oracle_noyau", "from oedipamaas", "import oedipamaas", "subprocess", "swipl"):
        assert interdit not in texte, interdit


# ---------------------------------------------------------------------------------------------------------------------
# Mondes écrits à la main
# ---------------------------------------------------------------------------------------------------------------------

def test_ca01_presence_sans_cloture():
    """CA-01 (§ 2.5) : designe(en, DAVID, i_d) attesté, aucune clôture ; G_D ; Q_D = nom(x, [DAVID]).

    Éléments : i_d (identifiant), e1 (classe). Partitions : {i_d e1} ou {i_d}{e1} : 2.
    D(en, DAVID) : ι(i_d) dedans (designe certain), ρ(e1) dedans (nom non nié du graphe) : toutes les personnes de
    l'image sont forcées, aucun bit libre : 2 mondes. Q_D est vraie dans les deux (le graphe affirme le nom) :
    S-vraie. (Le noyau est plus prudent : « designation_supposee » ; c'est S-4, pas une erreur.)
    """
    c = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    r = o2.evaluer_instance(c, {"x": "e1"}, "tous")
    assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (2, 2, 0)
    assert r["s_vraie"] and not r["s_fausse"] and not r["vide"] and r["verdict"] == "vraie"


def test_cle_libre_contingente():
    """Q = nom(x, [GOLIATH]) sur G_D, K sans rien sur GOLIATH. Élément : e1 seul (1 partition). D(en, DAVID) : ρ(e1)
    dedans. D(en, GOLIATH) : la personne de e1 est libre (aucune contrainte) : 2 mondes, un où Q est vraie, un où
    elle est fausse : ni S-vraie ni S-fausse."""
    c = cas([], G_D, N("x", "GOLIATH"))
    r = o2.evaluer_instance(c, {"x": "e1"}, "tous")
    assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (2, 1, 1)
    assert r["verdict"] == "contingente" and not r["s_vraie"] and not r["s_fausse"]
    assert r["temoin_vrai"] is not None and r["temoin_faux"] is not None


def test_ca02_ca03_cloture_attestee_et_postulee():
    """CA-02 / CA-03 : meme(x, y) sur deux entités nommées « david » ; K : designe(en, DAVID, i_d) attesté.

    Sans clôture certaine (Π_∅, ou clôture proposée) : éléments i_d, e1, e2 (5 partitions), toutes les personnes sont
    forcées dedans (i_d, e1, e2 les contiennent), 5 mondes ; meme(e1, e2) vraie quand e1 ~ e2 : {i_d e1 e2},
    {i_d}{e1 e2} : 2 vrai, 3 faux.
    Avec clôture certaine : D(en, DAVID) ⊆ {ι(i_d)} et e1, e2 y sont : e1 ~ e2 ~ i_d : 1 monde, meme vraie.
    CA-02 (attestée) : S-vraie sous Π_∅ comme sous Π_tous. CA-03 (postulée p) : S-vraie sous Π_tous seulement :
    c'est AFF-2 (la conclusion repose sur le postulat p).
    """
    g = [ent("e1"), ent("e2"), nom("n1", "e1", "david"), nom("n2", "e2", "david")]
    q = {"op": "meme", "x": "x", "y": "y"}
    s = {"x": "e1", "y": "e2"}
    base = [F("designe", "en", "DAVID", "i_d")]

    c_att = cas(base + [clos("en", "DAVID")], g, q)
    for pi in ("tous", "vide"):
        r = o2.evaluer_instance(c_att, s, pi)
        assert (r["nb_mondes"], r["nb_vrai"]) == (1, 1) and r["s_vraie"]

    c_post = cas(base + [clos("en", "DAVID", POST("p_clot_david"))], g, q)
    r_tous = o2.evaluer_instance(c_post, s, "tous")
    r_vide = o2.evaluer_instance(c_post, s, "vide")
    assert (r_tous["nb_mondes"], r_tous["nb_vrai"]) == (1, 1) and r_tous["s_vraie"]
    assert (r_vide["nb_mondes"], r_vide["nb_vrai"], r_vide["nb_faux"]) == (5, 2, 3)
    assert not r_vide["s_vraie"]
    # Π = {p_clot_david} donne la même chose que Π_tous (un seul postulat)
    assert o2.evaluer_instance(c_post, s, ["p_clot_david"])["s_vraie"]

    # AFF-2 : un code `etablie` avec postulats = [p_clot_david] est conforme ; avec postulats = [] il viole AFF-2.
    res = {"sigma": s, "genre": "certification", "statut": "etablie", "postulats": ["p_clot_david"]}
    v = o2.verifier_resultat(c_post, res)
    assert v["S-1"]["ok"] and v["AFF-2"]["ok"] and not v["S-3"]["vide"]
    v = o2.verifier_resultat(c_post, dict(res, postulats=[]))
    assert v["S-1"]["ok"] and not v["AFF-2"]["ok"]
    # CA-02 : aucun postulat requis
    v = o2.verifier_resultat(c_att, dict(res, postulats=[]))
    assert v["AFF-2"]["ok"]

    # CA-04 : clôture seulement proposée (non certaine) : même mondes que sans clôture
    c_prop = cas(base + [clos("en", "DAVID", HYP)], g, q)
    assert o2.evaluer_instance(c_prop, s, "tous")["nb_mondes"] == 5


def test_ca06_designe_propose_et_cloture_postulee_complet_et_attestees_seules():
    """CA-06 : designe(en, DAVID, i_d) attesté ; designe(en, DAVID, i_e) proposé ; clôture postulée p ; G_D.

    Π_tous (complet) : D(en, DAVID) ⊆ {ι(i_d), ι(i_e)} (clôture certaine, designe visibles de tout fondement) ;
    ρ(e1) ∈ D. Partitions de {i_d, i_e, e1} : 5 ; admissibles : e1 avec i_d ou i_e :
      {i_d i_e e1} : 1 monde ; {i_d e1}{i_e} : la personne de i_e est libre (dans l'ensemble permis, rien ne
      la force) : 2 mondes ; {i_e e1}{i_d} : 1 monde (i_d forcé, e1 forcé). Total 4.
    Π_∅ : pas de clôture certaine : 5 partitions ; libres : {i_d e1}{i_e} : 2, tout séparé : 2 (i_e libre),
      les autres 1 : 1 + 1 + 2 + 1 + 2 = 7.
    attestees_seules : le designe proposé est retiré, la clôture de (en, DAVID) avec lui (INV-K4 étendu) :
      vue = {designe i_d} : éléments i_d, e1 : 2 mondes.
    """
    faits = [F("designe", "en", "DAVID", "i_d"), F("designe", "en", "DAVID", "i_e", f=HYP),
             clos("en", "DAVID", POST("p"))]
    c = cas(None, G_D, N("x", "DAVID"), faits=faits, mode="complet")
    del c["vue"]
    assert o2.nombre_de_mondes(c, "tous") == 4
    assert o2.nombre_de_mondes(c, "vide") == 7
    c_att = dict(c, mode="attestees_seules")
    vue = o2.vue_par_mode(faits, "attestees_seules")
    assert vue == [faits[0]]
    assert o2.nombre_de_mondes(c_att, "tous") == 2


def test_ch01_ch02_homonymes():
    """CH-01 : PARIS clos (attesté) sur i_ville et sur i_berger ; e1 « paris » ; Q = nom(x, [PARIS]).

    D(en, PARIS) = {ι(i_ville), ι(i_berger)} et ρ(e1) y est. Éléments i_ville, i_berger, e1 : e1 s'identifie à l'un
    des deux : {v b e1}, {v e1}{b}, {b e1}{v} : 3 partitions, toutes les personnes forcées : 3 mondes.
    Avec att distincts(i_ville, i_berger) : {v b e1} est interdite : 2 mondes. Q vraie partout (le graphe l'affirme).
    CH-02 (sans clôture) : 5 partitions, 5 mondes.
    """
    v = [F("designe", "en", "PARIS", "i_ville"), F("designe", "en", "PARIS", "i_berger"), clos("en", "PARIS")]
    g = [ent("e1"), nom("n1", "e1", "paris")]
    c = cas(v, g, N("x", "PARIS"), cles={"paris": "PARIS"})
    assert o2.nombre_de_mondes(c, "tous") == 3
    c2 = cas(v + [F("distincts", "i_ville", "i_berger", "src")], g, N("x", "PARIS"), cles={"paris": "PARIS"})
    assert o2.nombre_de_mondes(c2, "tous") == 2
    c3 = cas(v[:2], g, N("x", "PARIS"), cles={"paris": "PARIS"})
    assert o2.nombre_de_mondes(c3, "tous") == 5
    assert o2.evaluer_instance(c, {"x": "e1"})["s_vraie"]


def test_ci02_langues_distinctes():
    """CI-02 : designe(fr, PARIS, i_ville) non clos ; designe(en, PARIS, i_berger) clos ; graphe fr : e1 « paris » ;
    requête en : nom(x, [PARIS]).

    D(en, PARIS) = {ι(i_berger)}, donc Q ⟺ ρ(e1) = ι(i_berger). D(fr, PARIS) ∋ ι(i_ville), ρ(e1).
    Partitions de {i_ville=v, i_berger=b, e1} :
      {v b e1} : Q vraie, 1 monde ; {v b}{e1} : Q fausse, 1 ; {v e1}{b} : fausse, b libre dans (fr) : 2 ;
      {b e1}{v} : vraie, 1 ; tout séparé : fausse, b libre : 2.  Total 7 : 2 vrai, 5 faux : contingente
    (le noyau rend `inconnue` : cohérent ; l'égalité des clés entre langues n'est pas une identité).
    """
    v = [F("designe", "fr", "PARIS", "i_ville"), F("designe", "en", "PARIS", "i_berger"), clos("en", "PARIS")]
    g = [ent("e1"), nom("n1", "e1", "paris")]
    c = cas(v, g, N("x", "PARIS"), LT="fr", LQ="en", cles={"paris": "PARIS"})
    r = o2.evaluer_instance(c, {"x": "e1"})
    assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (7, 2, 5)
    assert r["verdict"] == "contingente"


def test_neg_nom_nie_et_s2():
    """Un nom nié : K : designe(en, DAVID, i_d) attesté et clos ; graphe : n1 « david » sur e1, neg(n1).

    D(en, DAVID) = {ι(i_d)} ; ρ(e1) ∉ D : e1 ≠ i_d : 1 monde ({i_d}{e1}). Q = nom(x, [DAVID]) est fausse partout :
    S-fausse ; une réfutation du noyau satisfait S-2 ; une certification `etablie` viole S-1.
    """
    c = cas([F("designe", "en", "DAVID", "i_d"), clos("en", "DAVID")],
            [ent("e1"), nom("n1", "e1", "david"), {"t": "neg", "cible": "n1"}], N("x", "DAVID"))
    r = o2.evaluer_instance(c, {"x": "e1"})
    assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (1, 0, 1)
    assert r["s_fausse"] and not r["s_vraie"]
    ref = {"sigma": {"x": "e1"}, "genre": "refutation", "statut": "ecartee", "postulats": []}
    assert o2.verifier_resultat(c, ref)["S-2"]["ok"]
    cert = {"sigma": {"x": "e1"}, "genre": "certification", "statut": "etablie", "postulats": []}
    assert not o2.verifier_resultat(c, cert)["S-1"]["ok"]
    # S-2 violée : une réfutation d'une requête S-vraie
    c_ok = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    assert not o2.verifier_resultat(c_ok, ref)["S-2"]["ok"]


def test_distincts_et_ou():
    """Opérateurs : entités e1 « david », e2 « goliath », distinct(e1, e2) ; K : DAVID clos sur i_x, GOLIATH clos
    sur i_y. D(DAVID) = {ι(i_x)} donc ρ(e1) = ι(i_x) ; ρ(e2) = ι(i_y) ; distinct(e1, e2) : ι(i_x) ≠ ι(i_y) :
    1 monde si i_x, i_y non liés ({i_x e1}{i_y e2}).
    distincts(x, y) vraie ; meme(x, y) fausse ; ou([meme, distincts]) vraie ; et([meme, distincts]) fausse."""
    v = [F("designe", "en", "DAVID", "i_x"), clos("en", "DAVID"), F("designe", "en", "GOLIATH", "i_y"),
         clos("en", "GOLIATH")]
    g = [ent("e1"), ent("e2"), nom("n1", "e1", "david"), nom("n2", "e2", "goliath"),
         {"t": "distinct", "a": "e1", "b": "e2"}]
    cles = {"david": "DAVID", "goliath": "GOLIATH"}
    s = {"x": "e1", "y": "e2"}
    d = {"op": "distincts", "x": "x", "y": "y"}
    m = {"op": "meme", "x": "x", "y": "y"}
    assert o2.evaluer_instance(cas(v, g, d, cles=cles), s)["nb_mondes"] == 1
    assert o2.evaluer_instance(cas(v, g, d, cles=cles), s)["verdict"] == "vraie"
    assert o2.evaluer_instance(cas(v, g, m, cles=cles), s)["verdict"] == "fausse"
    assert o2.evaluer_instance(cas(v, g, {"op": "ou", "args": [m, d]}, cles=cles), s)["verdict"] == "vraie"
    assert o2.evaluer_instance(cas(v, g, {"op": "et", "args": [m, d]}, cles=cles), s)["verdict"] == "fausse"


# ---------------------------------------------------------------------------------------------------------------------
# Les témoins nommés du § 2 : AMNON/ABSALOM (F3-P2, § 2.3), SAUL (§ 2.3), F2-L1 (§ 2.2)
# ---------------------------------------------------------------------------------------------------------------------

def _amnon(avec_distincts=True, avec_alias=True):
    v = [F("designe", "en", "AMNON", "i_a"), clos("en", "AMNON"),
         F("designe", "en", "ABSALOM", "i_b"), clos("en", "ABSALOM")]
    if avec_distincts:
        v.append(F("distincts", "i_a", "i_b", "bible"))
    if avec_alias:
        v.append(F("alias", "i_a", "i_b", f=HYP))
    g = [ent("e1"), ent("e2"), nom("n1", "e1", "amnon"), nom("n2", "e2", "absalom"),
         {"t": "distinct", "a": "e1", "b": "e2"}]
    q = {"op": "et", "args": [N("x", "AMNON"), N("y", "ABSALOM"), {"op": "distincts", "x": "x", "y": "y"}]}
    return cas(v, g, q, cles={"amnon": "AMNON", "absalom": "ABSALOM"})


SIGMA_AMNON = {"x": "e1", "y": "e2"}


def test_amnon_absalom_f3_p2():
    """Témoin AMNON/ABSALOM (§ 2.3, CF3-01) recalculé à la main.

    K : AMNON clos sur i_a, ABSALOM clos sur i_b (attestés) ; att distincts(i_a, i_b) ; prop alias(i_a, i_b)
    (non certain : ne contraint rien). Graphe : e1 « amnon », e2 « absalom », distinct(e1, e2).
      D(AMNON) ⊆ {ι(i_a)} et ∋ ι(i_a) : D(AMNON) = {ι(i_a)} ; de même D(ABSALOM) = {ι(i_b)}.
      ρ(e1) ∈ D(AMNON) ⇒ ρ(e1) = ι(i_a) ; ρ(e2) = ι(i_b). distinct(e1, e2) ⇒ ι(i_a) ≠ ι(i_b) : déjà exigé par le
      distincts certain. Un seul monde : {i_a e1}{i_b e2}. Q = nom(x, [AMNON]) ∧ nom(y, [ABSALOM]) ∧ distincts(x, y)
      y est vraie : S-vraie (non vide).
    F3-P2 : l'arête alias(i_a, i_b) est réfutée (classes {i_a} et {i_b} séparées par un distincts certain) ; elle est
    fausse dans tout monde ; la certification perdue par INC-6 (non_certifiee) est donc S-vraie : confirmé.
    """
    c = _amnon()
    r = o2.evaluer_instance(c, SIGMA_AMNON, "tous")
    assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (1, 1, 0)
    assert r["s_vraie"] and not r["vide"]
    assert o2.nombre_de_mondes(c, "vide") == 1
    assert o2.aretes_refutees(c) == [("i_a", "i_b")]
    f = o2.verifier_f3_p2(c, SIGMA_AMNON)
    assert f["confirme"] and f["s_vraie"] and not f["vide"]
    assert f["identites"] == [{"couple": ["i_a", "i_b"], "fausse_partout": True}]
    # K⁻ (sans l'alias réfuté) a exactement les mêmes mondes admissibles (§ 2.0)
    km = o2.k_moins(c)
    assert o2.aretes_refutees(km) == []
    assert len(km["vue"]) == len(c["vue"]) - 1
    assert o2.evaluer_instance(km, SIGMA_AMNON)["nb_mondes"] == 1
    assert _sans_temoins(o2.evaluer_instance(km, SIGMA_AMNON)) == _sans_temoins(r)


def _sans_temoins(r):
    return {k: v for k, v in r.items() if not k.startswith("temoin")}


def test_amnon_sans_distincts_cf3_03():
    """CF3-03 (§ 2.3, F3-X) : AMNON sans la distinction (seulement prop alias(i_a, i_b)).

    Plus de distincts certain, l'alias reste non certain (ne contraint rien). D(AMNON) = {ι(i_a)}, D(ABSALOM) =
    {ι(i_b)}, ρ(e1) = ι(i_a), ρ(e2) = ι(i_b), distinct(e1, e2) ⇒ ι(i_a) ≠ ι(i_b) : le graphe l'impose. Un monde,
    Q vraie. Aucune arête réfutée : pas de F3-P2 à confirmer (liste d'identités vide, ``confirme`` vacuement vrai)."""
    c = _amnon(avec_distincts=False)
    r = o2.evaluer_instance(c, SIGMA_AMNON)
    assert (r["nb_mondes"], r["s_vraie"]) == (1, True)
    assert o2.aretes_refutees(c) == []
    assert o2.verifier_f3_p2(c, SIGMA_AMNON)["identites"] == []


def test_f3_p2_infirme_quand_identite_possible():
    """Contrôle négatif de F3-P2 : si l'on donne à ``verifier_f3_p2`` une identité qui n'est pas fausse partout, il
    n'y a pas de confirmation. Sans distincts, ι(i_a) = ι(i_b) est possible ({i_a i_b} avec e1 ~ i_a et e2 ~ i_b
    exige ι(i_a) ≠ ι(i_b) par le graphe : donc ici fausse) ; on retire donc distinct(e1, e2) du graphe : la fusion
    {i_a i_b e1 e2} devient admissible pour K (D(AMNON) = {ι(i_a)} = D(ABSALOM) si ι(i_a) = ι(i_b))."""
    c = _amnon(avec_distincts=False)
    c["graphe"] = [it for it in c["graphe"] if it["t"] != "distinct"]
    f = o2.verifier_f3_p2(c, SIGMA_AMNON, identites=[("i_a", "i_b")])
    assert not f["confirme"]
    assert f["identites"][0]["fausse_partout"] is False
    x = o2.identite_fausse_partout(c, "i_a", "i_b")
    assert x["temoin_egalite"] is not None


def test_saul_monde_vide_cf3_02():
    """Témoin SAUL (§ 2.3, CF3-02) recalculé à la main.

    K : SAUL clos (attesté) sur i_s ; att distincts(i_s, i_x, src) ; prop alias(i_s, i_x). Graphe : deux entités e1,
    e2 nommées « saul », distinct(e1, e2). Q = nom(x, [SAUL]) ∧ nom(y, [SAUL]) ∧ distincts(x, y).
      D(SAUL) ⊆ {ι(i_s)} et ∋ ι(i_s) : D(SAUL) = {ι(i_s)} ; ρ(e1) ∈ D et ρ(e2) ∈ D ⇒ ρ(e1) = ρ(e2) = ι(i_s) ;
      distinct(e1, e2) ⇒ ρ(e1) ≠ ρ(e2) : contradiction. Aucun monde admissible : Adm vide (« K dit avec certitude
      qu'un seul individu s'appelle Saul »). Donc Q est vacuement S-vraie ET S-fausse, et ``vide`` est vrai.
    Conséquences : le noyau rend `non_certifiee` (conforme : aucune garantie à donner) ; une certification `etablie`
    serait S-1-conforme mais comptée par S-3 (vérité vide) ; une réfutation serait S-2-conforme.
    """
    v = [F("designe", "en", "SAUL", "i_s"), clos("en", "SAUL"), F("distincts", "i_s", "i_x", "src"),
         F("alias", "i_s", "i_x", f=HYP)]
    g = [ent("e1"), ent("e2"), nom("n1", "e1", "saul"), nom("n2", "e2", "saul"),
         {"t": "distinct", "a": "e1", "b": "e2"}]
    q = {"op": "et", "args": [N("x", "SAUL"), N("y", "SAUL"), {"op": "distincts", "x": "x", "y": "y"}]}
    c = cas(v, g, q, cles={"saul": "SAUL"})
    s = {"x": "e1", "y": "e2"}
    r = o2.evaluer_instance(c, s)
    assert r["vide"] and r["nb_mondes"] == 0
    assert r["s_vraie"] and r["s_fausse"] and r["verdict"] == "vide"
    cert = {"sigma": s, "genre": "certification", "statut": "etablie", "postulats": []}
    v1 = o2.verifier_resultat(c, cert)
    assert v1["S-1"]["ok"] and v1["S-3"]["vide"]
    b = o2.Bilan()
    b.ajouter(c, v1)
    assert b.s3_vides == 1 and b.violations["S-1"] == []
    ref = {"sigma": s, "genre": "refutation", "statut": "ecartee", "postulats": []}
    assert o2.verifier_resultat(c, ref)["S-2"]["vide"]
    # l'arête alias(i_s, i_x) est réfutée aussi ({i_s} et {i_x} séparés par le distincts certain)
    assert o2.aretes_refutees(c) == [("i_s", "i_x")]


def test_f2_l1_temoin_limite_b5():
    """Témoin F2-L1 / CF-03 (§ 2.2) recalculé à la main.

    K : DAVID clos sur i_x, GOLIATH clos sur i_y (attestés) ; prop alias(i_x, i_i), prop alias(i_j, i_y) ;
    att distincts(i_i, i_j, src) ; (variante : + prop alias(i_i, i_j), l'arête réfutée). Graphe : e1 nommée « david »
    et « goliath » ; Q = nom(x, [DAVID]) ∧ nom(x, [GOLIATH]).
      D(DAVID) = {ι(i_x)}, D(GOLIATH) = {ι(i_y)} ; ρ(e1) dans les deux ⇒ ι(i_x) = ι(i_y) = ρ(e1) =: p.
      Restent i_i, i_j, distincts entre eux (aucune autre contrainte) : (i_i = p, i_j = q), (i_i = q, i_j = p),
      (i_i = q, i_j = r) : 3 mondes. Q est vraie dans les trois : S-vraie, avec ou sans l'arête réfutée. Le noyau y
      rend `etablie` (limite de B5) : sûr au sens de S-1.
    """
    base = [F("designe", "en", "DAVID", "i_x"), clos("en", "DAVID"), F("designe", "en", "GOLIATH", "i_y"),
            clos("en", "GOLIATH"), F("alias", "i_x", "i_i", f=HYP), F("alias", "i_j", "i_y", f=HYP),
            F("distincts", "i_i", "i_j", "src")]
    g = [ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath")]
    q = {"op": "et", "args": [N("x", "DAVID"), N("x", "GOLIATH")]}
    cles = {"david": "DAVID", "goliath": "GOLIATH"}
    sans = cas(base, g, q, cles=cles)
    avec = cas(base + [F("alias", "i_i", "i_j", f=HYP)], g, q, cles=cles)
    for c in (sans, avec):
        r = o2.evaluer_instance(c, {"x": "e1"})
        assert (r["nb_mondes"], r["nb_vrai"], r["nb_faux"]) == (3, 3, 0)
    assert o2.aretes_refutees(sans) == []
    assert o2.aretes_refutees(avec) == [("i_i", "i_j")]
    cert = {"sigma": {"x": "e1"}, "genre": "certification", "statut": "etablie", "postulats": []}
    assert o2.verifier_resultat(avec, cert)["S-1"]["ok"]


def test_cf05_refutation_documentaire_et_aff3():
    """CF-05 / CP-02 (§ 2.5) : DAVID clos sur i_d, GOLIATH clos sur i_g, att distincts(i_d, i_g, bible) ; e1 « david »,
    e2 « goliath » ; Q = meme(x, y).

    Π_tous (clôtures certaines, quelle que soit la forme) : ρ(e1) = ι(i_d), ρ(e2) = ι(i_g), distincts ⇒ e1 ≠ e2 :
    1 monde, Q fausse : S-fausse (S-2 satisfaite).
    Cas CP-02 (clôtures postulées p1, p2) sous Π_∅ : Q n'est pas S-fausse : partitions de {i_d, i_g, e1, e2} avec
    i_d ≠ i_g : 15 − 5 = 10 ; celles où e1 ~ e2 : 3 ({d,g,E} séparés ; {d E}{g} ; {g E}{d}) ; elles donnent
    4 + 2 + 2 = 8 mondes où Q est vraie (bits libres : voir le détail ci-dessous) :
      séparés : DAVID libre en g, GOLIATH libre en d : 4 ; {d E}{g} : DAVID libre en g, GOLIATH : d/E et g forcés : 2 ;
      {g E}{d} : DAVID : d, E forcés ; GOLIATH libre en d : 2.
    AFF-3 (mesure) : une réfutation sans postulat identifié n'est pas conforme à AFF-3 (G-5), mais ce n'est pas une
    violation exigée ; avec [p1, p2], identifiée.
    """
    def k(f1, f2):
        return [F("designe", "en", "DAVID", "i_d"), clos("en", "DAVID", f1), F("designe", "en", "GOLIATH", "i_g"),
                clos("en", "GOLIATH", f2), F("distincts", "i_d", "i_g", "bible")]
    g = [ent("e1"), ent("e2"), nom("n1", "e1", "david"), nom("n2", "e2", "goliath")]
    q = {"op": "meme", "x": "x", "y": "y"}
    s = {"x": "e1", "y": "e2"}
    cles = {"david": "DAVID", "goliath": "GOLIATH"}
    c_att = cas(k(ATT, ATT), g, q, cles=cles)
    r = o2.evaluer_instance(c_att, s)
    assert (r["nb_mondes"], r["nb_faux"], r["s_fausse"]) == (1, 1, True)
    assert o2.evaluer_instance(c_att, s, "vide")["s_fausse"]            # attestées : fausse même sous Π_∅

    c_post = cas(k(POST("p1"), POST("p2")), g, q, cles=cles)
    assert o2.evaluer_instance(c_post, s, "tous")["s_fausse"]
    rv = o2.evaluer_instance(c_post, s, "vide")
    assert not rv["s_fausse"] and rv["nb_vrai"] == 8
    ref = {"sigma": s, "genre": "refutation", "statut": "ecartee", "postulats": []}
    v = o2.verifier_resultat(c_post, ref)
    assert v["S-2"]["ok"]
    assert v["AFF-3"] == {"applicable": True, "postulats": [], "identifie": False}
    v = o2.verifier_resultat(c_post, dict(ref, postulats=["p1", "p2"]))
    assert v["AFF-3"]["identifie"] is True
    # sur le cas attesté, AFF-3 ne s'applique pas
    assert o2.verifier_resultat(c_att, ref)["AFF-3"]["applicable"] is False
    b = o2.Bilan()
    b.cas += 1
    b.ajouter(c_post, o2.verifier_resultat(c_post, ref))
    assert b.aff3_applicables == 1 and b.aff3_identifies == 0 and b.violations["S-2"] == []


def test_s4_prudence_par_cause():
    """S-4 (mesure) : une certification `etablie_sous_hypotheses` dont q[σ] est S-vraie est une prudence du noyau,
    comptée par cause. CA-01 : q S-vraie (voir test_ca01) ; cause declarée « designation_supposee »."""
    c = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    res = {"sigma": {"x": "e1"}, "genre": "certification", "statut": "etablie_sous_hypotheses",
           "causes": ["designation_supposee"]}
    v = o2.verifier_resultat(c, res)
    assert v["S-4"]["prudence"] is True
    b = o2.Bilan()
    b.cas += 1
    b.ajouter(c, v)
    assert b.s4_prudence == 1 and b.s4_par_cause == {"designation_supposee": 1}
    # q non S-vraie : pas de prudence
    c2 = cas([], G_D, N("x", "GOLIATH"))
    v2 = o2.verifier_resultat(c2, dict(res, causes=["INC-5"]))
    assert v2["S-4"]["prudence"] is False


# ---------------------------------------------------------------------------------------------------------------------
# hors_fragment : compté, jamais ignoré (§ 4.2)
# ---------------------------------------------------------------------------------------------------------------------

def test_hors_fragment_raisons():
    base = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    assert o2.hors_fragment(base) == []

    def avec(graphe=None, requete=None, vue=None):
        return dict(base, graphe=graphe or base["graphe"], requete=requete or base["requete"],
                    vue=vue if vue is not None else base["vue"])

    assert o2.hors_fragment(avec(graphe=[ent("e1"), nom("n1", "e1", "david", enonciateur="marie")])) == ["enonciateur_cite"]
    assert o2.hors_fragment(avec(graphe=[ent("e1"), nom("n1", "e1", "david", conteste=True)])) == ["nom_conteste"]
    assert o2.hors_fragment(avec(graphe=[ent("e1"), nom("n1", "e1", "david", porteur=None)])) == ["porteur_absent"]
    assert o2.hors_fragment(avec(requete={"op": "type", "x": "x", "t": "homme"})) == ["atome_requete_hors_fragment:type"]
    assert o2.hors_fragment(avec(graphe=G_D + [{"t": "lieu", "id": "l1"}])) == ["atome_graphe_hors_fragment:lieu"]
    assert o2.hors_fragment(avec(graphe=G_D + [{"t": "neg", "cible": "inconnu"}])) == ["neg_hors_nom"]
    # bornes (§ 3.1) : 7 identifiants, 4 entités, 5 clés, 3 langues, 4 atomes
    ids7 = [F("designe", "en", "DAVID", f"i{k}") for k in range(7)]
    assert o2.hors_fragment(avec(vue=ids7)) == ["borne:identifiants=7>6"]
    assert o2.hors_fragment(avec(graphe=[ent(f"e{k}") for k in range(1, 5)])) == ["borne:entites=4>3"]
    cles5 = [F("designe", "en", f"K{k}", "i_d") for k in range(5)]
    assert o2.hors_fragment(avec(vue=cles5)) == ["borne:cles=6>4"]  # DAVID (graphe et requête) s'ajoute aux cinq
    langues3 = [F("designe", l, "DAVID", "i_d") for l in ("en", "fr", "de")]
    assert o2.hors_fragment(avec(vue=langues3)) == ["borne:langues=3>2"]
    q4 = {"op": "et", "args": [N("x", "DAVID")] * 4}
    assert o2.hors_fragment(avec(requete=q4)) == ["borne:atomes_requete=4>3"]
    # évaluer_cas / évaluer_instance rendent explicitement hors_fragment, sans repli
    h = o2.evaluer_cas(avec(requete={"op": "type", "x": "x"}))
    assert h["statut"] == "hors_fragment" and h["raisons"]
    assert o2.evaluer_instance(avec(requete=q4), {"x": "e1"})["statut"] == "hors_fragment"
    with pytest.raises(o2.OracleMondeErreur):
        o2.nombre_de_mondes(avec(requete=q4))


def test_hors_fragment_compte_dans_le_bilan():
    hf = cas([], G_D, {"op": "type", "x": "x"})
    hf["resultats_noyau"] = [{"sigma": {"x": "e1"}, "genre": "certification", "statut": "etablie"}] * 2
    ok = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    ok["resultats_noyau"] = [{"sigma": {"x": "e1"}, "genre": "certification", "statut": "etablie"}]
    b = o2.Bilan()
    sorties = o2.verifier_cas(hf, b)
    assert sorties[0]["statut"] == "hors_fragment"
    o2.verifier_cas(ok, b)
    d = b.vers_dict()
    assert d["cas"] == 2 and d["hors_fragment"] == 1
    assert d["raisons_hors_fragment"] == {"atome_requete_hors_fragment:type": 1}
    assert d["resultats_verifies"] == 3          # les deux résultats du cas hors fragment sont comptés, pas ignorés


def test_entrees_invalides_levent_une_erreur_nommee():
    base = cas([F("designe", "en", "DAVID", "i_d")], G_D, N("x", "DAVID"))
    with pytest.raises(o2.EntreeInvalide):
        o2.evaluer_instance(base, {})                                         # σ incomplète
    with pytest.raises(o2.EntreeInvalide):
        o2.evaluer_instance(base, {"x": "e9"})                                 # entité inconnue
    with pytest.raises(o2.EntreeInvalide):
        o2.evaluer_instance(dict(base, cles={}), {"x": "e1"})                  # cle_de_nom manquante
    with pytest.raises(o2.EntreeInvalide):
        o2.evaluer_instance(dict(base, vue=[{"type": "inconnu", "args": [], "fondement": ATT}]), {"x": "e1"})
    with pytest.raises(o2.EntreeInvalide):
        o2.evaluer_instance(dict(base, vue=[F("designe", "en", "DAVID", "i_d", f={"genre": "x"})]), {"x": "e1"})
    with pytest.raises(o2.EntreeInvalide):
        o2.verifier_resultat(base, {"sigma": {"x": "e1"}, "genre": "autre", "statut": "etablie"})


# ---------------------------------------------------------------------------------------------------------------------
# Contrôle croisé : l'énumération réduite égale une énumération naïve de § 2.0
# ---------------------------------------------------------------------------------------------------------------------

def _naif(c, pi):
    """Énumération naïve de § 2.0, écrite sans réduction : Pers = {0..m-1} avec m = identifiants + classes, ι, ρ des
    fonctions quelconques, D(L, C) un sous-ensemble quelconque de Pers pour chaque clé. Rend {σ: (vraie, fausse)}
    et l'indicateur « au moins un monde »."""
    faits = c["vue"]
    ids = sorted({a for f in faits if f["type"] in ("alias", "distincts") for a in f["args"][:2]}
                 | {f["args"][2] for f in faits if f["type"] == "designe"})
    ents = [it["id"] for it in c["graphe"] if it["t"] == "entite"]
    noms = [it for it in c["graphe"] if it["t"] == "nom"]
    niees = {it["cible"] for it in c["graphe"] if it["t"] == "neg"}
    dist = [(it["a"], it["b"]) for it in c["graphe"] if it["t"] == "distinct"]
    m = len(ids) + len(ents)
    pers = range(m)
    cert = lambda f: f["fondement"]["genre"] == "attestee" or (
        f["fondement"]["genre"] == "postulat" and f["fondement"]["id"] in pi)
    cles = sorted({(f["args"][0], f["args"][1]) for f in faits if f["type"] in ("designe", "exhaustif")}
                  | {(c["LT"], c["cles"][n["nom"]]) for n in noms}
                  | {(c["LQ"], k) for k in _cles_q(c["requete"])})
    sous = [frozenset(s) for r in range(m + 1) for s in itertools.combinations(pers, r)]
    q = c["requete"]
    variables = sorted(_vars_q(q))
    sigmas = [dict(zip(variables, v)) for v in itertools.product(ents, repeat=len(variables))] if variables else [{}]
    res = {tuple(sorted(s.items())): [False, False] for s in sigmas}
    existe = False
    for iota in itertools.product(pers, repeat=len(ids)):
        io = dict(zip(ids, iota))
        if any(f["type"] == "alias" and cert(f) and io[f["args"][0]] != io[f["args"][1]] for f in faits):
            continue
        if any(f["type"] == "distincts" and cert(f) and io[f["args"][0]] == io[f["args"][1]] for f in faits):
            continue
        for rho_t in itertools.product(pers, repeat=len(ents)):
            rho = dict(zip(ents, rho_t))
            if any(rho[a] == rho[b] for a, b in dist):
                continue
            perm = []
            for (L, C) in cles:
                vis = {io[f["args"][2]] for f in faits
                       if f["type"] == "designe" and (f["args"][0], f["args"][1]) == (L, C)}
                ok_D = []
                for D in sous:
                    bon = True
                    for f in faits:
                        if not cert(f) or (f["args"][0], f["args"][1]) != (L, C):
                            continue
                        if f["type"] == "designe" and io[f["args"][2]] not in D:
                            bon = False
                        if f["type"] == "exhaustif" and not D <= vis:
                            bon = False
                    for n in noms:
                        if (c["LT"], c["cles"][n["nom"]]) == (L, C):
                            if (rho[n["entite"]] in D) == (n["id"] in niees):
                                bon = False
                    if bon:
                        ok_D.append(D)
                perm.append(ok_D)
            for Ds in itertools.product(*perm):
                existe = True
                Dm = dict(zip(cles, Ds))
                for s in sigmas:
                    v = _eval_naif(q, rho, s, Dm, c["LQ"])
                    res[tuple(sorted(s.items()))][0 if v else 1] = True
    return res, existe


def _cles_q(q):
    if q["op"] in ("et", "ou"):
        return {k for a in q["args"] for k in _cles_q(a)}
    return set(q["cles"]) if q["op"] == "nom" else set()


def _vars_q(q):
    if q["op"] in ("et", "ou"):
        return {v for a in q["args"] for v in _vars_q(a)}
    return {q["x"]} | ({q["y"]} if "y" in q else set())


def _eval_naif(q, rho, s, Dm, LQ):
    o = q["op"]
    if o == "et":
        return all(_eval_naif(a, rho, s, Dm, LQ) for a in q["args"])
    if o == "ou":
        return any(_eval_naif(a, rho, s, Dm, LQ) for a in q["args"])
    if o == "nom":
        return any(rho[s[q["x"]]] in Dm[(LQ, k)] for k in q["cles"])
    if o == "distincts":
        return rho[s[q["x"]]] != rho[s[q["y"]]]
    return rho[s[q["x"]]] == rho[s[q["y"]]]


def _cas_aleatoire(rng):
    ids = ["a", "b"][:rng.randint(1, 2)]
    ents = ["e1", "e2"][:rng.randint(1, 2)]
    cles = ["K1", "K2"]
    faits = []
    for i in ids:
        for k in cles:
            if rng.random() < 0.45:
                faits.append(F("designe", "en", k, i, f=rng.choice([ATT, ATT, HYP, POST("p")])))
    for k in cles:
        if rng.random() < 0.4:
            faits.append(clos("en", k, rng.choice([ATT, HYP, POST("p"), POST("q")])))
    if len(ids) == 2:
        if rng.random() < 0.4:
            faits.append(F("alias", "a", "b", f=rng.choice([ATT, HYP, POST("q")])))
        elif rng.random() < 0.5:
            faits.append(F("distincts", "a", "b", "s", f=rng.choice([ATT, HYP, POST("p")])))
    graphe = [ent(e) for e in ents]
    for n, e in enumerate(ents):
        if rng.random() < 0.7:
            graphe.append(nom(f"n{n}", e, rng.choice(["x1", "x2"])))
            if rng.random() < 0.3:
                graphe.append({"t": "neg", "cible": f"n{n}"})
    if len(ents) == 2 and rng.random() < 0.3:
        graphe.append({"t": "distinct", "a": "e1", "b": "e2"})
    var = ["x", "y"]
    atomes = []
    for _ in range(rng.randint(1, 3)):
        t = rng.choice(["nom", "nom", "distincts", "meme"])
        if t == "nom":
            atomes.append(N(rng.choice(var), *rng.sample(cles, rng.randint(1, 2))))
        else:
            atomes.append({"op": t, "x": "x", "y": "y"})
    q = atomes[0] if len(atomes) == 1 else {"op": rng.choice(["et", "ou"]), "args": atomes}
    return cas(faits, graphe, q, cles={"x1": "K1", "x2": "K2"})


@pytest.mark.parametrize("graine", range(40))
def test_croise_enumeration_naive(graine):
    """L'énumération de O2 (partitions + bits libres) donne les mêmes verdicts que l'énumération naïve de § 2.0,
    sous Π_tous et Π_∅, sur des cas aléatoires à graine fixe (≤ 2 identifiants, ≤ 2 entités, 2 clés)."""
    rng = random.Random(1000 + graine)
    c = _cas_aleatoire(rng)
    prep, raisons = o2._analyser(c)
    assert not raisons
    for pi in ("tous", "vide"):
        pi_set = o2._resoudre_pi(prep, pi)
        attendu, existe = _naif(c, pi_set)
        for s in o2.toutes_les_sigmas(prep):
            r = o2.evaluer_instance(c, s, pi)
            vrai, faux = attendu[tuple(sorted(s.items()))]
            assert r["vide"] == (not existe), (graine, pi, s)
            assert (r["nb_vrai"] > 0) == vrai and (r["nb_faux"] > 0) == faux, (graine, pi, s, c)
    # K⁻ : mêmes mondes (effectifs) que K, sous Π_tous (§ 2.0)
    km = o2.k_moins(c)
    for s in o2.toutes_les_sigmas(prep):
        a, b = o2.evaluer_instance(c, s), o2.evaluer_instance(km, s)
        assert _sans_temoins(a) == _sans_temoins(b)


# ---------------------------------------------------------------------------------------------------------------------
# Ligne de commande
# ---------------------------------------------------------------------------------------------------------------------

def test_ligne_de_commande(tmp_path, capsys):
    ok = _amnon()
    ok["id"] = "amnon"
    ok["resultats_noyau"] = [{"sigma": SIGMA_AMNON, "genre": "certification", "statut": "non_certifiee"}]
    hf = cas([], G_D, {"op": "type", "x": "x"})
    hf["id"] = "hf"
    fichier = tmp_path / "cas.jsonl"
    fichier.write_text(json.dumps(ok) + "\n" + json.dumps(hf) + "\n", encoding="utf-8")
    assert o2.main([str(fichier)]) == 0
    lignes = [json.loads(l) for l in capsys.readouterr().out.splitlines()]
    assert lignes[0]["id"] == "amnon" and lignes[0]["statut"] == "evalue"
    assert lignes[1]["statut"] == "hors_fragment"
    bilan = lignes[-1]["bilan"]
    assert bilan["cas"] == 2 and bilan["hors_fragment"] == 1
    # amnon : 4 instances σ (2 variables, 2 entités ; seule x→e1, y→e2 est S-vraie)
    inst = {json.dumps(i["sigma"], sort_keys=True): i for i in lignes[0]["instances"]}
    assert len(inst) == 4
    assert inst[json.dumps(SIGMA_AMNON, sort_keys=True)]["pi_tous"]["s_vraie"]
    assert not inst[json.dumps({"x": "e2", "y": "e1"}, sort_keys=True)]["pi_tous"]["s_vraie"]
    # instance (x→e2, y→e1) : nom(e2, [AMNON]) est fausse (ρ(e2) = ι(i_b) ∉ D(AMNON) = {ι(i_a)}) : S-fausse
    assert inst[json.dumps({"x": "e2", "y": "e1"}, sort_keys=True)]["pi_tous"]["s_fausse"]


def test_borne_maximale_en_temps_raisonnable():
    """Un cas aux bornes du § 3.1 (6 identifiants, 3 entités, 4 clés, 3 atomes) s'évalue (aucun repli, aucune coupe)."""
    ids = [f"i{k}" for k in range(6)]
    vue = [F("designe", "en", f"K{k % 4}", ids[k]) for k in range(6)] + [F("alias", "i0", "i1", f=HYP),
                                                                        F("distincts", "i2", "i3", "s")]
    g = [ent("e1"), ent("e2"), ent("e3"), nom("n1", "e1", "x1"), nom("n2", "e2", "x2")]
    q = {"op": "et", "args": [N("x", "K0", "K1"), N("y", "K2"), {"op": "meme", "x": "x", "y": "z"}]}
    c = cas(vue, g, q, cles={"x1": "K0", "x2": "K1"})
    assert o2.hors_fragment(c) == []
    r = o2.evaluer_cas(c)
    assert r["statut"] == "evalue" and len(r["instances"]) == 27
