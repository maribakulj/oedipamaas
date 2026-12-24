"""Conformité du statut des niveaux, d'après BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.3 : « Une décision de qualification
n'est donc prise que sur un échantillon à probabilités égales ; ailleurs, les niveaux sont émis avec le statut
« indicatif ». Sans déclaration du plan, tous les niveaux sont indicatifs [...]. La déclaration nomme la vue tirée ; les
autres vues restent indicatives sur cet échantillon. » Le statut vient du plan DÉCLARÉ : les pi des codes tirés ne
suffisent pas à établir que l'échantillon est à probabilités égales (revue de la PR 104, § 5 : un tirage sans aucun code
lourd a tous ses pi égaux). Tests écrits indépendamment de l'implémentation, sur données factices, par l'interface
publique (`joindre` puis `intervalles`, et la ligne de commande).

Interface attendue : `intervalles(..., plan_probabilites_egales=None)`, None ou la vue tirée, « SYSTEME » (lignes de
seuil null) ou « SYSTEME@SEUIL » (seuil entier des lignes) ; option `--plan-probabilites-egales VUE` ;
`methode.plan_probabilites_egales` (la chaîne déclarée ou null). Un booléen, ou une vue qu'aucune ligne ne porte :
`estimation_pool.Erreur`. Par cellule : `probabilites_egales` (null sans code décidé, sinon vrai si et seulement si tous
les pi des codes décidés sont égaux ; décidé : hors `indecidable`) ; `statut_niveaux` (null sans code décidé et sur la
ligne `globale` ; « decisionnel » si et seulement si la ligne est de la vue déclarée, même système et même seuil, et les
pi égaux ; « indicatif » sinon) ; `niveau_A` et `niveau_B` émis d'après la seule borne ; 0 < pi <= 1, sinon
`estimation_pool.Erreur`.

Sous une déclaration de vue V (§ 7.3 ; revue de la PR 105, R6, option (a)) : TOUT code du pool (toutes familles, y
compris hors des familles demandées, toutes langues, indécidables compris) appartient à V (système de V dans ses rangs
de l'univers choisi, rang <= seuil ; O-c : `o_c` vrai et O présent), sinon `Erreur` « code hors de la vue déclarée » ;
pi différents parmi les codes tirés d'une cellule (indécidables compris : le tirage précède le jugement) : `Erreur`
« contredit ». Les cellules contrôlées sont la réunion (revue de la PR 106, B1) : (1) de chaque famille DEMANDÉE en
sortie (préfixe, à tout niveau : 2, 25, 31, 25F ; sans demande, les familles N3 du pool) × langue, et (2) de chaque
famille N3 du pool × langue, sortie ou non ; un code sans famille N3 est contrôlé par (1) dès qu'une famille demandée le
contient. D'une langue à l'autre, et entre familles qu'aucune famille demandée ne réunit, des pi différents sont admis.
Un pool qui mêle des codes hors de V n'est donc pas déclarable V. L'option de la ligne de commande
donnée deux fois est refusée (R5).

Propriétés générales : graine fixe 20261223 ; la variable d'environnement `CONFORMITE_GRAINE` ajoute une graine,
reproductible."""
import json
import math
import os
import random
import re
import subprocess
import sys
from fractions import Fraction

import pytest

import estimation_pool
from test_conformite_borne import attendu      # recalcul indépendant de la borne du § 7.3

JUSTE, GENERAL, FAUX, INDECIDABLE = (("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None),
                                     ("indecidable", None))
GRAINE_FIXE = 20261223
GRAINES = sorted({GRAINE_FIXE, int(os.environ.get("CONFORMITE_GRAINE", str(GRAINE_FIXE)))})
CHAMPS = ("probabilites_egales", "statut_niveaux", "niveau_A", "niveau_B")
OMIS = object()


def code(fiche, verdict=JUSTE, pi=1, famille="25F", langue="fr", rang=1, ecriture=None, vues=None, o_c=False,
         u_k=None):
    """Un code du pool. `ecriture` : valeur brute de `probabilite_fraction` (sinon la fraction de `pi`). `vues` :
    {système: rang} (défaut : L0 au rang `rang`). `u_k` : les rangs dans l'univers U-K (défaut : aucun)."""
    return {"fiche": fiche, "verdict": verdict, "pi": pi, "famille": famille, "langue": langue, "rang": rang,
            "ecriture": str(Fraction(pi)) if ecriture is None else ecriture,
            "vues": {"L0": rang} if vues is None else vues, "o_c": o_c, "u_k": {} if u_k is None else u_k}


def entrees(codes):
    """Les textes, les lignes de pool.jsonl et les verdicts par identifiant."""
    textes = [{"langue": l, "fiche": f, "type_de_texte": "positif"}
              for l, f in sorted({(c["langue"], c["fiche"]) for c in codes})]
    pool, jugements = [], {}
    for i, c in enumerate(codes):
        pool.append({"langue": c["langue"], "fiche": c["fiche"], "type_de_texte": "positif",
                     "notation": "%s%d" % (c["famille"], i), "rangs": c["vues"], "rangs_u_k": c["u_k"],
                     "o_c": c["o_c"], "reemploi": False, "jugement": None, "id": "i%d" % i,
                     "probabilite_fraction": c["ecriture"]})
        jugements["i%d" % i] = c["verdict"]
    return textes, pool, jugements


def calculer(codes, familles=("25F",), seuils=None, plan=OMIS, univers="u_tout"):
    """Le résultat d'`intervalles`. `plan` : la vue déclarée ; OMIS : l'option n'est pas passée."""
    textes, pool, jugements = entrees(codes)
    options = {} if plan is OMIS else {"plan_probabilites_egales": plan}
    return estimation_pool.intervalles(estimation_pool.joindre(pool, jugements), textes, univers=univers,
                                       familles=None if familles is None else list(familles), seuils=seuils, repliques=2, graine=GRAINE_FIXE,
                                       **options)


def indexer(lignes):
    return {(x["famille"], x["systeme"], x["langue"], x["seuil"]): x for x in lignes}


def mesurer(codes, **options):
    """Toutes les lignes, indexées par (famille, système, langue, seuil)."""
    return indexer(calculer(codes, **options)["lignes"])


def cellule(codes, famille="25F", langue="fr", seuil=None, systeme="L0", **options):
    return mesurer(codes, **options)[(famille, systeme, langue, seuil)]


def statut(x):
    return x["probabilites_egales"], x["statut_niveaux"]


DECISIONNEL = (True, "decisionnel")                  # plan déclaré, pi égaux
NON_DECLARE = (True, "indicatif")                    # pi égaux, plan non déclaré
INEGAUX = (False, "indicatif")                       # pi inégaux, plan non déclaré


def refuse(codes, vue="L0", **options):
    """La vue `vue` déclarée est contredite par les pi : `Erreur` du module, et pour cette cause. Témoin : sans
    déclaration, les mêmes codes sont acceptés."""
    mesurer(codes, **options)
    with pytest.raises(estimation_pool.Erreur, match="contredit") as e:
        mesurer(codes, plan=vue, **options)
    assert re.search(r"vue %s," % re.escape(vue), str(e.value)), str(e.value)


def hors_vue(codes, vue, **options):
    """Au moins un code du pool n'appartient pas à la vue `vue` déclarée : `Erreur` du module, et pour cette cause.
    Témoin : sans déclaration, les mêmes codes sont acceptés."""
    mesurer(codes, **options)
    with pytest.raises(estimation_pool.Erreur, match="code hors de la vue déclarée"):
        mesurer(codes, plan=vue, **options)


def decisionnelles(lignes):
    return {c for c, x in lignes.items() if x["statut_niveaux"] == "decisionnel"}


def deux_cents(pi_1=1, pi_2=1):
    """200 textes d'un code, tous justes : 100 à `pi_1`, 100 à `pi_2`."""
    return [code(i, pi=pi_1 if i < 100 else pi_2) for i in range(200)]


# ------------------------------------------------------------------ cas 1 : probabilités inégales, niveaux indicatifs
def test_probabilites_inegales_niveaux_indicatifs_et_toujours_emis():
    """Poids 1 et 2 : somme W = 300, somme W² = 500, d = 200 x 500 / 90000 = 10/9, n' = 180, sans erreur : borne
    0,05^(1/180) = 0,983 >= 0,95. Le niveau A reste émis vrai ; il est étiqueté indicatif."""
    x = cellule(deux_cents(1, Fraction(1, 2)))
    assert statut(x) == INEGAUX
    assert x["stricte"]["taille_effective"] == pytest.approx(180, abs=1e-9)
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 180), abs=1e-9)
    assert x["niveau_A"] is True and x["niveau_B"] is True


