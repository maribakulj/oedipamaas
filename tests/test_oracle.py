"""L'oracle Python du noyau (tests/oracle/oracle_noyau.py), écrit d'après docs/NOYAU.md seul, confronté aux deux
moteurs Prolog sur des cas tirés (graine fixe) : aucun désaccord (journal de qualification, D16).

Tranche 2 (docs/NOYAU_0_4.md, « Tranche 2 après la revue sémantique », B2 ; § 8). Les critères des comparaisons :
  (A) `test_oracle_sans_desaccord_avec_individus_convention_cle` : la régression 0.3 sous `individus(convention_cle)` (la configuration du
      § 8). Chaque désaccord avec 0.3 appartient à une famille déclarée AVANT l'exécution (INC-3 ; INC-5 et INC-6 étendues ; distinction
      documentaire aux alias certains près, B3 : `recoupement_t2.FAMILLES`, classificateurs écrits d'après leur définition) ET est recoupé par
      l'oracle de la tranche 2 sur la vue complète (statut, σ, hypothèses, autres classes), avec une traduction fidèle de K (`sens` et `sous`
      compris). Un cas non classé, ou non recoupé, fait échouer le test. Taille : n = 2000 et trois graines, assez pour rencontrer des
      désaccords : le test exige d'en rencontrer (il ne compte pas sur leur absence).
  (B) `test_oracle_sans_desaccord` : le mode `aucun` (sans individus ni convention). Ce test exigeait, avant B2, « 0 désaccord avec 0.3 » :
      cela contredisait le § 8 (E8 : « sans individus ni convention, aucune conclusion par nom n'est sans hypothèse », alors que 0.3 en
      concluait sans hypothèse). Il exige désormais 0 divergence des deux moteurs avec l'oracle de la tranche 2, et l'invariant du § 8
      (aucune preuve sans hypothèse ne cite un appui de nom). La comparaison avec 0.3 est une MESURE, écrite dans un fichier : jamais une
      assertion.
Les deux comparaisons rejouent les générateurs de 0.3 (jeux `oracle` et `gen`)."""
import json
import os
import shutil
import sys
from pathlib import Path

import pytest

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI / "oracle"))

import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402
import recoupement_t2 as X  # noqa: E402

SWIPL = shutil.which("swipl") is not None
N_CAMPAGNE = 2000
GRAINES = X.GRAINES


def _campagnes(jeu, mode, tmp_path):
    out = []
    for graine in GRAINES:
        res = X.campagne(jeu, graine, N_CAMPAGNE, mode, rep=str(tmp_path / f"{mode}_{jeu}_{graine}"))
        X.ecrire_resultats(res, str(tmp_path / "resultats"))
        out.append(res)
    return out


# ---------------------------------------------------------------------------------------------------------
# (B) Le mode `aucun` : les moteurs contre l'oracle de la tranche 2 (0 divergence) ; 0.3 : une mesure
# ---------------------------------------------------------------------------------------------------------

@pytest.mark.skipif(not SWIPL, reason="swipl absent")
@pytest.mark.parametrize("jeu", ["oracle", "gen"])
def test_oracle_sans_desaccord(jeu, tmp_path):
    """B2 (B). Mode `aucun` (aucun individu : designe, alias et distincts vides) : les deux moteurs égalent l'oracle de la tranche 2 sur la
    vue complète (statuts, σ, hypothèses 0.4, substitutions contradictoires, non certifiées, fausses), traduction fidèle de K (`sens` et
    `sous` compris) : 0 divergence. Invariant du § 8 : aucune preuve sans hypothèse ne cite un appui de nom.
    Ancien attendu (avant B2) : « 0 désaccord avec 0.3 en mode `aucun` ». Il contredisait le § 8 (E8 : sans individus ni convention, aucune
    conclusion par nom n'est sans hypothèse). La comparaison avec 0.3 reste une mesure gardée (668 désaccords le 14/12), écrite dans un
    fichier, jamais une assertion."""
    res = _campagnes(jeu, "aucun", tmp_path)
    for r in res:
        assert r["n"] == N_CAMPAGNE
        assert not r["divergences_t2"], (r["graine"], r["divergences_t2"][:3])
        assert not r["invariant_8"], (r["graine"], r["invariant_8"][:3])
    # la mesure avec 0.3 : écrite, jamais assertée
    mesure = {"jeu": jeu, "n": N_CAMPAGNE, "graines": list(GRAINES),
              "ecarts_avec_0_3": {str(r["graine"]): len(r["ecarts_03"]) for r in res},
              "statuts": {str(r["graine"]): r["statuts"] for r in res}}
    chemin = tmp_path / f"mesure_0_3_aucun_{jeu}.json"
    chemin.write_text(json.dumps(mesure, ensure_ascii=False, indent=1), encoding="utf-8")
    assert chemin.exists()
    if os.environ.get("OEDIPAMAAS_MESURES"):                    # un dossier de résultats, hors du dépôt
        Path(os.environ["OEDIPAMAAS_MESURES"]).mkdir(parents=True, exist_ok=True)
        shutil.copy(chemin, Path(os.environ["OEDIPAMAAS_MESURES"]) / chemin.name)
    print(f"mesure 0.3 / aucun, jeu {jeu} : {mesure['ecarts_avec_0_3']} (informatif)")


