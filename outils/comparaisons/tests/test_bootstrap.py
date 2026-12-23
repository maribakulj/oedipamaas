"""Tests de la borne de précision selon le plan de tirage (bootstrap par texte), d'après
BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.2 et § 7.3 (version de la PR 103). Données factices ; les valeurs attendues
viennent du protocole ou d'un calcul fait ici."""
import json
import math
import subprocess
import sys
from fractions import Fraction

import pytest

import estimation_pool
import pool

JUSTE, GENERAL, FAUX = ("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None)


def texte(fiche, langue="fr"):
    return {"langue": langue, "fiche": fiche, "type_de_texte": "positif"}


def couple(fiche, notation, verdict, pi=1, langue="fr", rang=1, systeme="L0", o_c=False):
    rangs = {systeme: rang}
    return dict(texte(fiche, langue), notation=notation, rangs=rangs, rangs_u_k=rangs, o_c=o_c, pi=Fraction(pi),
                reponse=verdict[0], specificite=verdict[1])


def independants(n, erreurs, notation="25F1"):
    """Un couple par texte, même probabilité : observations indépendantes."""
    textes = [texte(i) for i in range(n)]
    return [couple(i, notation, FAUX if i < erreurs else JUSTE) for i in range(n)], textes


def ligne(res, famille="25F", systeme="L0", langue="fr", seuil=None):
    (l,) = [x for x in res["lignes"]
            if (x["famille"], x["systeme"], x["langue"], x["seuil"]) == (famille, systeme, langue, seuil)]
    return l


def cp_par_somme(k, n, risque=0.05):
    """Recalcul indépendant : P(Bin(n, p) >= k) = risque, avec des coefficients entiers."""
    bas, haut = 0.0, 1.0
    for _ in range(50):
        p = (bas + haut) / 2
        queue = math.fsum(math.comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(k, n + 1))
        bas, haut = (p, haut) if queue < risque else (bas, p)
    return bas


def test_clopper_pearson_valeurs_du_protocole():
    """§ 7.2 : 4 erreurs sur 200 : 0,9548 ; 9 erreurs : 0,9228 (unilatérale) et 0,9163 (bilatérale à 95 %)."""
    cp = estimation_pool.clopper_pearson_inferieure
    assert cp(196, 200) == pytest.approx(0.9548, abs=5e-5)
    assert cp(191, 200) == pytest.approx(0.9228, abs=5e-5)
    assert cp(191, 200, 0.025) == pytest.approx(0.9163, abs=5e-5)
    assert cp(191, 200) == pytest.approx(cp_par_somme(191, 200), abs=1e-9)
    assert cp(0, 7) == 0.0 and cp(7, 7) == pytest.approx(0.05 ** (1 / 7))
    with pytest.raises(pool.Erreur):
        cp(3, 2)


def test_textes_justes_ou_faux_en_bloc():
    """40 textes de 10 couples, 4 textes entièrement faux : l'effet de plan vaut environ 10 (les couples d'un texte),
    la taille effective tombe vers 40 pour 400 codes, et la borne est sous le repère d'indépendance."""
    textes = [texte(i) for i in range(40)]
    couples = [couple(i, "25F%d" % j, FAUX if i < 4 else JUSTE, rang=j) for i in range(40) for j in range(1, 11)]
    x = ligne(estimation_pool.intervalles(couples, textes))
    s = x["stricte"]
    assert (x["textes"], x["textes_du_tirage"], x["couples"], s["estimation"]) == (40, 40, 400, 0.9)
    assert 8.5 < s["effet_de_plan"] < 11.5 and 35 < s["taille_effective"] < 47
    assert s["taille_effective"] == pytest.approx(x["couples"] / s["effet_de_plan"])
    assert s["borne_inferieure_95"] < s["clopper_pearson"]["borne_inferieure_95"] - 0.03
    assert s["clopper_pearson"]["justes"] == 360 and s["clopper_pearson"]["n"] == 400
    assert x["niveau_B"] is False and "taille effective" in x["raison_niveau_B"]


def test_couples_independants_proche_de_clopper_pearson():
    """§ 7.3 : « Clopper-Pearson sert de contrôle quand l'effet de plan est proche de 1 »."""
    couples, textes = independants(200, 10)
    s = ligne(estimation_pool.intervalles(couples, textes))["stricte"]
    assert s["estimation"] == 0.95 and s["degenere"] is False
    assert 0.9 < s["effet_de_plan"] < 1.1 and 180 < s["taille_effective"] < 222
    assert s["clopper_pearson"]["borne_inferieure_95"] == pytest.approx(cp_par_somme(190, 200), abs=1e-9)
    assert s["clopper_pearson"]["etiquette"] == "repère, observations supposées indépendantes"
    assert s["borne_inferieure_95"] == pytest.approx(cp_par_somme(190, 200), abs=0.015)
    bas, haut = s["bilaterale_95"]
    assert bas <= s["borne_inferieure_95"] < s["estimation"] < s["borne_superieure_95"] <= haut


def test_deterministe_a_graine_fixee():
    """§ 7.3 : graine publique. Même graine : même sortie, quel que soit l'ordre des entrées ; une autre langue ne
    change pas les chiffres d'une langue (tirage par strate)."""
    couples, textes = independants(60, 6)
    a = estimation_pool.intervalles(couples, textes, repliques=500)
    assert a == estimation_pool.intervalles(couples[::-1], textes[::-1], repliques=500)
    assert a["methode"]["graine"] == 20261220 and a["methode"]["repliques"] == 500
    strates = estimation_pool.strates_des_textes(textes)
    m = estimation_pool.multiplicites(strates, 50)
    assert m == estimation_pool.multiplicites(strates, 50)
    assert m != estimation_pool.multiplicites(strates, 50, graine=1)
    assert all(sum(col[r] for col in m.values()) == 60 for r in range(50))       # autant de textes que la strate
    autres = [texte(i, "en") for i in range(10)]
    b = estimation_pool.intervalles(couples + [couple(0, "25F1", FAUX, langue="en")], textes + autres, repliques=500)
    assert ligne(b) == ligne(a)
    with pytest.raises(pool.Erreur, match="répliques"):
        estimation_pool.intervalles(couples, textes, repliques=1)


def test_poids_d_inclusion_inegaux_a_la_main():
    """§ 3.2 et § 7.3 : justes adéquat (π = 1, poids 1) et trop général (π = 1/5, poids 5), faux (π = 1/20, poids 20) :
    stricte 1/26, large 6/26. Avec deux langues (fr 2 textes annotés sur 10, poids 5 ; en 2 sur 4, poids 2) et en
    anglais un juste π = 1/5 et un faux π = 1 : globale stricte (5×1 + 2×5) / (5×26 + 2×6) = 15/142."""
    textes = [texte(1), texte(2), texte(3, "en"), texte(4, "en")]
    couples = [couple(1, "25F1", JUSTE), couple(1, "25F2", GENERAL, "1/5"), couple(2, "25F3", FAUX, "1/20"),
               couple(2, "25F4", ("indecidable", None)), couple(3, "25F1", JUSTE, "1/5", "en"),
               couple(4, "25F2", FAUX, 1, "en")]
    res = estimation_pool.intervalles(couples, textes, ensemble_commun={"fr": 10, "en": 4}, repliques=400)
    fr = ligne(res)
    assert fr["stricte"]["estimation"] == pytest.approx(1 / 26) and fr["large"]["estimation"] == pytest.approx(6 / 26)
    assert (fr["couples"], fr["indecidables"], fr["textes"]) == (3, 1, 2)
    assert fr["stricte"]["clopper_pearson"]["justes"] == 1 and fr["large"]["clopper_pearson"]["justes"] == 2
    g = ligne(res, langue="globale")
    assert g["stricte"]["estimation"] == pytest.approx(15 / 142)
    assert g["large"]["estimation"] == pytest.approx(40 / 142)
    assert g["niveau_B"] is False and "par langue" in g["raison_niveau_B"]


def test_repliques_recalculent_le_ratio_de_horvitz_thompson():
    """§ 7.3 : chaque réplique garde tous les couples d'un texte tiré et leurs poids. Les quantiles sont recalculés ici
    à partir des seules multiplicités."""
    textes = [texte(1), texte(2), texte(3)]
    couples = [couple(1, "25F1", JUSTE), couple(1, "25F2", FAUX, "1/5"), couple(2, "25F3", JUSTE, "1/20"),
               couple(3, "25F4", FAUX)]
    m = estimation_pool.multiplicites(estimation_pool.strates_des_textes(textes), 1000)
    a, b, c = (m[k] for k in sorted(m))
    valeurs = sorted((a[r] + 20 * b[r]) / (6 * a[r] + 20 * b[r] + c[r]) for r in range(1000))
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=1000))["stricte"]
    assert s["borne_inferieure_95"] == pytest.approx(valeurs[49])              # rang 50 sur 1000 : percentile 5
    assert s["borne_superieure_95"] == pytest.approx(valeurs[949])
    assert s["bilaterale_95"] == pytest.approx([valeurs[24], valeurs[974]])