def test_plan_declare_et_probabilites_inegales_refuses():
    """Négatif : la déclaration est contredite par les pi ; pas de repli sur « indicatif »."""
    refuse(deux_cents(1, Fraction(1, 2)))


# ------------------------------------------------------------------ cas 2 : pi égaux, le statut suit la déclaration
@pytest.mark.parametrize("pi", [1, Fraction(1, 5), Fraction(1, 10 ** 6)])
def test_probabilites_egales_plan_declare_decisionnel(pi):
    """L'égalité compte, non la valeur commune (pi = 1 n'est pas exigé)."""
    x = cellule(deux_cents(pi, pi), plan="L0")
    assert statut(x) == DECISIONNEL
    assert x["niveau_A"] is True and x["niveau_B"] is True


@pytest.mark.parametrize("plan", [OMIS, None], ids=["defaut", "aucune"])
@pytest.mark.parametrize("pi", [1, Fraction(1, 5), Fraction(1, 10 ** 6)])
def test_probabilites_egales_sans_declaration_indicatif(pi, plan):
    """Négatif : des pi égaux ne suffisent pas, même pi = 1 ; les niveaux restent émis."""
    x = cellule(deux_cents(pi, pi), plan=plan)
    assert statut(x) == NON_DECLARE
    assert x["niveau_A"] is True and x["niveau_B"] is True


def test_decisionnel_sans_niveau():
    """Le statut ne dit rien du résultat ; 10 erreurs sur 200, plan déclaré : décisionnel, aucun niveau."""
    x = cellule([code(i, FAUX if i < 10 else JUSTE, Fraction(1, 5)) for i in range(200)], plan="L0")
    assert statut(x) == DECISIONNEL
    assert x["niveau_A"] is False and x["niveau_B"] is False


@pytest.mark.parametrize("verdict", [JUSTE, GENERAL, FAUX], ids=["juste", "trop_generale", "fausse"])
@pytest.mark.parametrize("pi", [Fraction(1, 2), Fraction(999999999999, 10 ** 12)], ids=["moitie", "presque_un"])
def test_un_seul_code_decide_different_suffit(verdict, pi):
    """Cas limite : 199 codes à pi = 1 et un seul code décidé (juste, trop général ou faux) d'une autre probabilité,
    même très proche : indicatif sans déclaration, refusé avec. L'égalité est exacte, sans tolérance."""
    codes = [code(i) for i in range(199)] + [code(199, verdict, pi)]
    assert statut(cellule(codes)) == INEGAUX
    refuse(codes)


def test_ecritures_differentes_d_une_meme_probabilite():
    """Cas limite : « 1/2 », « 2/4 » et « 0.5 » sont la même probabilité."""
    x = cellule([code(i, ecriture=("1/2", "2/4", "0.5")[i % 3]) for i in range(60)], plan="L0")
    assert statut(x) == DECISIONNEL


@pytest.mark.parametrize("verdict", [JUSTE, GENERAL, FAUX], ids=["juste", "trop_generale", "fausse"])
def test_un_seul_code_decide(verdict):
    codes = [code(0, verdict, Fraction(1, 7))]
    assert statut(cellule(codes, plan="L0")) == DECISIONNEL
    assert statut(cellule(codes)) == NON_DECLARE


def test_plusieurs_codes_par_texte():
    """À probabilités égales et d > 1 : décisionnel (le champ porte sur les pi, non sur les poids des textes W_t) ;
    négatif : deux pi différents dans des textes de même W_t : indicatif, refusé si le plan est déclaré."""
    assert statut(cellule([code(i // 10, pi=Fraction(1, 5)) for i in range(40)], plan="L0")) == DECISIONNEL
    # W_t = 4 pour chaque texte : quatre codes à pi = 1, ou deux codes à pi = 1/2
    egaux_en_w = [code(0) for _ in range(4)] + [code(1, pi=Fraction(1, 2)) for _ in range(2)]
    x = cellule(egaux_en_w)
    assert x["stricte"]["effet_de_plan"] == pytest.approx(3.0)      # d = 6 x (16 + 16) / 64
    assert statut(x) == INEGAUX
    refuse(egaux_en_w)


# ------------------------------------------------------------------ cas 3 : indécidables, statut et contrôle du plan
def avec_indecidables(verdict):
    """200 codes justes à pi = 1/5, et trois codes d'autres probabilités de verdict `verdict` (dont un texte neuf)."""
    return ([code(i, pi=Fraction(1, 5)) for i in range(200)]
            + [code(0, verdict, 1), code(1, verdict, Fraction(1, 1000)), code(500, verdict, Fraction(1, 100))])


def test_indecidables_sans_declaration_ne_comptent_pas_dans_le_statut():
    """Sans déclaration : pas d'erreur, `probabilites_egales` et statut d'après les seuls codes décidés."""
    x = cellule(avec_indecidables(INDECIDABLE))
    assert statut(x) == NON_DECLARE
    assert (x["couples"], x["indecidables"]) == (200, 3)
    assert x["niveau_A"] is True


def test_plan_declare_indecidables_de_meme_probabilite():
    """Positif : des indécidables au pi de la cellule ne gênent pas."""
    x = cellule([code(i, pi=Fraction(1, 5)) for i in range(200)]
                + [code(i, INDECIDABLE, Fraction(1, 5)) for i in (0, 1, 500)], plan="L0")
    assert statut(x) == DECISIONNEL
    assert (x["couples"], x["indecidables"]) == (200, 3)
    assert x["niveau_A"] is True


def test_plan_declare_indecidables_de_probabilites_differentes_refuses():
    """Négatif : le tirage précède le jugement, les indécidables contredisent la déclaration."""
    refuse(avec_indecidables(INDECIDABLE))


def test_plan_declare_un_seul_indecidable_different_suffit():
    """Cas limite : un seul indécidable, de pi très proche."""
    refuse([code(i) for i in range(199)] + [code(199, INDECIDABLE, Fraction(999999999999, 10 ** 12))])


def test_les_memes_codes_decides_comptent():
    """Négatif du statut sans déclaration : jugés justes, les trois mêmes codes rendent les pi inégaux."""
    assert statut(cellule(avec_indecidables(JUSTE))) == INEGAUX
    refuse(avec_indecidables(JUSTE))


# ------------------------------------------------------------------ cas 4 : aucun code décidé, les deux champs null
def tout_indecidable(*probas):
    return [code(i, INDECIDABLE, probas[i % len(probas)]) for i in range(30)]


@pytest.mark.parametrize("plan, probas", [(None, (1, Fraction(1, 2), Fraction(1, 3))),
                                          (None, (Fraction(1, 2),)), ("L0", (Fraction(1, 2),))],
                         ids=["non_declare_inegaux", "non_declare_egaux", "declare_egaux"])
def test_cellule_tout_indecidable(plan, probas):
    x = cellule(tout_indecidable(*probas), plan=plan)
    assert "probabilites_egales" in x and "statut_niveaux" in x
    assert statut(x) == (None, None)
    assert x["niveau_A"] is False and x["niveau_B"] is False


def test_plan_declare_cellule_tout_indecidable_inegale_refusee():
    """Négatif : sans aucun code décidé, des pi différents contredisent quand même la déclaration."""
    refuse(tout_indecidable(1, Fraction(1, 2), Fraction(1, 3)))


@pytest.mark.parametrize("plan", [None, "L0"], ids=["non_declare", "declare"])
def test_cellule_sans_aucun_code(plan):
    """Famille sans code, système sans code (vue O-c vide) et seuil sous tous les rangs, ligne globale comprise."""
    lignes = mesurer([code(i, rang=3) for i in range(20)], familles=("25F", "11H"), seuils=[1], plan=plan)
    for cle in (("11H", "L0", "fr", None), ("25F", "O-c", "fr", None), ("25F", "L0", "fr", 1),
                ("25F", "L0", "globale", 1)):
        assert lignes[cle]["couples"] == 0, cle
        assert "probabilites_egales" in lignes[cle] and "statut_niveaux" in lignes[cle], cle
        assert statut(lignes[cle]) == (None, None), cle


def un_decide_parmi_des_indecidables(pi_indecidables):
    return [code(i, INDECIDABLE, pi_indecidables) for i in range(30)] + [code(30, FAUX, 1)]


@pytest.mark.parametrize("plan, pi, voulu", [(None, Fraction(1, 2), NON_DECLARE), ("L0", 1, DECISIONNEL)],
                         ids=["non_declare", "declare"])
def test_un_code_decide_parmi_des_indecidables(plan, pi, voulu):
    """Cas limite opposé : un seul code décidé suffit à donner un statut."""
    assert statut(cellule(un_decide_parmi_des_indecidables(pi), plan=plan)) == voulu


def test_plan_declare_un_code_decide_parmi_des_indecidables_differents_refuse():
    refuse(un_decide_parmi_des_indecidables(Fraction(1, 2)))


# ------------------------------------------------------------------ le statut est propre à chaque cellule
def par_seuil_famille_et_langue():
    """25F français : rang 1 à pi = 1, rang 2 à pi = 1/2 ; 11H français et 25F anglais à pi = 1/3."""
    return ([code(i) for i in range(50)] + [code(i, pi=Fraction(1, 2), rang=2) for i in range(50)]
            + [code(i, famille="11H", pi=Fraction(1, 3)) for i in range(20)]
            + [code(i, langue="en", pi=Fraction(1, 3)) for i in range(20)])


def test_statut_par_seuil_famille_et_langue():
    lignes = mesurer(par_seuil_famille_et_langue(), familles=("25F", "11H"), seuils=[1])
    assert statut(lignes[("25F", "L0", "fr", 1)]) == NON_DECLARE
    assert statut(lignes[("25F", "L0", "fr", None)]) == INEGAUX
    assert statut(lignes[("11H", "L0", "fr", None)]) == NON_DECLARE
    assert statut(lignes[("25F", "L0", "en", None)]) == NON_DECLARE
    assert all(k in x for x in lignes.values() for k in CHAMPS)


def test_plan_declare_une_seule_cellule_inegale_suffit():
    """Négatif : le seuil 1 est homogène, la cellule sans seuil ne l'est pas : tout le calcul est refusé."""
    refuse(par_seuil_famille_et_langue(), familles=("25F", "11H"), seuils=[1])


def test_plan_declare_probabilites_differentes_entre_familles():
    """Cas limite : l'égalité est requise dans chaque cellule, deux familles peuvent avoir des pi différents."""
    lignes = mesurer([code(i) for i in range(20)] + [code(i, famille="11H", pi=Fraction(1, 3)) for i in range(20)],
                     familles=("25F", "11H"), plan="L0")
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("11H", "L0", "fr", None)]) == DECISIONNEL


def test_plan_declare_probabilites_differentes_entre_langues():
    """Cas limite : les pi ne diffèrent qu'entre langues (cellules distinctes), indécidables compris : admis ; la
    ligne `globale`, de pi inégaux, reste sans statut."""
    lignes = mesurer([code(i) for i in range(30)] + [code(30, INDECIDABLE)]
                     + [code(i, langue="en", pi=Fraction(1, 3)) for i in range(30)]
                     + [code(30, INDECIDABLE, Fraction(1, 3), langue="en")], plan="L0")
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "L0", "en", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "L0", "globale", None)]) == (False, None)