# ---------------------------------------------------------------------------------------------------------
# (A) La régression 0.3 sous individus(convention_cle) : familles déclarées et recoupement par l'oracle t2
# ---------------------------------------------------------------------------------------------------------

@pytest.mark.skipif(not SWIPL, reason="swipl absent")
@pytest.mark.parametrize("jeu", ["oracle", "gen"])
def test_oracle_sans_desaccord_avec_individus_convention_cle(jeu, tmp_path):
    """B2 (A). Tranche 2 (docs/NOYAU_0_4.md, § 8) : la comparaison avec 0.3 emploie l'adaptateur avec ses trois options, dont
    individus(convention_cle). Ancien attendu : « la vue de 0.3, hors INC-3 » (0 désaccord) ; il ne tenait que parce que n = 300 tombait avant
    les premiers désaccords (indices 432 et 1192 sur 2000). Désormais : chaque désaccord est classé dans une famille déclarée
    (recoupement_t2.FAMILLES) ET recoupé par l'oracle de la tranche 2 ; aucun cas non classé ni non recoupé ; et la taille rencontre des
    désaccords."""
    res = _campagnes(jeu, "convention_cle", tmp_path)
    for r in res:
        assert r["n"] == N_CAMPAGNE
        assert not r["divergences_t2"], (r["graine"], r["divergences_t2"][:3])
        non_classes = X.ecarts_non_classes(r)
        assert not non_classes, (r["graine"], [(e["indice"], e["classification"]) for e in non_classes[:3]])
        non_recoupes = X.ecarts_non_recoupes(r)
        assert not non_recoupes, (r["graine"], [(e["indice"], e["recoupe"]) for e in non_recoupes[:3]])
    total = sum(len(r["ecarts_03"]) for r in res)
    assert total >= 1, "la campagne ne rencontre aucun désaccord : sa taille ne prouve rien"
    familles = {}
    for r in res:
        for fam, k in X.familles_comptees(r).items():
            familles[fam] = familles.get(fam, 0) + k
    assert set(familles) <= set(X.FAMILLES), familles
    print(f"régression 0.3, convention_cle, jeu {jeu} : {total} cas en écart, familles {familles}")


def test_le_mode_d_individus_inconnu_est_refuse():
    """Aucun repli : un mode d'individus inconnu est une erreur, jamais le mode sans individus."""
    sys.path.insert(0, str(ICI / "oracle"))
    import differentiel as D
    with pytest.raises(ValueError):
        D.choisir_individus("convention_clef")
    D.choisir_individus("convention_cle")
    assert "individus(convention_cle)" in D.ADAPTATION
    D.choisir_individus("aucun")
    assert "individus" not in D.ADAPTATION
    with pytest.raises(ValueError):
        X.k04_fidele(O.k_de_test(), None, None, "convention_clef")


# ---------------------------------------------------------------------------------------------------------
# La traduction fidèle de K (la revue : l'ancien outil construisait un K vide en mode `aucun`)
# ---------------------------------------------------------------------------------------------------------

def _cas(jeu, n=60, graine=20261214):
    return list(O.cas_aleatoires(graine, n, jeu))


