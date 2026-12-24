"""Conformité du statut des niveaux, d'après BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.3 : « Une décision de qualification
n'est donc prise que sur un échantillon à probabilités égales ; ailleurs, les niveaux sont indicatifs et étiquetés comme
tels. » Le statut vient du plan DÉCLARÉ : les pi des codes tirés ne suffisent pas à établir que l'échantillon est à
probabilités égales (revue de la PR 104, § 5 : un tirage sans aucun code lourd a tous ses pi égaux). Tests écrits
indépendamment de l'implémentation, sur données factices, par l'interface publique (`joindre` puis `intervalles`, et la
ligne de commande).

Interface attendue : `intervalles(..., plan_probabilites_egales=False)`, option `--plan-probabilites-egales`, et
`methode.plan_probabilites_egales`. Par cellule : `probabilites_egales` (null sans code décidé, sinon vrai si et
seulement si tous les pi des codes décidés sont égaux ; décidé : hors `indecidable`) ; `statut_niveaux` (null sans code
décidé et sur la ligne `globale` ; « decisionnel » si et seulement si le plan est déclaré et les pi égaux ;
« indicatif » sinon) ; plan déclaré et pi différents parmi TOUS les codes tirés d'une cellule (famille × langue,
indécidables compris : le tirage précède le jugement) : `estimation_pool.Erreur` ; d'une famille ou d'une langue à
l'autre, des pi différents sont admis (la ligne `globale` n'est pas contrôlée) ; `niveau_A` et `niveau_B` émis d'après la seule borne ; 0 < pi <= 1, sinon `estimation_pool.Erreur`.

Propriétés générales : graine fixe 20261223 ; la variable d'environnement `CONFORMITE_GRAINE` ajoute une graine,
reproductible."""
import json
import math
import os
import random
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


def code(fiche, verdict=JUSTE, pi=1, famille="25F", langue="fr", rang=1, ecriture=None):
    """Un code du pool. `ecriture` : valeur brute de `probabilite_fraction` (sinon la fraction de `pi`)."""
    return {"fiche": fiche, "verdict": verdict, "pi": pi, "famille": famille, "langue": langue, "rang": rang,
            "ecriture": str(Fraction(pi)) if ecriture is None else ecriture}


def entrees(codes):
    """Les textes, les lignes de pool.jsonl et les verdicts par identifiant."""
    textes = [{"langue": l, "fiche": f, "type_de_texte": "positif"}
              for l, f in sorted({(c["langue"], c["fiche"]) for c in codes})]
    pool, jugements = [], {}
    for i, c in enumerate(codes):
        pool.append({"langue": c["langue"], "fiche": c["fiche"], "type_de_texte": "positif",
                     "notation": "%s%d" % (c["famille"], i), "rangs": {"L0": c["rang"]}, "rangs_u_k": {},
                     "o_c": False, "reemploi": False, "jugement": None, "id": "i%d" % i,
                     "probabilite_fraction": c["ecriture"]})
        jugements["i%d" % i] = c["verdict"]
    return textes, pool, jugements


def calculer(codes, familles=("25F",), seuils=None, plan=None):
    """Le résultat d'`intervalles`. `plan` None : l'option n'est pas passée (valeur par défaut)."""
    textes, pool, jugements = entrees(codes)
    options = {} if plan is None else {"plan_probabilites_egales": plan}
    return estimation_pool.intervalles(estimation_pool.joindre(pool, jugements), textes, familles=list(familles),
                                       seuils=seuils, repliques=2, graine=GRAINE_FIXE, **options)


def indexer(lignes):
    return {(x["famille"], x["systeme"], x["langue"], x["seuil"]): x for x in lignes}


def mesurer(codes, **options):
    """Toutes les lignes, indexées par (famille, système, langue, seuil)."""
    return indexer(calculer(codes, **options)["lignes"])


def cellule(codes, famille="25F", langue="fr", seuil=None, **options):
    return mesurer(codes, **options)[(famille, "L0", langue, seuil)]


def statut(x):
    return x["probabilites_egales"], x["statut_niveaux"]