@pytest.mark.parametrize("plan", [None, "L0"], ids=["non_declare", "declare"])
def test_ligne_globale_sans_statut(plan):
    """Même à probabilités égales et plan déclaré, la réunion des langues ne porte aucune décision."""
    lignes = mesurer([code(i) for i in range(30)] + [code(i, langue="en") for i in range(30)], plan=plan)
    x = lignes[("25F", "L0", "globale", None)]
    assert "statut_niveaux" in x
    assert statut(x) == (True, None)


def test_ligne_globale_de_probabilites_inegales_sans_statut():
    """Chaque langue est à probabilités égales, leur réunion non (plan non déclaré)."""
    lignes = mesurer([code(i) for i in range(30)] + [code(i, langue="en", pi=Fraction(1, 2)) for i in range(30)])
    assert statut(lignes[("25F", "L0", "fr", None)]) == NON_DECLARE
    assert statut(lignes[("25F", "L0", "en", None)]) == NON_DECLARE
    assert statut(lignes[("25F", "L0", "globale", None)]) == (False, None)


# ------------------------------------------------------------------ la déclaration est inscrite et passe par la CLI
@pytest.mark.parametrize("plan, inscrit", [(OMIS, None), (None, None), ("L0", "L0"), ("L0@1", "L0@1"), ("L1a", "L1a")],
                         ids=["defaut", "aucune", "L0", "L0_seuil_1", "L1a"])
def test_methode_inscrit_la_declaration(plan, inscrit):
    """Les codes appartiennent à L0 et à L1a : chacune de ces vues est déclarable."""
    methode = calculer([code(i, vues={"L0": 1, "L1a": 1}) for i in range(5)], seuils=[1], plan=plan)["methode"]
    assert methode["plan_probabilites_egales"] == inscrit


def lancer(dossier, codes, *options, familles=("25F",)):
    textes, pool, jugements = entrees(codes)
    (dossier / "pool.jsonl").write_text("".join(json.dumps(o) + "\n" for o in pool), encoding="utf-8")
    (dossier / "rapport_pool.json").write_text(json.dumps({"textes_retenus": textes, "ensemble_commun": {"fr": len(textes)}}),
                                               encoding="utf-8")
    (dossier / "j.jsonl").write_text("".join(
        json.dumps({"id": i, "reponse": r, **({"specificite": s} if s else {})}) + "\n"
        for i, (r, s) in jugements.items()), encoding="utf-8")
    sortie = dossier / "res.json"
    fin = subprocess.run([sys.executable, estimation_pool.__file__, "--dossier", str(dossier), "--jugements",
                          str(dossier / "j.jsonl"), "--sortie", str(sortie),
                          *[a for f in familles for a in ("--famille", f)], "--repliques", "2", *options], capture_output=True, text=True)
    return fin, sortie


@pytest.mark.parametrize("options, inscrit, voulu, au_seuil", [
    ((), None, NON_DECLARE, NON_DECLARE),
    (("--plan-probabilites-egales", "L0"), "L0", DECISIONNEL, NON_DECLARE),
    (("--plan-probabilites-egales", "L0@1"), "L0@1", NON_DECLARE, DECISIONNEL),
], ids=["sans_option", "L0", "L0_seuil_1"])
def test_ligne_de_commande(tmp_path, options, inscrit, voulu, au_seuil):
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)], "--seuils", "1", *options)
    assert fin.returncode == 0, fin.stderr
    res = json.loads(sortie.read_text(encoding="utf-8"))["intervalles"]
    assert res["methode"]["plan_probabilites_egales"] == inscrit
    lignes = indexer(res["lignes"])
    assert statut(lignes[("25F", "L0", "fr", None)]) == voulu
    assert statut(lignes[("25F", "L0", "fr", 1)]) == au_seuil
    assert lignes[("25F", "L0", "globale", None)]["statut_niveaux"] is None


def test_ligne_de_commande_declaration_contredite(tmp_path):
    """Cas limite : un seul code d'une autre probabilité ; erreur du module, aucune sortie écrite."""
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)] + [code(5, pi=Fraction(1, 2))],
                         "--plan-probabilites-egales", "L0")
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ") and "contredit" in fin.stderr, fin.stderr
    assert not sortie.exists()


@pytest.mark.parametrize("vue", ["L9", "L0@7", "True"])
def test_ligne_de_commande_vue_inconnue(tmp_path, vue):
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)], "--plan-probabilites-egales", vue)
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ") and "vue inconnue" in fin.stderr, fin.stderr
    assert not sortie.exists()