def test_strates_de_langue_conservees():
    """§ 7.3 : rééchantillonnage dans chaque strate. fr tout juste, en tout faux, un couple par texte : chaque réplique
    stratifiée a la même précision globale (un tirage non stratifié la ferait varier)."""
    textes = [texte(i, lg) for lg in ("fr", "en") for i in range(5)]
    couples = [couple(i, "25F1", JUSTE if lg == "fr" else FAUX, langue=lg) for lg in ("fr", "en") for i in range(5)]
    g = ligne(estimation_pool.intervalles(couples, textes, repliques=300), langue="globale")
    assert g["stricte"]["estimation"] == 0.5 and g["stricte"]["degenere"] is True


@pytest.mark.parametrize("borne,taille,b,a", [
    (0.92, 200, True, False), (0.9199, 500, False, False), (0.95, 200, True, True), (0.9499, 200, True, False),
    (0.99, 199.9, False, False), (None, 500, False, False), (0.99, None, False, False)])
def test_seuils_des_niveaux(borne, taille, b, a):
    """§ 7.2 (R1 : B >= 0,92 ; A >= 0,95) et § 7.3 (taille effective inférieure à 200 : pas de qualification)."""
    r = estimation_pool.niveaux(borne, taille)
    assert (r["niveau_B"], r["niveau_A"]) == (b, a)
    assert (r["raison_niveau_B"] is None) == b and (r["raison_niveau_A"] is None) == a