@pytest.mark.parametrize("jeu", ["oracle", "gen"])
def test_traduction_fidele_de_k_sens_sous_et_individus(jeu):
    K3 = X.k3_du_jeu(jeu)
    for g, f in _cas(jeu):
        try:
            O.vue(g, K3, f)
        except O.MalFormee:
            continue
        for mode in X.MODES:
            k = X.k04_fidele(K3, g, f, mode)
            assert k.sens and k.sous is not None and k.exhaustif, "K ne doit pas être vide : sens et exhaustivité de 0.3"
            assert k.valider() == []
            assert k.noms is None and dict(k.cles_table) == dict(K3.cles)
            if mode == "aucun":
                assert not (k.ind_designe or k.ind_alias or k.ind_distincts or k.ind_exh)
            else:
                cles = X.cles_du_cas(K3, g, f)
                assert {c for (_, c, _) in k.ind_designe} == cles == {c for (_, c) in k.ind_exh}
                assert all(i == ("cle", c) and L == "en" for (L, c, i) in k.ind_designe)
                assert k.ind_alias == {(("cle", a), ("cle", b)) for a, b in K3.alias}
                assert k.ind_distincts == {(("cle", a), ("cle", b), s) for a, b, s in K3.distincts_documentes}
                for (L, c, i) in k.ind_designe:                               # fondements (adaptateur : postulat de la convention)
                    assert k.fondement(("designe", L, c, i))[:2] == ("postulat", "convention:cle_individu")
                    assert k.fondement(("exhaustif", ("designe", L, c)))[:2] == ("postulat", "convention:cle_individu")
                for a, b in K3.alias:
                    assert k.fondement(("alias", ("cle", a), ("cle", b)))[0] == "attestee"


@pytest.mark.parametrize("jeu", ["oracle", "gen"])
def test_un_k_vide_ne_donnerait_pas_la_meme_vue_que_la_traduction_fidele(jeu):
    """Sensibilité : l'ancien outil (K 0.4 sans `sens` ni `sous`, repli D20) rend, sur des cas lexicaux, une vue différente de la vue fidèle ;
    la traduction fidèle n'est donc pas une formalité."""
    K3 = X.k3_du_jeu(jeu)
    diff = 0
    for g, f in _cas(jeu, 300):
        try:
            fidele = X.vue_oracle_t2(g, K3, f, "aucun")
            vide = Q.vue(g, Q.construire_k([], "complet", "t", cles=dict(K3.cles)), f, "en", "en", tranche=2)
        except O.MalFormee:
            continue
        if fidele["statut"] != vide.statut:
            diff += 1
    assert diff >= 1, diff


@pytest.mark.parametrize("jeu", ["oracle", "gen"])
def test_l_oracle_t2_sur_k_fidele_sans_individus_ne_conclut_aucun_nom_sans_hypothese(jeu):
    """§ 8 (E8) sur l'oracle lui-même, en mode `aucun` : aucune solution sans hypothèse n'emploie un atome `nom`."""
    K3 = X.k3_du_jeu(jeu)
    for g, f in _cas(jeu, 400):
        try:
            v = Q.vue(g, X.k04_fidele(K3, g, f, "aucun"), f, "en", "en", tranche=2)
        except O.MalFormee:
            continue
        for sel, _, hy in v.certifiables:
            if not hy:
                assert not any(x[0] == "nom" for _, x in sel if O.est_atome(x)), (sel, f)


# ---------------------------------------------------------------------------------------------------------
# Les classificateurs de familles : ce qu'ils acceptent et ce qu'ils refusent (écrits d'après les définitions)
# ---------------------------------------------------------------------------------------------------------

K3T = O.k_de_test()        # alias JÉRÔME~HIERONYMUS, SOPHRONIUS~HIERONYMUS ; distincts DAVID/GOLIATH (bible), SAÜL/HIERONYMUS (vita)


def _g(*noms):
    """Une seule classe e1 portant ces noms (les noms du K de test), un graphe valide."""
    faits = [("entite", "e1", "homme", "p_e1")] + [("nom", f"n{i}", "e1", n, f"p_n{i}") for i, n in enumerate(noms, 1)]
    return Q.construire_graphe(faits)


def _g2(noms1, noms2):
    faits = [("entite", "e1", "homme", "p_e1"), ("entite", "e2", "homme", "p_e2")]
    faits += [("nom", f"a{i}", "e1", n, f"p_a{i}") for i, n in enumerate(noms1, 1)]
    faits += [("nom", f"b{i}", "e2", n, f"p_b{i}") for i, n in enumerate(noms2, 1)]
    return Q.construire_graphe(faits)


def _sel(f):
    return list(O.selections(f))[0]


def test_motif_inc5_deux_appuis_de_nom_d_une_classe_dont_les_cles_ne_sont_pas_alias():
    f = ("et", [("nom", "x", ["HIERONYMUS"]), ("nom", "x", ["DAVID"])])
    sel, s = _sel(f), {"x": "e1"}
    assert X.motif_inc5(_g("Jérôme", "David"), K3T, sel, s)              # JÉRÔME ~ HIERONYMUS, DAVID : deux individus sans lien
    assert not X.motif_inc5(_g("Jérôme", "Sophronius"), K3T, sel, s)       # le second atome n'a pas d'appui par un nom de la classe
    f2 = ("et", [("nom", "x", ["HIERONYMUS"]), ("nom", "x", ["SOPHRONIUS"])])
    assert not X.motif_inc5(_g("Jérôme", "Sophronius"), K3T, _sel(f2), s)  # JÉRÔME ~ SOPHRONIUS (même composante) : un seul individu
    assert not X.motif_inc5(_g("Jérôme"), K3T, _sel(f2), s)
    assert not X.motif_inc5(_g("Jérôme", "David"), K3T, _sel(("nom", "x", ["HIERONYMUS"])), s)    # un seul appui