DECISIONNEL = (True, "decisionnel")                  # plan déclaré, pi égaux
NON_DECLARE = (True, "indicatif")                    # pi égaux, plan non déclaré
INEGAUX = (False, "indicatif")                       # pi inégaux, plan non déclaré


def refuse(codes, **options):
    """Plan déclaré : `Erreur` du module."""
    with pytest.raises(estimation_pool.Erreur):
        mesurer(codes, plan=True, **options)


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
    x = cellule(deux_cents(pi, pi), plan=True)
    assert statut(x) == DECISIONNEL
    assert x["niveau_A"] is True and x["niveau_B"] is True


@pytest.mark.parametrize("plan", [None, False], ids=["defaut", "faux"])
@pytest.mark.parametrize("pi", [1, Fraction(1, 5), Fraction(1, 10 ** 6)])
def test_probabilites_egales_sans_declaration_indicatif(pi, plan):
    """Négatif : des pi égaux ne suffisent pas, même pi = 1 ; les niveaux restent émis."""
    x = cellule(deux_cents(pi, pi), plan=plan)
    assert statut(x) == NON_DECLARE
    assert x["niveau_A"] is True and x["niveau_B"] is True


def test_decisionnel_sans_niveau():
    """Le statut ne dit rien du résultat ; 10 erreurs sur 200, plan déclaré : décisionnel, aucun niveau."""
    x = cellule([code(i, FAUX if i < 10 else JUSTE, Fraction(1, 5)) for i in range(200)], plan=True)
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
    x = cellule([code(i, ecriture=("1/2", "2/4", "0.5")[i % 3]) for i in range(60)], plan=True)
    assert statut(x) == DECISIONNEL


@pytest.mark.parametrize("verdict", [JUSTE, GENERAL, FAUX], ids=["juste", "trop_generale", "fausse"])
def test_un_seul_code_decide(verdict):
    codes = [code(0, verdict, Fraction(1, 7))]
    assert statut(cellule(codes, plan=True)) == DECISIONNEL
    assert statut(cellule(codes)) == NON_DECLARE


def test_plusieurs_codes_par_texte():
    """À probabilités égales et d > 1 : décisionnel (le champ porte sur les pi, non sur les poids des textes W_t) ;
    négatif : deux pi différents dans des textes de même W_t : indicatif, refusé si le plan est déclaré."""
    assert statut(cellule([code(i // 10, pi=Fraction(1, 5)) for i in range(40)], plan=True)) == DECISIONNEL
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
                + [code(i, INDECIDABLE, Fraction(1, 5)) for i in (0, 1, 500)], plan=True)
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


@pytest.mark.parametrize("plan, probas", [(False, (1, Fraction(1, 2), Fraction(1, 3))),
                                          (False, (Fraction(1, 2),)), (True, (Fraction(1, 2),))],
                         ids=["non_declare_inegaux", "non_declare_egaux", "declare_egaux"])
def test_cellule_tout_indecidable(plan, probas):
    x = cellule(tout_indecidable(*probas), plan=plan)
    assert "probabilites_egales" in x and "statut_niveaux" in x
    assert statut(x) == (None, None)
    assert x["niveau_A"] is False and x["niveau_B"] is False


def test_plan_declare_cellule_tout_indecidable_inegale_refusee():
    """Négatif : sans aucun code décidé, des pi différents contredisent quand même la déclaration."""
    refuse(tout_indecidable(1, Fraction(1, 2), Fraction(1, 3)))


@pytest.mark.parametrize("plan", [False, True], ids=["non_declare", "declare"])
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


@pytest.mark.parametrize("plan, pi, voulu", [(False, Fraction(1, 2), NON_DECLARE), (True, 1, DECISIONNEL)],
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
                     familles=("25F", "11H"), plan=True)
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("11H", "L0", "fr", None)]) == DECISIONNEL


def test_plan_declare_probabilites_differentes_entre_langues():
    """Cas limite : les pi ne diffèrent qu'entre langues (cellules distinctes), indécidables compris : admis ; la
    ligne `globale`, de pi inégaux, reste sans statut."""
    lignes = mesurer([code(i) for i in range(30)] + [code(30, INDECIDABLE)]
                     + [code(i, langue="en", pi=Fraction(1, 3)) for i in range(30)]
                     + [code(30, INDECIDABLE, Fraction(1, 3), langue="en")], plan=True)
    assert statut(lignes[("25F", "L0", "fr", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "L0", "en", None)]) == DECISIONNEL
    assert statut(lignes[("25F", "L0", "globale", None)]) == (False, None)


@pytest.mark.parametrize("plan", [False, True], ids=["non_declare", "declare"])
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
@pytest.mark.parametrize("plan, inscrit", [(None, False), (False, False), (True, True)],
                         ids=["defaut", "faux", "declare"])
def test_methode_inscrit_la_declaration(plan, inscrit):
    methode = calculer([code(i) for i in range(5)], plan=plan)["methode"]
    assert methode["plan_probabilites_egales"] is inscrit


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


@pytest.mark.parametrize("options, inscrit, voulu", [((), False, NON_DECLARE),
                                                     (("--plan-probabilites-egales",), True, DECISIONNEL)],
                         ids=["sans_option", "avec_option"])
def test_ligne_de_commande(tmp_path, options, inscrit, voulu):
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)], *options)
    assert fin.returncode == 0, fin.stderr
    res = json.loads(sortie.read_text(encoding="utf-8"))["intervalles"]
    assert res["methode"]["plan_probabilites_egales"] is inscrit
    lignes = indexer(res["lignes"])
    assert statut(lignes[("25F", "L0", "fr", None)]) == voulu
    assert lignes[("25F", "L0", "globale", None)]["statut_niveaux"] is None