def test_ligne_de_commande_option_sans_vue(tmp_path):
    """Cas limite : l'ancienne forme, sans valeur, n'est plus une déclaration."""
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)], "--plan-probabilites-egales")
    assert fin.returncode != 0
    assert "--plan-probabilites-egales" in fin.stderr, fin.stderr
    assert not sortie.exists()


@pytest.mark.parametrize("options", [
    ("--plan-probabilites-egales", "L0", "--plan-probabilites-egales", "L1a"),
    ("--plan-probabilites-egales", "L1a", "--plan-probabilites-egales", "L0"),
    ("--plan-probabilites-egales", "L0", "--plan-probabilites-egales", "L0"),
    ("--plan-probabilites-egales=L0", "--seuils", "1", "--plan-probabilites-egales=L0@1"),
], ids=["L0_puis_L1a", "L1a_puis_L0", "deux_fois_la_meme", "forme_egal_separees"])
def test_ligne_de_commande_option_repetee_refusee(tmp_path, options):
    """R5 : chaque vue serait seule déclarable (tous les codes sont dans L0 et L1a) ; répétée, même à l'identique,
    l'option est refusée et rien n'est écrit."""
    fin, sortie = lancer(tmp_path, [code(i, vues={"L0": 1, "L1a": 1}) for i in range(5)], *options)
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ") and "--plan-probabilites-egales répétée" in fin.stderr, fin.stderr
    assert not sortie.exists()


@pytest.mark.parametrize("vue", ["L0", "L1a"])
def test_ligne_de_commande_option_unique_temoin(tmp_path, vue):
    """Positif : les mêmes codes, l'option donnée une fois."""
    fin, sortie = lancer(tmp_path, [code(i, vues={"L0": 1, "L1a": 1}) for i in range(5)],
                         "--plan-probabilites-egales", vue)
    assert fin.returncode == 0, fin.stderr
    res = json.loads(sortie.read_text(encoding="utf-8"))["intervalles"]
    assert res["methode"]["plan_probabilites_egales"] == vue
    assert decisionnelles(indexer(res["lignes"])) == {("25F", vue, "fr", None)}


def test_ligne_de_commande_code_hors_vue_d_une_famille_non_demandee(tmp_path):
    """La ligne de commande ne demande que 25F ; un code 11H hors de L0 fait refuser la déclaration L0."""
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)] + [code(5, famille="11H", vues={"L1a": 1})],
                         "--plan-probabilites-egales", "L0")
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ") and "code hors de la vue déclarée" in fin.stderr, fin.stderr
    assert not sortie.exists()


# ------------------------------------------------------------------ la déclaration nomme une vue
@pytest.mark.parametrize("valeur", [True, False, 0, 1], ids=repr)
def test_declaration_booleenne_ou_non_textuelle_refusee(valeur):
    with pytest.raises(estimation_pool.Erreur, match="nommer la vue"):
        mesurer([code(i) for i in range(5)], plan=valeur)


@pytest.mark.parametrize("vue", ["L9", "l0", " L0", "", "globale", "25F", "L0@7", "L0@", "@1", "L0@1.0", "O-c@1",
                                 "L0@None"], ids=repr)
def test_vue_inconnue_refusee(vue):
    """Négatif : aucune ligne ne porte cette vue ; pas de repli sur « indicatif »."""
    with pytest.raises(estimation_pool.Erreur, match="vue inconnue"):
        mesurer([code(i) for i in range(5)], seuils=[1], plan=vue)


def test_vue_a_seuil_sans_seuils_demandes_refusee():
    """Cas limite : « L0@1 » n'est une vue que si une ligne de seuil 1 existe."""
    codes = [code(i) for i in range(5)]
    assert statut(cellule(codes, seuil=1, seuils=[1], plan="L0@1")) == DECISIONNEL
    with pytest.raises(estimation_pool.Erreur, match="vue inconnue"):
        mesurer(codes, plan="L0@1")


@pytest.mark.parametrize("vue", ["L0", "L1a", "H1", "O-c", "O"])
def test_vue_declaree_sans_code_refusee(vue):
    """Négatif : une vue connue mais qu'aucun code ne porte, sur un pool non vide : tous les codes sont hors d'elle."""
    hors_vue([code(i, vues={"L1b": 1}) for i in range(20)], vue)


def test_vue_de_tous_les_codes_admise():
    """Témoin positif du précédent : la vue des codes est déclarable, les autres lignes (vides) sans statut."""
    lignes = mesurer([code(i, vues={"L1b": 1}) for i in range(20)], plan="L1b")
    assert decisionnelles(lignes) == {("25F", "L1b", "fr", None)}
    assert statut(lignes[("25F", "L0", "fr", None)]) == (None, None)


def l0_et_l1a():
    """L1a inclus dans L0 : 200 codes de L0 à pi = 1, justes, dont 100 aussi dans L1a (contre-revue de la PR 104,
    c9 § 4)."""
    return [code(i, vues={"L0": 1, "L1a": 1} if i < 100 else {"L0": 1}) for i in range(200)]


def test_autre_vue_indicative_sur_l_echantillon_declare():
    """E2, option (a) : L1a ne voit que L0 ∩ L1a ; pi égaux et niveau B, mais indicatif. Toutes les autres lignes
    aussi ; les niveaux sont ceux d'avant la déclaration."""
    sans = mesurer(l0_et_l1a(), seuils=[1])
    lignes = mesurer(l0_et_l1a(), seuils=[1], plan="L0")
    x = lignes[("25F", "L1a", "fr", None)]
    assert statut(x) == NON_DECLARE and x["couples"] == 100 and x["niveau_B"] is True
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert decisionnelles(lignes) == {("25F", "L0", "fr", None)}
    assert all(lignes[c][k] == sans[c][k] for c in sans for k in ("probabilites_egales", "niveau_A", "niveau_B"))
    hors_vue(l0_et_l1a(), "L1a", seuils=[1])                     # 100 codes de L0 ne sont pas dans L1a


def test_autre_vue_indicative_cas_symetrique():
    """L0 inclus dans L1a, L1a déclarée : L1a seule est décisionnelle."""
    codes = [code(i, vues={"L0": 1, "L1a": 1} if i < 100 else {"L1a": 1}) for i in range(200)]
    lignes = mesurer(codes, plan="L1a")
    assert decisionnelles(lignes) == {("25F", "L1a", "fr", None)}
    assert statut(lignes[("25F", "L0", "fr", None)]) == NON_DECLARE
    hors_vue(codes, "L0")


def test_revue_105_contre_exemple_tire_sur_l0_declare_l1a():
    """R6 (r1.py) : tirage sur L0 à pi = 1/2 : 100 codes justes de L0 ∩ L1a, 100 codes faux de L0 seul. Sans
    déclaration, L1a (100 justes, borne 0,05^(1/100) = 0,970) atteint A, L0 (précision 0,5) n'atteint rien. Déclarer
    L1a est refusé ; déclarer L0 laisse L1a indicatif."""
    codes = [code(i, pi=Fraction(1, 2), vues={"L0": 1, "L1a": 1}) for i in range(100)]
    codes += [code(i, FAUX, Fraction(1, 2)) for i in range(100, 200)]
    x = cellule(codes, systeme="L1a")
    assert statut(x) == NON_DECLARE and x["niveau_A"] is True
    hors_vue(codes, "L1a")
    lignes = mesurer(codes, plan="L0")
    assert decisionnelles(lignes) == {("25F", "L0", "fr", None)}
    assert lignes[("25F", "L0", "fr", None)]["niveau_B"] is False
    assert statut(lignes[("25F", "L1a", "fr", None)]) == NON_DECLARE


@pytest.mark.parametrize("famille, langue, verdict", [
    ("25F", "fr", JUSTE), ("25F", "fr", INDECIDABLE), ("25F", "en", FAUX), ("11H", "fr", JUSTE),
    ("11H", "en", INDECIDABLE), ("31", "fr", JUSTE),
], ids=["meme_cellule", "indecidable", "autre_langue", "famille_non_demandee", "non_demandee_en_indecidable",
        "sans_famille_N3"])
