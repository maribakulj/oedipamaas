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
pi égaux ; « indicatif » sinon) ; pi différents parmi TOUS les codes tirés d'une cellule (famille × langue, indécidables
compris : le tirage précède le jugement) DE LA VUE DÉCLARÉE : `estimation_pool.Erreur` ; les autres vues ne sont pas
contrôlées ; d'une famille ou d'une langue à l'autre, des pi différents sont admis ; `niveau_A` et `niveau_B` émis
d'après la seule borne ; 0 < pi <= 1, sinon `estimation_pool.Erreur`.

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


def code(fiche, verdict=JUSTE, pi=1, famille="25F", langue="fr", rang=1, ecriture=None, vues=None, o_c=False):
    """Un code du pool. `ecriture` : valeur brute de `probabilite_fraction` (sinon la fraction de `pi`). `vues` :
    {système: rang} (défaut : L0 au rang `rang`)."""
    return {"fiche": fiche, "verdict": verdict, "pi": pi, "famille": famille, "langue": langue, "rang": rang,
            "ecriture": str(Fraction(pi)) if ecriture is None else ecriture,
            "vues": {"L0": rang} if vues is None else vues, "o_c": o_c}


def entrees(codes):
    """Les textes, les lignes de pool.jsonl et les verdicts par identifiant."""
    textes = [{"langue": l, "fiche": f, "type_de_texte": "positif"}
              for l, f in sorted({(c["langue"], c["fiche"]) for c in codes})]
    pool, jugements = [], {}
    for i, c in enumerate(codes):
        pool.append({"langue": c["langue"], "fiche": c["fiche"], "type_de_texte": "positif",
                     "notation": "%s%d" % (c["famille"], i), "rangs": c["vues"], "rangs_u_k": {},
                     "o_c": c["o_c"], "reemploi": False, "jugement": None, "id": "i%d" % i,
                     "probabilite_fraction": c["ecriture"]})
        jugements["i%d" % i] = c["verdict"]
    return textes, pool, jugements


def calculer(codes, familles=("25F",), seuils=None, plan=OMIS):
    """Le résultat d'`intervalles`. `plan` : la vue déclarée ; OMIS : l'option n'est pas passée."""
    textes, pool, jugements = entrees(codes)
    options = {} if plan is OMIS else {"plan_probabilites_egales": plan}
    return estimation_pool.intervalles(estimation_pool.joindre(pool, jugements), textes, familles=list(familles),
                                       seuils=seuils, repliques=2, graine=GRAINE_FIXE, **options)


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
                         ids=["defaut", "aucune", "L0", "L0_seuil_1", "vue_sans_code"])
def test_methode_inscrit_la_declaration(plan, inscrit):
    methode = calculer([code(i) for i in range(5)], seuils=[1], plan=plan)["methode"]
    assert methode["plan_probabilites_egales"] == inscrit


def lancer(dossier, codes, *options):
    textes, pool, jugements = entrees(codes)
    (dossier / "pool.jsonl").write_text("".join(json.dumps(o) + "\n" for o in pool), encoding="utf-8")
    (dossier / "rapport_pool.json").write_text(json.dumps({"textes_retenus": textes, "ensemble_commun": {"fr": len(textes)}}),
                                               encoding="utf-8")
    (dossier / "j.jsonl").write_text("".join(
        json.dumps({"id": i, "reponse": r, **({"specificite": s} if s else {})}) + "\n"
        for i, (r, s) in jugements.items()), encoding="utf-8")
    sortie = dossier / "res.json"
    fin = subprocess.run([sys.executable, estimation_pool.__file__, "--dossier", str(dossier), "--jugements",
                          str(dossier / "j.jsonl"), "--sortie", str(sortie), "--famille", "25F", "--repliques", "2",
                          *options], capture_output=True, text=True)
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
def test_vue_declaree_sans_code(vue):
    """Cas limite : une vue connue mais vide est admise, et ne rend rien d'autre décisionnel."""
    codes = [code(i, vues={"L1b": 1}) for i in range(20)]
    lignes = mesurer(codes, plan=vue)
    assert statut(lignes[("25F", "L1b", "fr", None)]) == NON_DECLARE
    assert all(x["statut_niveaux"] != "decisionnel" for x in lignes.values())


def l0_et_l1a():
    """200 codes de L0 à pi = 1, justes, dont 100 aussi dans L1a (contre-revue de la PR 104, c9 § 4)."""
    return [code(i, vues={"L0": 1, "L1a": 1} if i < 100 else {"L0": 1}) for i in range(200)]