def test_ligne_de_commande_declaration_contredite(tmp_path):
    """Cas limite : un seul code d'une autre probabilité ; erreur du module, aucune sortie écrite."""
    fin, sortie = lancer(tmp_path, [code(i) for i in range(5)] + [code(5, pi=Fraction(1, 2))],
                         "--plan-probabilites-egales")
    assert fin.returncode == 1, fin.stderr
    assert fin.stderr.startswith("erreur : ")
    assert not sortie.exists()


# ------------------------------------------------------------------ cas 5 : 0 < pi <= 1, sinon Erreur du module
HORS_DOMAINE = ["0", "2", "-1", "1000001/1000000", "-1/1000000", True, False]


@pytest.mark.parametrize("ecriture", HORS_DOMAINE, ids=repr)
@pytest.mark.parametrize("verdict", [JUSTE, FAUX, INDECIDABLE], ids=["juste", "fausse", "indecidable"])
def test_probabilite_hors_domaine(ecriture, verdict):
    """Un seul pi invalide parmi des valides, sur un code décidé ou non : `Erreur`, et non une autre exception ni un
    résultat. `True` n'est pas la probabilité 1."""
    codes = [code(i) for i in range(5)] + [code(5, verdict, ecriture=ecriture)]
    with pytest.raises(estimation_pool.Erreur):
        mesurer(codes)


@pytest.mark.parametrize("ecriture", ["0", "2", "-1"])
def test_probabilite_hors_domaine_commune_a_tous_les_codes(ecriture):
    """Cas limite : des pi égaux et déclarés ne dispensent pas du domaine."""
    refuse([code(i, ecriture=ecriture) for i in range(5)])


@pytest.mark.parametrize("pi", [1, Fraction(999999, 10 ** 6), Fraction(1, 10 ** 12)])
def test_probabilite_aux_bords_du_domaine(pi):
    assert statut(cellule([code(i, pi=pi) for i in range(5)], plan=True)) == DECISIONNEL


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