def test_un_seul_code_hors_de_la_vue_suffit(famille, langue, verdict):
    """Cas limite : un seul code hors de L0, de même pi, où qu'il soit dans le pool (25F est seule demandée ; « 31 » :
    une notation sans famille N3)."""
    codes = [code(i) for i in range(20)]
    hors_vue(codes + [code(20, verdict, famille=famille, langue=langue, vues={"L1a": 1})], "L0")
    x = cellule(codes + [code(20, verdict, famille=famille, langue=langue)], plan="L0")   # témoin : le même, dans L0
    assert statut(x) == DECISIONNEL


def test_probabilites_differentes_dans_une_famille_non_demandee_refusees():
    """La cellule contrôlée est famille N3 × langue pour toutes les familles du pool, sorties ou non."""
    codes = [code(i) for i in range(20)]
    refuse(codes + [code(20, famille="11H"), code(21, INDECIDABLE, Fraction(1, 2), famille="11H")])
    x = cellule(codes + [code(i, pi=Fraction(1, 3), famille="11H") for i in (20, 21)], plan="L0")
    assert statut(x) == DECISIONNEL


def l1a_d_autres_probabilites():
    """Pool de deux vues : L0 à pi = 1 ; L1a y ajoute, à la même famille et langue, des codes hors de L0 à pi = 1/2 (et
    un indécidable)."""
    return (l0_et_l1a() + [code(i, pi=Fraction(1, 2), vues={"L1a": 1}) for i in range(200, 250)]
            + [code(250, INDECIDABLE, Fraction(1, 3), vues={"L1a": 1})])


@pytest.mark.parametrize("vue", ["L0", "L1a"])
def test_pool_qui_mele_deux_vues_non_declarable(vue):
    """Conséquence assumée : ni l'une ni l'autre vue n'est déclarable ; sans déclaration, les lignes sont émises."""
    hors_vue(l1a_d_autres_probabilites(), vue)
    lignes = mesurer(l1a_d_autres_probabilites())
    assert statut(lignes[("25F", "L0", "fr", None)]) == NON_DECLARE
    assert statut(lignes[("25F", "L1a", "fr", None)]) == INEGAUX


def test_la_vue_declaree_inegale_est_refusee():
    """Négatif : tous les codes sont dans L1a, à des pi différents ; L0, qui n'en a qu'une partie, à pi égaux."""
    codes = l0_et_l1a()[:100] + [code(i, pi=Fraction(1, 2), vues={"L1a": 1}) for i in range(100, 150)]
    assert statut(cellule(codes)) == NON_DECLARE
    refuse(codes, vue="L1a")
    hors_vue(codes, "L0")


def test_un_code_partage_de_probabilite_differente_contredit_les_deux_vues():
    """Cas limite : tous les codes sont dans L0 et L1a, un seul (indécidable) d'une autre probabilité."""
    codes = [code(i, vues={"L0": 1, "L1a": 1}) for i in range(100)]
    codes += [code(100, INDECIDABLE, Fraction(1, 2), vues={"L0": 1, "L1a": 1})]
    refuse(codes, vue="L0")
    refuse(codes, vue="L1a")


def trois_rangs(pi_rang_3=Fraction(1, 5), rang_maximal=3):
    """120 codes aux rangs 1 à `rang_maximal`, tous justes, à pi = 1/5 sauf le rang 3 si on le demande."""
    return [code(i, rang=1 + i % rang_maximal, pi=pi_rang_3 if i % rang_maximal == 2 else Fraction(1, 5))
            for i in range(120)]


@pytest.mark.parametrize("vue, seuil_declare, rang_maximal", [("L0", None, 3), ("L0@1", 1, 1), ("L0@2", 2, 2)])
def test_seule_la_ligne_du_seuil_declare_est_decisionnelle(vue, seuil_declare, rang_maximal):
    """Tous les codes sont dans la vue déclarée ; des lignes d'un autre seuil portent les mêmes codes."""
    lignes = mesurer(trois_rangs(rang_maximal=rang_maximal), seuils=[1, 2], plan=vue)
    assert decisionnelles(lignes) == {("25F", "L0", "fr", seuil_declare)}
    for seuil in (None, 1, 2):
        if seuil != seuil_declare:
            assert statut(lignes[("25F", "L0", "fr", seuil)]) == NON_DECLARE, seuil


@pytest.mark.parametrize("vue", ["L0@1", "L0@2"])
def test_codes_au_dela_du_seuil_declare_refuses(vue):
    hors_vue(trois_rangs(), vue, seuils=[1, 2])


@pytest.mark.parametrize("verdict", [JUSTE, INDECIDABLE], ids=["juste", "indecidable"])
def test_rang_au_bord_du_seuil_declare(verdict):
    """Cas limite : le rang égal au seuil est dans la vue ; un seul code au rang suivant n'y est pas."""
    codes = [code(i, rang=2) for i in range(20)]
    assert statut(cellule(codes, seuil=2, seuils=[2], plan="L0@2")) == DECISIONNEL
    hors_vue(codes + [code(20, verdict, rang=3)], "L0@2", seuils=[2])


def test_probabilites_differentes_au_dela_du_seuil_declare():
    """Seul le rang 3 a d'autres pi : « L0@2 » est refusée pour ses codes hors vue, « L0 » pour la contradiction."""
    codes = trois_rangs(Fraction(1, 7))
    hors_vue(codes, "L0@2", seuils=[1, 2])
    refuse(codes, vue="L0", seuils=[1, 2])


def test_vue_o_c_declaree():
    """La vue O-c et la liste O sont deux vues distinctes, même avec les mêmes codes."""
    codes = [code(i, vues={"O": 1}, o_c=True) for i in range(20)]
    lignes = mesurer(codes, plan="O-c")
    assert statut(lignes[("25F", "O-c", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "O", "fr", None)]) == NON_DECLARE
    lignes = mesurer(codes, plan="O")
    assert statut(lignes[("25F", "O", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "O-c", "fr", None)]) == NON_DECLARE


@pytest.mark.parametrize("vues, o_c", [({"O": 1}, False), ({"L0": 1}, False), ({"L0": 1}, True)],
                         ids=["o_sans_o_c", "hors_de_o", "o_c_sans_o"])
def test_code_hors_de_la_vue_o_c(vues, o_c):
    """O-c : `o_c` vrai ET O présent ; un seul code qui manque à l'une des deux conditions."""
    codes = [code(i, vues={"O": 1}, o_c=True) for i in range(20)]
    hors_vue(codes + [code(20, vues=vues, o_c=o_c)], "O-c")


def test_vue_o_declaree_code_hors_de_o_c_admis():
    """Cas limite : un code de O hors de O-c appartient à la liste O."""
    codes = [code(i, vues={"O": 1}, o_c=True) for i in range(20)] + [code(20, vues={"O": 1})]
    assert statut(cellule(codes, systeme="O", plan="O")) == DECISIONNEL


def test_appartenance_dans_l_univers_choisi():
    """Sous `u_k`, l'appartenance et le rang sont ceux de l'univers U-K : un code absent des rangs de U-K est hors de la
    vue (admis sous u_tout) ; un rang 2 devenu 1 dans U-K est dans « L0@1 » (refusé sous u_tout)."""
    dans = [code(i, u_k={"L0": 1}) for i in range(20)]
    absent = dans + [code(20)]
    assert statut(cellule(absent, plan="L0")) == DECISIONNEL
    hors_vue(absent, "L0", univers="u_k")
    renumerote = dans + [code(20, rang=2, u_k={"L0": 1})]
    assert statut(cellule(renumerote, seuil=1, seuils=[1], univers="u_k", plan="L0@1")) == DECISIONNEL
    hors_vue(renumerote, "L0@1", seuils=[1])


# ------------------------------------------------------------------ cas 5 : 0 < pi <= 1, sinon Erreur du module
HORS_DOMAINE = ["0", "2", "-1", "1000001/1000000", "-1/1000000", True, False]


@pytest.mark.parametrize("ecriture", HORS_DOMAINE, ids=repr)
@pytest.mark.parametrize("verdict", [JUSTE, FAUX, INDECIDABLE], ids=["juste", "fausse", "indecidable"])
def test_probabilite_hors_domaine(ecriture, verdict):
    """Un seul pi invalide parmi des valides, sur un code décidé ou non : `Erreur`, et non une autre exception ni un
    résultat. `True` n'est pas la probabilité 1."""
    codes = [code(i) for i in range(5)] + [code(5, verdict, ecriture=ecriture)]
    with pytest.raises(estimation_pool.Erreur, match="probabilité d'inclusion invalide"):
        mesurer(codes)