def test_autre_vue_indicative_sur_l_echantillon_declare():
    """E2, option (a) : L1a ne voit que L0 ∩ L1a ; pi égaux et niveau B, mais indicatif. Toutes les autres lignes
    aussi ; les niveaux sont ceux d'avant la déclaration."""
    sans = mesurer(l0_et_l1a(), seuils=[1])
    lignes = mesurer(l0_et_l1a(), seuils=[1], plan="L0")
    x = lignes[("25F", "L1a", "fr", None)]
    assert statut(x) == NON_DECLARE and x["couples"] == 100 and x["niveau_B"] is True
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert {c for c, x in lignes.items() if x["statut_niveaux"] == "decisionnel"} == {("25F", "L0", "fr", None)}
    assert all(lignes[c][k] == sans[c][k] for c in sans for k in ("probabilites_egales", "niveau_A", "niveau_B"))
    autres = mesurer(l0_et_l1a(), seuils=[1], plan="L1a")        # le cas symétrique
    assert {c for c, x in autres.items() if x["statut_niveaux"] == "decisionnel"} == {("25F", "L1a", "fr", None)}


def l1a_d_autres_probabilites():
    """L0 à pi = 1 ; L1a y ajoute, à la même famille et langue, des codes hors de L0 à pi = 1/2 (et un indécidable)."""
    return (l0_et_l1a() + [code(i, pi=Fraction(1, 2), vues={"L1a": 1}) for i in range(200, 250)]
            + [code(250, INDECIDABLE, Fraction(1, 3), vues={"L1a": 1})])


def test_probabilites_differentes_entre_vues_admises():
    """Positif : seule la vue déclarée est contrôlée."""
    lignes = mesurer(l1a_d_autres_probabilites(), plan="L0")
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "L1a", "fr", None)]) == INEGAUX


def test_la_vue_declaree_inegale_est_refusee():
    """Négatif : les mêmes codes, la vue L1a déclarée."""
    refuse(l1a_d_autres_probabilites(), vue="L1a")


def test_un_code_partage_de_probabilite_differente_contredit_les_deux_vues():
    """Cas limite : un seul code commun à L0 et L1a, d'une autre probabilité."""
    codes = l0_et_l1a() + [code(200, INDECIDABLE, Fraction(1, 2), vues={"L0": 1, "L1a": 1})]
    refuse(codes, vue="L0")
    refuse(codes, vue="L1a")


def trois_rangs(pi_rang_3=Fraction(1, 5)):
    """40 codes par rang (1, 2, 3), tous justes, à pi = 1/5 sauf le rang 3 si on le demande."""
    return [code(i, rang=1 + i % 3, pi=pi_rang_3 if i % 3 == 2 else Fraction(1, 5)) for i in range(120)]


@pytest.mark.parametrize("vue, seuil_declare", [("L0", None), ("L0@1", 1), ("L0@2", 2)])
def test_seule_la_ligne_du_seuil_declare_est_decisionnelle(vue, seuil_declare):
    lignes = mesurer(trois_rangs(), seuils=[1, 2], plan=vue)
    assert {c for c, x in lignes.items() if x["statut_niveaux"] == "decisionnel"} == {("25F", "L0", "fr", seuil_declare)}
    for seuil in (None, 1, 2):
        if seuil != seuil_declare:
            assert statut(lignes[("25F", "L0", "fr", seuil)]) == NON_DECLARE, seuil


def test_probabilites_differentes_hors_du_seuil_declare():
    """Cas limite : seul le rang 3 a d'autres pi ; « L0@2 » est admise et décisionnelle, « L0 » est refusée."""
    codes = trois_rangs(Fraction(1, 7))
    assert statut(cellule(codes, seuil=2, seuils=[1, 2], plan="L0@2")) == DECISIONNEL
    assert statut(cellule(codes, seuils=[1, 2], plan="L0@2")) == INEGAUX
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


# ------------------------------------------------------------------ propriété générale, pools tirés au sort, vue par vue
VUES_DECLAREES = [(s, t) for s in ("L0", "L1a") for t in (None, 1, 2)] + [("L1b", None)]     # L1b : toujours vide


def nom_de_vue(vue):
    return vue[0] if vue[1] is None else "%s@%d" % vue


def tirer_pool(alea, grand):
    """Deux familles, deux langues, deux vues (L0, L1a, ou les deux) à trois rangs ; le plus souvent une ou deux
    probabilités, des indécidables ; parfois une probabilité par cellule (famille, langue), parfois une pour les codes de
    L0 et une autre pour les codes hors de L0. `grand` : 400 codes justes, à une ou deux probabilités proches, pour
    atteindre des niveaux vrais dans des cellules des deux statuts."""
    probas = alea.sample([1, Fraction(1, 2), Fraction(1, 5), Fraction(1, 100)], alea.choice((1, 1, 2, 4)))
    part_indecidable = alea.choice((0.0, 0.2, 0.8, 1.0))
    taux = alea.choice((0.7, 1.0))
    if grand:
        probas, part_indecidable, taux = alea.choice(([1, Fraction(1, 2)], [Fraction(1, 5)])), 0.0, 1.0
    codes = []
    for _ in range(400 if grand else alea.choice((1, 2, 4, 12, 150))):
        if alea.random() < part_indecidable:
            verdict = INDECIDABLE
        else:
            verdict = JUSTE if alea.random() < taux else alea.choice((GENERAL, FAUX))
        vues = {s: alea.randint(1, 3) for s in alea.choice((("L0",), ("L0",), ("L1a",), ("L0", "L1a")))}
        codes.append(code(alea.randrange(200), verdict, alea.choice(probas), alea.choice(("25F", "11H")),
                          alea.choice(("fr", "fr", "en")), vues=vues))
    mode = None if grand else alea.choice((None, None, "cellule", "vue"))
    if mode:
        par_cellule = {(f, l): alea.choice((1, Fraction(1, 2), Fraction(1, 5)))
                       for f in ("25F", "11H") for l in ("fr", "en")}
        dans, hors = alea.sample([1, Fraction(1, 2), Fraction(1, 5)], 2)
        for c in codes:
            c["pi"] = par_cellule[c["famille"], c["langue"]] if mode == "cellule" else dans if "L0" in c["vues"] else hors
            c["ecriture"] = str(Fraction(c["pi"]))
    return codes