# ------------------------------------------------------------------ propriété générale, pools tirés au sort
def tirer_pool(alea, grand):
    """Deux familles, deux langues, trois rangs ; le plus souvent une ou deux probabilités, des indécidables ; une fois
    sur quatre, une probabilité par cellule (famille, langue). `grand` : 400 codes justes, à une ou deux probabilités
    proches, pour atteindre des niveaux vrais dans des cellules des deux statuts."""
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
        codes.append(code(alea.randrange(200), verdict, alea.choice(probas), alea.choice(("25F", "11H")),
                          alea.choice(("fr", "fr", "en")), alea.randint(1, 3)))
    if not grand and alea.random() < 0.25:
        par_cellule = {(f, l): alea.choice((1, Fraction(1, 2), Fraction(1, 5)))
                       for f in ("25F", "11H") for l in ("fr", "en")}
        codes = [dict(c, pi=par_cellule[c["famille"], c["langue"]],
                      ecriture=str(Fraction(par_cellule[c["famille"], c["langue"]]))) for c in codes]
    return codes


def decides_de(codes, famille, langue, seuil):
    return [c for c in codes if c["famille"] == famille and c["verdict"] != INDECIDABLE
            and langue in (c["langue"], "globale") and (seuil is None or c["rang"] <= seuil)]


@pytest.mark.parametrize("graine", GRAINES)
def test_statut_et_niveaux_conformes_sur_pools_tires(graine):
    """Sans déclaration, pour chaque cellule : statut d'après ses codes décidés, niveaux d'après la seule borne
    recalculée. Avec déclaration : `Erreur` si et seulement si les codes tirés d'une cellule (famille, langue),
    indécidables compris, ont des pi différents ; sinon les mêmes niveaux, et « decisionnel » hors ligne globale."""
    alea = random.Random(graine)
    vus, qualifies = {}, {}
    refus = refus_indecidables = admis_entre_cellules = 0
    for essai in range(150):
        codes = tirer_pool(alea, grand=essai % 10 == 0)
        ici = "graine %d, essai %d" % (graine, essai)
        options = {"familles": ("25F", "11H"), "seuils": [1, 2]}
        lignes = mesurer(codes, **options)
        cellules = [(f, l, s) for f in options["familles"] for l in ("fr", "en", "globale") for s in (1, 2, None)]
        inegales = {(f, l, s) for f, l, s in cellules if len({c["pi"] for c in decides_de(codes, f, l, s)}) > 1}
        for (famille, systeme, langue, seuil), x in lignes.items():
            ou = "%s, %s" % (ici, (famille, systeme, langue, seuil))
            assert all(k in x for k in CHAMPS), ou
            if systeme != "L0":
                continue
            decides = decides_de(codes, famille, langue, seuil)
            egales = None if not decides else (famille, langue, seuil) not in inegales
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
        tires = {}                                       # tous les codes tirés, indécidables compris
        for c in codes:
            tires.setdefault((c["famille"], c["langue"]), set()).add(c["pi"])
        if any(len(v) > 1 for v in tires.values()):
            refus += 1
            refus_indecidables += not any(l != "globale" for _, l, _ in inegales)
            refuse(codes, **options)
            continue
        admis_entre_cellules += len(set().union(*tires.values())) > 1
        declarees = mesurer(codes, plan=True, **options)
        assert set(declarees) == set(lignes), ici
        for cle, x in declarees.items():
            ou = "%s, plan déclaré, %s" % (ici, cle)
            assert all(x[k] == lignes[cle][k] for k in ("probabilites_egales", "niveau_A", "niveau_B")), ou
            voulu = None if x["probabilites_egales"] is None or cle[2] == "globale" else "decisionnel"
            assert x["statut_niveaux"] == voulu, ou
            vus[voulu] = vus.get(voulu, 0) + 1
            qualifies[voulu] = qualifies.get(voulu, 0) + bool(x["niveau_B"])
            qualifies["indicatif"] = qualifies.get("indicatif", 0) + bool(
                lignes[cle]["statut_niveaux"] == "indicatif" and lignes[cle]["niveau_B"])
    assert min(vus.get(k, 0) for k in (None, "decisionnel", "indicatif")) > 50, vus
    assert refus > 20 and refus_indecidables > 0 and admis_entre_cellules > 0, (refus, refus_indecidables,
                                                                                admis_entre_cellules)
    assert qualifies.get("decisionnel", 0) > 0 and qualifies.get("indicatif", 0) > 0, qualifies