@pytest.mark.parametrize("ecriture", ["0", "2", "-1"])
def test_probabilite_hors_domaine_commune_a_tous_les_codes(ecriture):
    """Cas limite : des pi égaux et déclarés ne dispensent pas du domaine."""
    with pytest.raises(estimation_pool.Erreur, match="probabilité d'inclusion invalide"):
        mesurer([code(i, ecriture=ecriture) for i in range(5)], plan="L0")


@pytest.mark.parametrize("pi", [1, Fraction(999999, 10 ** 6), Fraction(1, 10 ** 12)])
def test_probabilite_aux_bords_du_domaine(pi):
    assert statut(cellule([code(i, pi=pi) for i in range(5)], plan="L0")) == DECISIONNEL


# ------------------------------------------------------------------ cas 6 : revue de la PR 104, § 5
def test_revue_104_tirage_sans_code_lourd():
    """Population : 200 codes de pi = 1 et 200 de pi = 1/200 (précision vraie 0,90, sous le seuil B). Tirage sans aucun
    code lourd (probabilité 0,367) : les 200 codes ont pi = 1 et la borne donne A. Sans déclaration, ce niveau est
    indicatif : c'est le cas que les seuls pi fermaient mal."""
    x = cellule([code(i) for i in range(200)])
    assert statut(x) == NON_DECLARE
    assert x["niveau_A"] is True


@pytest.mark.parametrize("verdict", [JUSTE, FAUX], ids=["lourd_juste", "lourd_faux"])
def test_revue_104_tirage_avec_un_code_lourd(verdict):
    """200 codes à pi = 1 justes et un code à pi = 1/200 : d = 201 x 40200 / 160000, n' = 3,98 ; indicatif, et la
    déclaration est refusée."""
    codes = [code(i) for i in range(200)] + [code(200, verdict, Fraction(1, 200))]
    x = cellule(codes)
    assert statut(x) == INEGAUX
    assert x["stricte"]["taille_effective"] == pytest.approx(160000 / 40200, abs=1e-9)
    assert x["niveau_A"] is False and x["niveau_B"] is False
    refuse(codes)


# ------------------------------------------------------------------ propriété générale, pools tirés dans une seule vue
SEUILS = (1, 2)
VUES_NON_VIDES = [(x, t) for x in ("L0", "L1a") for t in (None,) + SEUILS] + [("O", None), ("O-c", None)]
VUES_DECLAREES = VUES_NON_VIDES + [("L1b", None)]                                    # L1b : aucun code, jamais
DEMANDEES, FAMILLES_DU_POOL = ("25F", "11H"), ("25F", "11H", "31A")                  # 31A : hors des familles demandées


def nom_de_vue(vue):
    return vue[0] if vue[1] is None else "%s@%d" % vue


def appartient(c, systeme, seuil):
    if systeme == "O-c":
        return c["o_c"] and "O" in c["vues"]
    return systeme in c["vues"] and (seuil is None or c["vues"][systeme] <= seuil)


def rangs_dans(alea, vue):
    """({système: rang}, o_c) d'un code de la vue `vue`, qui peut appartenir aussi à d'autres."""
    systeme, seuil = ("O", None) if vue[0] == "O-c" else vue
    vues = {s: alea.randint(1, 3) for s in ("L0", "L1a", "O") if alea.random() < 0.4}
    vues[systeme] = alea.randint(1, seuil or 3)
    return vues, vue[0] == "O-c" or ("O" in vues and alea.random() < 0.5)


def rangs_hors(alea, vue):
    """({système: rang}, o_c) d'un code qui n'appartient pas à `vue` (absent du système, au-delà du seuil, ou pour O-c
    sans `o_c`)."""
    systeme, seuil = ("O", None) if vue[0] == "O-c" else vue
    vues = {alea.choice([s for s in ("L0", "L1a", "O") if s != systeme]): alea.randint(1, 3)}
    if seuil is not None and alea.random() < 0.5:
        vues[systeme] = alea.randint(seuil + 1, 3)
    if vue[0] == "O-c" and alea.random() < 0.5:
        vues["O"] = alea.randint(1, 3)
    return vues, False


def tirer_pool(alea, vue, grand):
    """Un pool tiré dans la seule vue `vue` : trois familles (dont une non demandée), deux langues, des indécidables ; le
    plus souvent une probabilité par cellule (famille, langue) ; parfois des probabilités quelconques, parfois une seule
    cellule de la famille non demandée inégale ; parfois des codes hors de `vue` (intrus). `grand` : 400 codes justes, à
    une ou deux probabilités proches, sans intrus, pour atteindre des niveaux vrais dans des cellules des deux statuts."""
    probas = [1, Fraction(1, 2), Fraction(1, 5), Fraction(1, 100)]
    part_indecidable = alea.choice((0.0, 0.2, 0.8, 1.0))
    taux = alea.choice((0.7, 1.0))
    n = alea.choice((1, 2, 4, 12, 150))
    mode = alea.choice(("cellule", "cellule", "cellule", "libre", "non_demandee"))
    if grand:
        part_indecidable, taux, n, mode = 0.0, 1.0, 400, alea.choice(("cellule", "libre"))
        probas = alea.choice(([1, Fraction(1, 2)], [Fraction(1, 5)]))

    def un_code(rangs, familles=FAMILLES_DU_POOL):
        verdict = (INDECIDABLE if alea.random() < part_indecidable
                   else JUSTE if alea.random() < taux else alea.choice((GENERAL, FAUX)))
        vues, o_c = rangs(alea, vue)
        return code(alea.randrange(200), verdict, alea.choice(probas), alea.choice(familles),
                    alea.choice(("fr", "fr", "en")), vues=vues, o_c=o_c)

    codes = [un_code(rangs_dans) for _ in range(n)]
    if not grand and alea.random() < 0.3:
        familles = alea.choice((FAMILLES_DU_POOL, ("31A",)))
        codes += [un_code(rangs_hors, familles) for _ in range(alea.choice((1, 1, 3)))]
    if mode != "libre":
        par_cellule = {(f, l): alea.choice(probas) for f in FAMILLES_DU_POOL for l in ("fr", "en")}
        for c in codes:
            c["pi"] = par_cellule[c["famille"], c["langue"]]
            c["ecriture"] = str(Fraction(c["pi"]))
    if mode == "non_demandee":
        a, b = alea.sample(probas, 2)
        for pi in (a, b):
            vues, o_c = rangs_dans(alea, vue)
            codes.append(code(alea.randrange(200), alea.choice((JUSTE, INDECIDABLE)), pi, "31A", vues=vues, o_c=o_c))
    return codes


def de_la_ligne(codes, famille, systeme, langue, seuil):
    """Tous les codes tirés de la ligne, indécidables compris."""
    return [c for c in codes if c["famille"] == famille and langue in (c["langue"], "globale")
            and appartient(c, systeme, seuil)]


def decides_de(codes, famille, systeme, langue, seuil):
    return [c for c in de_la_ligne(codes, famille, systeme, langue, seuil) if c["verdict"] != INDECIDABLE]


def cellules_inegales(codes):
    """Les cellules (famille N3, langue) du pool dont les codes tirés ont des pi différents."""
    pis = {}
    for c in codes:
        pis.setdefault((c["famille"], c["langue"]), set()).add(c["pi"])
    return {k for k, v in pis.items() if len(v) > 1}