def test_niveaux_de_bout_en_bout():
    """300 codes indépendants : 6 erreurs passent B et A ; 15 erreurs (0,95) passent B seul (repère Clopper-Pearson
    0,925) ; 45 erreurs ni l'un ni l'autre ; 2 erreurs sur 100 codes : borne suffisante mais taille effective trop
    petite."""
    for n, erreurs, attendu in ((300, 6, (True, True)), (300, 15, (True, False)), (300, 45, (False, False)),
                                (100, 2, (False, False))):
        couples, textes = independants(n, erreurs)
        x = ligne(estimation_pool.intervalles(couples, textes))
        assert (x["niveau_B"], x["niveau_A"]) == attendu, (n, erreurs, x["stricte"])
    assert x["stricte"]["borne_inferieure_95"] >= 0.95 and x["raison_niveau_A"].startswith("taille effective")


def test_borne_sur_la_precision_stricte():
    """§ 7.2, R1 : `trop_generale` compté faux. 300 codes dont 60 trop généraux : large 1,0, stricte 0,8."""
    textes = [texte(i) for i in range(300)]
    couples = [couple(i, "25F1", GENERAL if i < 60 else JUSTE) for i in range(300)]
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    assert x["large"]["estimation"] == 1.0 and x["stricte"]["estimation"] == 0.8 and x["niveau_B"] is False


def test_bootstrap_degenere_ni_borne_ni_niveau():
    """§ 4.3 : aucun intervalle de largeur nulle. Toutes les réponses justes : les répliques valent toutes 1, pas de
    borne ni de taille effective, le repère Clopper-Pearson reste."""
    couples, textes = independants(250, 0)
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    assert s["degenere"] is True and s["estimation"] == 1.0
    assert [s[k] for k in ("borne_inferieure_95", "borne_superieure_95", "bilaterale_95", "effet_de_plan",
                           "taille_effective")] == [None] * 5
    assert s["clopper_pearson"]["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 250))
    assert x["niveau_B"] is False and "non calculable" in x["raison_niveau_B"]


def test_repliques_sans_code_comptees():
    """Une famille présente dans 2 textes sur 10 : certaines répliques n'en tirent aucun ; elles sont comptées."""
    textes = [texte(i) for i in range(10)]
    couples = [couple(0, "25F1", JUSTE), couple(1, "25F1", FAUX)]
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=1000))["stricte"]
    # probabilité qu'une réplique n'en tire aucun : 0,8 ** 10, soit environ 107 sur 1000
    assert 50 < s["repliques_sans_code"] < 170