def de_la_vue(codes, famille, systeme, langue, seuil):
    """Tous les codes tirés de la ligne, indécidables compris."""
    return [c for c in codes if c["famille"] == famille and langue in (c["langue"], "globale") and systeme in c["vues"]
            and (seuil is None or c["vues"][systeme] <= seuil)]


def decides_de(codes, famille, systeme, langue, seuil):
    return [c for c in de_la_vue(codes, famille, systeme, langue, seuil) if c["verdict"] != INDECIDABLE]


@pytest.mark.parametrize("graine", GRAINES)
def test_statut_et_niveaux_conformes_sur_pools_tires(graine):
    """Sans déclaration, pour chaque ligne : statut d'après ses codes décidés, niveaux d'après la seule borne
    recalculée. Puis chaque vue déclarée tour à tour : `Erreur` (contradiction) si et seulement si les codes tirés d'une
    cellule (famille, langue) de CETTE vue, indécidables compris, ont des pi différents ; sinon les mêmes niveaux, et
    « decisionnel » sur les seules lignes de cette vue, à pi égaux, hors ligne globale."""
    alea = random.Random(graine)
    vus, qualifies, decisionnelles = {}, {}, {v: 0 for v in VUES_DECLAREES[:-1]}
    refus = refus_indecidables = admis_entre_cellules = admis_entre_vues = 0
    familles = ("25F", "11H")
    for essai in range(150):
        codes = tirer_pool(alea, grand=essai % 10 == 0)
        ici = "graine %d, essai %d" % (graine, essai)
        options = {"familles": familles, "seuils": [1, 2]}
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
        for vue in VUES_DECLAREES:
            nom = nom_de_vue(vue)
            tires = {(f, l): {c["pi"] for c in de_la_vue(codes, f, vue[0], l, vue[1])}
                     for f in familles for l in ("fr", "en")}
            if any(len(v) > 1 for v in tires.values()):
                refus += 1
                decides = [{c["pi"] for c in decides_de(codes, f, vue[0], l, vue[1])} for f, l in tires]
                refus_indecidables += not any(len(v) > 1 for v in decides)
                with pytest.raises(estimation_pool.Erreur, match="contredit"):
                    mesurer(codes, plan=nom, **options)
                continue
            admis_entre_cellules += len(set().union(*tires.values())) > 1
            declarees = mesurer(codes, plan=nom, **options)
            assert set(declarees) == set(lignes), ici
            admis_entre_vues += any(x["probabilites_egales"] is False and x["langue"] != "globale"
                                    and (x["systeme"], x["seuil"]) != vue for x in declarees.values())
            for cle, x in declarees.items():
                ou = "%s, vue déclarée %s, %s" % (ici, nom, cle)
                assert all(x[k] == lignes[cle][k] for k in ("probabilites_egales", "niveau_A", "niveau_B")), ou
                de_la_declaree = (cle[1], cle[3]) == vue
                voulu = (None if x["probabilites_egales"] is None or cle[2] == "globale"
                         else "decisionnel" if de_la_declaree and x["probabilites_egales"] else "indicatif")
                assert x["statut_niveaux"] == voulu, ou
                vus[voulu] = vus.get(voulu, 0) + 1
                if voulu == "decisionnel":
                    decisionnelles[vue] += 1
                if voulu and x["niveau_B"]:
                    qualifies[voulu] = qualifies.get(voulu, 0) + 1
    assert min(vus.get(k, 0) for k in (None, "decisionnel", "indicatif")) > 50, vus
    assert min(decisionnelles.values()) > 20, decisionnelles
    assert refus > 20 and refus_indecidables > 0 and admis_entre_cellules > 0 and admis_entre_vues > 0, (
        refus, refus_indecidables, admis_entre_cellules, admis_entre_vues)
    assert qualifies.get("decisionnel", 0) > 0 and qualifies.get("indicatif", 0) > 0, qualifies