@pytest.mark.parametrize("graine", GRAINES)
def test_statut_et_niveaux_conformes_sur_pools_tires(graine):
    """Sans déclaration, pour chaque ligne : statut d'après ses codes décidés, niveaux d'après la seule borne
    recalculée. Puis chaque vue déclarée tour à tour : `Erreur` « code hors de la vue déclarée » si un code du pool n'est
    pas dans la vue ; `Erreur` (contradiction) si les codes d'une cellule (famille, langue) du pool ont des pi différents
    (les deux causes réunies : l'une ou l'autre) ; sinon les mêmes niveaux, aucune ligne de pi inégaux hors `globale`, et
    « decisionnel » sur les seules lignes de cette vue."""
    alea = random.Random(graine)
    vus, qualifies, par_vue = {}, {}, {v: 0 for v in VUES_NON_VIDES}
    n = dict.fromkeys(("hors", "hors_non_demandee", "hors_indecidable", "contredit", "contredit_non_demandee",
                       "contredit_indecidables", "les_deux", "admis_entre_cellules", "autre_vue_indicative"), 0)
    for essai in range(400):
        source = VUES_NON_VIDES[essai % len(VUES_NON_VIDES)]
        codes = tirer_pool(alea, source, grand=essai % 17 == 0)
        ici = "graine %d, essai %d, tiré dans %s" % (graine, essai, nom_de_vue(source))
        options = {"familles": DEMANDEES, "seuils": list(SEUILS)}
        lignes = mesurer(codes, **options)
        for (famille, systeme, langue, seuil), x in lignes.items():
            ou = "%s, %s" % (ici, (famille, systeme, langue, seuil))
            assert all(k in x for k in CHAMPS), ou
            decides = decides_de(codes, famille, systeme, langue, seuil)
            egales = None if not decides else len({c["pi"] for c in decides}) == 1
            vu = None if not decides or langue == "globale" else "indicatif"
            vus[vu] = vus.get(vu, 0) + 1
            assert x["probabilites_egales"] is egales, ou
            assert x["statut_niveaux"] == vu, ou
            if langue == "globale":                      # aucun niveau sur la réunion des langues
                continue
            borne = attendu([(c["fiche"], c["verdict"], c["pi"]) for c in decides])
            if borne is None:
                assert x["niveau_B"] is False and x["niveau_A"] is False, ou
                continue
            for niveau, seuil_niveau in (("niveau_B", 0.92), ("niveau_A", 0.95)):
                if not math.isclose(borne["borne"], seuil_niveau, abs_tol=1e-6):
                    assert x[niveau] is (borne["borne"] > seuil_niveau), ou
        inegales = cellules_inegales(codes)
        for vue in VUES_DECLAREES:
            nom = nom_de_vue(vue)
            intrus = [c for c in codes if not appartient(c, *vue)]
            if intrus or inegales:
                if intrus and inegales:
                    cause = "code hors de la vue déclarée|contredit"
                    n["les_deux"] += 1
                elif intrus:
                    cause = "code hors de la vue déclarée"
                    n["hors"] += 1
                    n["hors_non_demandee"] += all(c["famille"] not in DEMANDEES for c in intrus)
                    n["hors_indecidable"] += all(c["verdict"] == INDECIDABLE for c in intrus)
                else:
                    cause = "contredit"
                    n["contredit"] += 1
                    n["contredit_non_demandee"] += all(f not in DEMANDEES for f, _ in inegales)
                    n["contredit_indecidables"] += not cellules_inegales(
                        [c for c in codes if c["verdict"] != INDECIDABLE])
                with pytest.raises(estimation_pool.Erreur, match=cause):
                    mesurer(codes, plan=nom, **options)
                continue
            n["admis_entre_cellules"] += len({c["pi"] for c in codes}) > 1
            declarees = mesurer(codes, plan=nom, **options)
            assert set(declarees) == set(lignes), ici
            for cle, x in declarees.items():
                ou = "%s, vue déclarée %s, %s" % (ici, nom, cle)
                assert all(x[k] == lignes[cle][k] for k in ("probabilites_egales", "niveau_A", "niveau_B")), ou
                assert cle[2] == "globale" or x["probabilites_egales"] is not False, ou
                de_la_declaree = (cle[1], cle[3]) == vue
                voulu = (None if x["probabilites_egales"] is None or cle[2] == "globale"
                         else "decisionnel" if de_la_declaree and x["probabilites_egales"] else "indicatif")
                assert x["statut_niveaux"] == voulu, ou
                vus[voulu] = vus.get(voulu, 0) + 1
                n["autre_vue_indicative"] += voulu == "indicatif" and not de_la_declaree
                if voulu == "decisionnel":
                    par_vue[vue] += 1
                if voulu and x["niveau_B"]:
                    qualifies[voulu] = qualifies.get(voulu, 0) + 1
    assert min(vus.get(k, 0) for k in (None, "decisionnel", "indicatif")) > 50, vus
    assert min(par_vue.values()) > 20, par_vue
    assert min(n.values()) > 0 and n["hors"] > 20 and n["contredit"] > 20, n
    assert qualifies.get("decisionnel", 0) > 0 and qualifies.get("indicatif", 0) > 0, qualifies


# ------------------------------------------------------------------ cas 7 : revue de la PR 106, B1 (familles demandées)
# 200 codes d'une famille N3, justes, à pi = 1, et un code d'une autre famille N3 (ou sans famille N3) à pi = 1/200 :
# (famille des 200, famille de l'autre code, famille demandée qui les réunit).
B1 = [("25F", "25G", "25"), ("25F", "25G", "2"), ("31A", "31", "31"), ("31A", "31", "3"), ("25F", "25", "25")]
IDS_B1 = ["famille_25", "famille_2", "sans_N3_famille_31", "sans_N3_famille_3", "sans_N3_famille_25"]


def b1(grande, autre, pi=Fraction(1, 200), verdict=INDECIDABLE, langue="fr"):
    return [code(i, famille=grande) for i in range(200)] + [code(200, verdict, pi, famille=autre, langue=langue)]


@pytest.mark.parametrize("verdict", [INDECIDABLE, JUSTE, FAUX], ids=["indecidable", "juste", "fausse"])
@pytest.mark.parametrize("grande, autre, demandee", B1, ids=IDS_B1)
def test_b1_pi_inegaux_dans_une_famille_demandee_refuses(grande, autre, demandee, verdict):
    """Négatif : la famille demandée réunit les deux pi ; la déclaration est refusée, quel que soit le verdict du code à
    pi = 1/200."""
    refuse(b1(grande, autre, verdict=verdict), familles=(demandee,))


@pytest.mark.parametrize("grande, autre, demandee", B1, ids=IDS_B1)
def test_b1_temoin_pi_egaux_decisionnel(grande, autre, demandee):
    """Positif : les mêmes codes, tous à pi = 1."""
    x = cellule(b1(grande, autre, pi=1), famille=demandee, familles=(demandee,), plan="L0")
    assert statut(x) == DECISIONNEL
    assert (x["couples"], x["indecidables"]) == (200, 1)
    assert x["niveau_A"] is True and x["niveau_B"] is True


def test_b1_chiffre_sans_declaration():
    """Le contre-exemple de la revue : sans déclaration, la ligne (25, L0, fr) a tous ses pi décidés égaux, la borne
    0,05^(1/200) = 0,985133 et le niveau A, indicatif. C'est cette ligne que la déclaration rendait « decisionnel »."""
    x = cellule(b1("25F", "25G"), famille="25", familles=("25",))
    assert statut(x) == NON_DECLARE
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(0.985133, abs=1e-6)
    assert x["niveau_A"] is True


@pytest.mark.parametrize("grande, autre, demandees", [
    ("25F", "25G", ("25F",)), ("31A", "31", ("31A",)), ("25F", "25G", None), ("31A", "31", None),
    ("25F", "25G", ("25F", "25G")),
], ids=["N3_demandee", "sans_N3_hors_demande", "defaut_deux_N3", "defaut_sans_N3", "deux_N3_demandees"])
def test_b1_familles_qu_aucune_demande_ne_reunit_admises(grande, autre, demandees):
    """Cas limite : les mêmes codes qu'en B1, mais aucune famille demandée ni famille N3 ne contient les deux pi."""
    x = cellule(b1(grande, autre), famille=grande, familles=demandees, plan="L0")
    assert statut(x) == DECISIONNEL


@pytest.mark.parametrize("demandees", [("25F", "25"), ("25", "25F"), ("11H", "25")], ids=",".join)
def test_b1_une_seule_famille_demandee_large_suffit(demandees):
    """Cas limite : parmi plusieurs demandes, une seule réunit les deux pi ; l'ordre ne compte pas."""
    refuse(b1("25F", "25G"), familles=demandees)