def test_familles_systemes_vue_et_seuils():
    """Familles N3 par défaut (§ 6.1), préfixes demandés, couples sans famille comptés, vue O-c, seuils de rang."""
    textes = [texte(1), texte(2)]
    couples = [couple(1, "25F23(LION)", JUSTE, systeme="O", o_c=True, rang=1),
               couple(1, "25F3", FAUX, systeme="O", rang=12), couple(2, "41A1", FAUX), couple(2, "25", JUSTE)]
    res = estimation_pool.intervalles(couples, textes, seuils=[10], repliques=100)
    assert sorted({x["famille"] for x in res["lignes"]}) == ["25F", "41A"]
    assert res["couples_sans_famille_N3"] == 1 and res["methode"]["familles"] == "N3"
    assert ligne(res, systeme="O")["couples"] == 2 and ligne(res, systeme="O", seuil=10)["couples"] == 1
    assert ligne(res, systeme="O-c")["couples"] == 1 and ligne(res, systeme="O-c")["stricte"]["estimation"] == 1.0
    res = estimation_pool.intervalles(couples, textes, familles=["25F23", "73D", "73D"], repliques=100)
    assert res["couples_sans_famille_N3"] is None and res["methode"]["familles"] == ["25F23", "73D"]
    assert ligne(res, "25F23", "O")["couples"] == 1
    vide = ligne(res, "73D", "O")
    assert vide["couples"] == 0 and vide["stricte"]["estimation"] is None and vide["niveau_B"] is False
    assert vide["stricte"]["clopper_pearson"]["borne_inferieure_95"] is None
    with pytest.raises(pool.Erreur, match="vide"):
        estimation_pool.intervalles(couples, textes, familles=[""])


def test_entrees_incoherentes_refusees():
    couples, textes = independants(3, 1)
    with pytest.raises(pool.Erreur, match="absent des textes"):
        estimation_pool.intervalles(couples, textes[:2], repliques=10)
    with pytest.raises(pool.Erreur, match="double"):
        estimation_pool.intervalles(couples, textes + textes[:1], repliques=10)
    with pytest.raises(pool.Erreur, match="fiche"):
        estimation_pool.intervalles(couples, [{"langue": "fr"}], repliques=10)


def test_ligne_de_commande_champs_ajoutes(tmp_path):
    """La sortie gagne la clé « intervalles » ; les autres clés et les lignes ne changent pas."""
    textes = [texte(1), texte(2)]
    lignes_pool = [dict(texte(i), notation="25F%d" % i, rangs={"L0": 1}, rangs_u_k={}, o_c=False,
                        probabilite_fraction="1", reemploi=False, jugement=None, id="i%d" % i) for i in (1, 2)]
    (tmp_path / "pool.jsonl").write_text("".join(json.dumps(o) + "\n" for o in lignes_pool), encoding="utf-8")
    (tmp_path / "rapport_pool.json").write_text(json.dumps({"textes_retenus": textes, "ensemble_commun": {"fr": 4}}),
                                                encoding="utf-8")
    (tmp_path / "j.jsonl").write_text('{"id": "i1", "reponse": "juste", "specificite": "adequate"}\n'
                                      '{"id": "i2", "reponse": "fausse"}\n', encoding="utf-8")
    sortie = tmp_path / "res.json"
    subprocess.run([sys.executable, estimation_pool.__file__, "--dossier", str(tmp_path), "--jugements",
                    str(tmp_path / "j.jsonl"), "--sortie", str(sortie), "--famille", "25F", "--famille", "25F1",
                    "--repliques", "200", "--graine", "7"], check=True, capture_output=True)
    res = json.loads(sortie.read_text(encoding="utf-8"))
    assert set(res) == {"univers", "rapport_principal", "ensemble_commun", "lignes", "empreintes", "intervalles"}
    couples = estimation_pool.joindre(lignes_pool, pool.lire_jugements([str(tmp_path / "j.jsonl")]))
    assert res["lignes"] == estimation_pool.estimer(couples, textes, ensemble_commun={"fr": 4})
    i = res["intervalles"]
    assert (i["methode"]["repliques"], i["methode"]["graine"], i["methode"]["familles"]) == (200, 7, ["25F", "25F1"])
    assert ligne(i)["stricte"]["estimation"] == 0.5 and ligne(i, "25F1")["stricte"]["estimation"] == 1.0
    assert estimation_pool.main(["--dossier", str(tmp_path), "--jugements", str(tmp_path / "j.jsonl"), "--sortie",
                                 str(sortie), "--repliques", "1"]) == 1