def test_motif_inc6_deux_classes_distinctes_dont_les_candidats_forment_une_composante():
    f = ("et", [("nom", "x", ["HIERONYMUS"]), ("nom", "y", ["SOPHRONIUS"]), ("distincts", "x", "y")])
    s = {"x": "e1", "y": "e2"}
    assert X.motif_inc6(_g2(["Jérôme"], ["Sophronius"]), K3T, _sel(f), s)
    assert not X.motif_inc6(_g2(["Jérôme"], ["David"]), K3T, _sel(f), s)
    assert not X.motif_inc6(_g2(["Jérôme"], ["Sophronius"]), K3T, _sel(("et", [("nom", "x", ["HIERONYMUS"]),
                                                                              ("nom", "y", ["SOPHRONIUS"])])), s)    # aucune contrainte distincts


def test_motif_b3_distinction_documentaire_aux_alias_certains_pres():
    f = ("distincts", "x", "y")
    s = {"x": "e1", "y": "e2"}
    # SAÜL / HIERONYMUS (vita) : Jérôme est alias de HIERONYMUS sans en être la clé : 0.4 la prend pour documentaire, pas 0.3
    assert X.motif_b3(_g2(["Jérôme"], ["Saül"]), K3T, _sel(f), s)
    assert not X.motif_b3(_g2(["Hieronymus"], ["Saül"]), K3T, _sel(f), s)       # les clés documentées elles-mêmes : 0.3 aussi
    assert not X.motif_b3(_g2(["Jérôme"], ["David"]), K3T, _sel(f), s)          # aucune distinction documentée
    assert X.motif_b3(_g("Jérôme", "Saül"), K3T, _sel(("meme", "x", "y")), {"x": "e1", "y": "e1"})   # `meme` dans une classe


def test_classer_desaccord_un_ecart_sans_motif_n_est_pas_classe_et_gagnee_n_est_pas_inc5():
    g, f = _g("Jérôme", "David"), ("et", [("nom", "x", ["HIERONYMUS"]), ("nom", "x", ["DAVID"])])
    sg = frozenset({("x", "e1")})
    vide = frozenset()
    sol = frozenset({(sg, frozenset())})
    # solution perdue, motif INC-5 présent : classé
    r = X.classer_desaccord(g, K3T, f, "etablie", sol, "non_certifiee", vide, sol)
    assert r["classe"] == "classe" and r["familles"] == {"INC-5": 1}
    # le même écart, mais la solution est GAGNEE par le moteur : INC-5 ne l'explique pas (jamais plus fort)
    r = X.classer_desaccord(g, K3T, f, "non_certifiee", vide, "etablie", sol, vide)
    assert r["classe"] == "non_classe" and r["non_classes"] == [("GAGNEE", {"x": "e1"})]
    # sans motif : non classé
    g2 = _g("Jérôme", "Sophronius")
    r = X.classer_desaccord(g2, K3T, f, "etablie", sol, "non_certifiee", vide, sol)
    assert r["classe"] == "non_classe"
    # aucun écart : accord
    assert X.classer_desaccord(g, K3T, f, "etablie", sol, "etablie", sol, sol)["classe"] == "accord"
    # un écart de statut seul, sans motif : non classé
    assert X.classer_desaccord(g2, K3T, f, "inconnue", vide, "contradictoire", vide, vide)["classe"] == "non_classe"


def test_classer_desaccord_inc3_est_la_definition_appliquee_a_l_oracle_03():
    """INC-3 explique σ quand la vue 0.3 + INC-3 diffère de la vue 0.3 en σ."""
    g, f = _g("David"), ("nom", "x", ["DAVID"])
    sg = frozenset({("x", "e1")})
    sol = frozenset({(sg, frozenset({("negation_autre_sens", ("type", "e1", "t"))}))})
    r = X.classer_desaccord(g, K3T, f, "etablie_sous_hypotheses", sol, "non_certifiee", frozenset(), frozenset())
    assert r["familles"].get("INC-3") == 1 and r["classe"] == "classe"
    r = X.classer_desaccord(g, K3T, f, "etablie_sous_hypotheses", sol, "non_certifiee", frozenset(), sol)    # 0.3 + INC-3 égale 0.3
    assert r["classe"] == "non_classe"