def test_b1_pi_differents_d_une_langue_a_l_autre_admis():
    """Cas limite : le code à pi = 1/200 est d'une autre langue : deux cellules (25, langue)."""
    x = cellule(b1("25F", "25G", langue="en"), famille="25", familles=("25",), plan="L0")
    assert statut(x) == DECISIONNEL


@pytest.mark.parametrize("langue", ["fr", "en"])
def test_b1_controle_de_chaque_langue(langue):
    """La famille demandée est contrôlée dans chaque langue, pas seulement la première."""
    codes = [code(i, famille="25F", langue=langue) for i in range(10)]
    codes += [code(10, INDECIDABLE, Fraction(1, 2), famille="25G", langue=langue)]
    codes += [code(i, famille="25F", langue="en" if langue == "fr" else "fr") for i in range(10)]
    refuse(codes, familles=("25",))


def test_famille_demandee_plus_etroite_que_N3_la_cellule_N3_reste_controlee():
    """La réunion garde l'ensemble (2) : on demande « 25F1 », les pi diffèrent entre 25F1 et 25F2."""
    codes = [code(i, famille="25F1") for i in range(10)]
    refuse(codes + [code(10, INDECIDABLE, Fraction(1, 2), famille="25F2")], familles=("25F1",))
    x = cellule(codes + [code(10, INDECIDABLE, famille="25F2")], famille="25F1", familles=("25F1",), plan="L0")
    assert statut(x) == DECISIONNEL


@pytest.mark.parametrize("grande, autre, demandee", [("25F", "25G", "25"), ("25F", "25G", "2"), ("31A", "31", "31")],
                         ids=["famille_25", "famille_2", "sans_N3_famille_31"])
def test_b1_ligne_de_commande(tmp_path, grande, autre, demandee):
    """`--famille` plus large que N3 : erreur et aucune sortie ; témoin à pi égaux : décisionnel."""
    plan = ("--plan-probabilites-egales", "L0")
    (tmp_path / "non").mkdir()
    fin, sortie = lancer(tmp_path / "non", b1(grande, autre), *plan, familles=(demandee,))
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ") and "contredit" in fin.stderr, fin.stderr
    assert not sortie.exists()
    (tmp_path / "oui").mkdir()
    fin, sortie = lancer(tmp_path / "oui", b1(grande, autre, pi=1), *plan, familles=(demandee,))
    assert fin.returncode == 0, fin.stderr
    res = json.loads(sortie.read_text(encoding="utf-8"))["intervalles"]
    assert statut(indexer(res["lignes"])[(demandee, "L0", "fr", None)]) == DECISIONNEL


# ------------------------------------------------------------------ propriété générale, familles demandées larges
# Notations : « 25 » et « 31 » (suivis du rang du code) sont sans famille N3.
NOTATIONS_LARGES = ("25F", "25G", "21A", "31A", "31", "25", "11H")
DEMANDES_POSSIBLES = ("1", "2", "3", "25", "31", "25F", "25G", "31A", "11H")


def n3_de(notation):
    """§ 6.1 : deux chiffres et une lettre."""
    return notation[:3] if re.match("[0-9]{2}[A-Z]", notation) else None


def reunions_inegales(codes, notations, familles):
    """Les cellules (famille, langue) de la famille `familles` dont les codes tirés ont des pi différents ; `familles` :
    préfixes."""
    return {(f, l) for f in familles for l in ("fr", "en")
            if len({c["pi"] for c, n in zip(codes, notations) if c["langue"] == l and n.startswith(f)}) > 1}


def tirer_pool_large(alea, seuil):
    """Un pool tout entier dans L0 (ou L0@seuil). Probabilités : une par (premier chiffre, langue), une par (préfixe de
    notation, langue), la même sauf un seul code, ou quelconques."""
    probas = (1, Fraction(1, 2), Fraction(1, 200))
    mode = alea.choice(("chiffre", "famille", "famille", "un_seul", "libre"))
    familles = alea.sample(NOTATIONS_LARGES, alea.randint(1, 4))
    part_indecidable = alea.choice((0.0, 0.2, 0.9))
    fixes = {}
    codes = []
    for _ in range(alea.choice((2, 3, 6, 20, 80))):
        famille, langue = alea.choice(familles), alea.choice(("fr", "fr", "en"))
        verdict = INDECIDABLE if alea.random() < part_indecidable else alea.choice((JUSTE, JUSTE, JUSTE, FAUX))
        if mode == "libre":
            pi = alea.choice(probas)
        elif mode == "un_seul":
            pi = 1
        else:
            cle = (famille[0] if mode == "chiffre" else famille, langue)
            pi = fixes.setdefault(cle, alea.choice(probas))
        codes.append(code(alea.randrange(50), verdict, pi, famille, langue, rang=alea.randint(1, seuil or 3)))
    if mode == "un_seul":
        c = alea.choice(codes)
        c["pi"], c["ecriture"] = Fraction(1, 7), "1/7"
    return codes


@pytest.mark.parametrize("graine", GRAINES)
def test_familles_demandees_larges_conformes_sur_pools_tires(graine):
    """La déclaration est refusée si et seulement si les pi diffèrent dans une cellule de la réunion (famille demandée ×
    langue) et (famille N3 × langue). Sinon le statut suit la ligne, et toute ligne « decisionnel » a les mêmes pi sur
    TOUS ses codes tirés, indécidables compris."""
    alea = random.Random(graine)
    n = dict.fromkeys(("par_la_demande_seule", "par_la_demande_seule_sans_N3", "par_N3_seule", "admis_pi_differents",
                       "admis_sans_demande", "lignes_larges_decisionnelles", "lignes_decisionnelles"), 0)
    for essai in range(600):
        seuil = alea.choice((None, None, 2))
        nom = "L0" if seuil is None else "L0@%d" % seuil
        codes = tirer_pool_large(alea, seuil)
        notations = [o["notation"] for o in entrees(codes)[1]]
        demandees = (None if alea.random() < 0.15
                     else tuple(alea.sample(DEMANDES_POSSIBLES, alea.randint(1, 3))))
        du_pool = sorted({n3_de(x) for x in notations} - {None})
        sorties = du_pool if demandees is None else list(demandees)
        ici = "graine %d, essai %d, demandées %s, vue %s" % (graine, essai, demandees, nom)
        options = {"familles": demandees, "seuils": [2]}
        par_demande = reunions_inegales(codes, notations, sorties)
        par_n3 = reunions_inegales(codes, notations, du_pool)
        if par_demande or par_n3:
            n["par_N3_seule"] += not par_demande
            if not par_n3:
                n["par_la_demande_seule"] += 1
                n["par_la_demande_seule_sans_N3"] += any(
                    len({c["pi"] for c, x in zip(codes, notations)
                         if c["langue"] == l and x.startswith(f) and n3_de(x)}) <= 1 for f, l in par_demande)
            with pytest.raises(estimation_pool.Erreur, match="contredit"):
                mesurer(codes, plan=nom, **options)
            continue
        lignes = mesurer(codes, plan=nom, **options)
        n["admis_pi_differents"] += len({c["pi"] for c in codes}) > 1
        n["admis_sans_demande"] += demandees is None
        assert {cle[0] for cle in lignes} == set(sorties), ici
        for (famille, systeme, langue, s), x in lignes.items():
            ou = "%s, %s" % (ici, (famille, systeme, langue, s))
            tires = [c for c, y in zip(codes, notations)
                     if y.startswith(famille) and langue in (c["langue"], "globale") and systeme in c["vues"]
                     and (s is None or c["vues"][systeme] <= s)]
            decides = [c for c in tires if c["verdict"] != INDECIDABLE]
            egales = None if not decides else len({c["pi"] for c in decides}) == 1
            voulu = (None if not decides or langue == "globale"
                     else "decisionnel" if (systeme, s) == ("L0", seuil) and egales else "indicatif")
            assert statut(x) == (egales, voulu), ou
            if x["statut_niveaux"] == "decisionnel":
                assert len({c["pi"] for c in tires}) == 1, ou
                n["lignes_decisionnelles"] += 1
                n["lignes_larges_decisionnelles"] += len(famille) < 3
    assert min(n.values()) > 10, n
