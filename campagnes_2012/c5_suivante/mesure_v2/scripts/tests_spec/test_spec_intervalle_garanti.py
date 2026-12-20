"""Intervalle garanti (RESULTATS_V2.md § 0 ; PROTOCOLE § 5 révisé) : Clopper-Pearson exact par strate, simultané par la borne de Bonferroni, poids de
volume, strate sans couple tiré = [0 ; 1] comptée dans H, extension aux indécidables par la boîte sur la part de couples jugés.

Les attentes sont calculées ici, par l'implémentation indépendante outils_spec.cp_exact, et par ÉNUMÉRATION exacte de tous les échantillons de petites
populations (aucune simulation aléatoire pour la couverture).

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_intervalle_garanti.py
"""
import itertools
import random
from fractions import Fraction

import pytest

import mesurer_v2 as M
import outils_spec as O


# ------------------------------------------------------------------ constructions indépendantes
def litterale(J, F, I, Nd, alpha=0.05):
    """Spécification littérale : H strates (Nd > 0), CP exact de J_h sur J_h+F_h au niveau 1 - alpha/H, borne = somme W_h L_h, somme W_h U_h ;
    strate sans couple tiré : [0 ; 1] ; strate entièrement tirée : exacte (aucune incertitude)."""
    strates = [h for h in range(len(Nd)) if Nd[h] > 0]
    H = len(strates)
    vol = sum(Nd[h] for h in strates)
    lo = hi = 0.0
    for h in strates:
        w = Nd[h] / vol
        n = J[h] + F[h] + I[h]
        m = J[h] + F[h]
        if n == 0 or (m == 0 and n < Nd[h]):
            l, u = 0.0, 1.0
        elif n == Nd[h]:
            l = u = (J[h] / m) if m else 0.0
        else:
            l, u = O.cp_exact(J[h], m, alpha / (2 * H))
        lo += w * l
        hi += w * u
    return lo, hi


def extension_non_bornee(J, F, I, Nd, alpha=0.05):
    """Extension aux indécidables (RESULTATS § 0) : 2H intervalles de niveau 1 - alpha/(2H) (CP de J sur J+F, CP de J+F sur J+F+I), puis extremum de
    somme M_h p_h / somme M_h sur la boîte (M_h = N_h x part de jugés), par énumération des sommets de M avec p à sa borne. Sans les bornes déterministes
    (M_h >= jugés tirés, M_h <= N_h - indécidables tirés) : c'est donc un SURENSEMBLE de ce que peut publier un programme qui ajoute ces bornes."""
    strates = [h for h in range(len(Nd)) if Nd[h] > 0]
    H = len(strates)
    q = alpha / (4 * H)
    P, Mb = [], []
    for h in strates:
        N = Nd[h]
        n = J[h] + F[h] + I[h]
        m = J[h] + F[h]
        if n == 0:
            P.append((0.0, 1.0)), Mb.append((0.0, float(N)))
        elif n == N:
            p = (J[h] / m) if m else 0.0
            P.append((p, p)), Mb.append((float(m), float(m)))
        else:
            cl, cu = O.cp_exact(m, n, q)
            Mb.append((N * cl, N * cu))
            P.append((0.0, 1.0) if m == 0 else O.cp_exact(J[h], m, q))

    def extremum(pv, maxi):
        meilleur = None
        for choix in itertools.product((0, 1), repeat=H):
            M_ = [Mb[k][c] for k, c in enumerate(choix)]
            if sum(M_) <= 0:
                continue
            r = sum(a * b for a, b in zip(M_, pv)) / sum(M_)
            meilleur = r if meilleur is None else (max(meilleur, r) if maxi else min(meilleur, r))
        return meilleur
    return extremum([p[0] for p in P], False), extremum([p[1] for p in P], True)


def garanti(J, F, I, Nd, **kw):
    return M.intervalle_garanti_precision(list(J), list(F), list(I), list(Nd), **kw)


def tirage_aleatoire(rng):
    H = rng.randint(1, 4)
    Nd, J, F, I = [], [], [], []
    for _ in range(H):
        N = rng.choice((3, 8, 25, 60, 200, 1500, 20000))
        n = rng.choice((0, 1, 5, 15, 20, 40, N))
        n = min(n, N)
        j = rng.randint(0, n)
        i = rng.randint(0, n - j) if rng.random() < 0.4 else 0
        Nd.append(N), J.append(j), I.append(i), F.append(n - j - i)
    return J, F, I, Nd


# ------------------------------------------------------------------ valeurs attendues
@pytest.mark.parametrize('graine', O.graines())
def test_forme_litterale_est_somme_W_L_et_somme_W_U(graine):
    rng = random.Random(graine)
    for _ in range(60):
        J, F, I, Nd = tirage_aleatoire(rng)
        r = garanti(J, F, I, Nd)
        if r is None:
            continue
        lo, hi = litterale(J, F, I, Nd)
        assert abs(r['precision_litterale'][0] - lo) < 1e-7, (J, F, I, Nd)
        assert abs(r['precision_litterale'][1] - hi) < 1e-7, (J, F, I, Nd)
        H = sum(1 for x in Nd if x > 0)
        assert r['H'] == H
        assert abs(r['niveau_par_strate_litteral'] - (1 - 0.05 / H)) < 1e-15


@pytest.mark.parametrize('graine', O.graines())
def test_intervalle_publie_contient_la_forme_litterale_et_est_contenu_dans_l_extension_non_bornee(graine):
    rng = random.Random(graine)
    for _ in range(60):
        J, F, I, Nd = tirage_aleatoire(rng)
        r = garanti(J, F, I, Nd)
        if r is None:
            continue
        lo, hi = r['intervalle']
        ll, lh = litterale(J, F, I, Nd)
        if sum(I) == 0:       # sans indécidable la boîte contient M_h = N_h : l'intervalle contient la forme littérale (avec indécidables, M_h <= N_h - I_h peut resserrer)
            assert lo <= ll + 1e-9 and hi >= lh - 1e-9, ('doit contenir la forme littérale', J, F, I, Nd)
        el, eh = extension_non_bornee(J, F, I, Nd)
        assert lo >= max(0.0, el) - 1e-7 and hi <= min(1.0, eh) + 1e-7, ('plus large que la construction de la spécification', J, F, I, Nd, r['intervalle'], (el, eh))


def test_sans_indecidable_et_strates_toutes_jugees_la_boite_ne_depasse_pas_l_extension():
    J, F, I, Nd = [3, 1, 6], [17, 19, 24], [0, 0, 0], [1000, 400, 60]
    r = garanti(J, F, I, Nd)
    el, eh = extension_non_bornee(J, F, I, Nd)
    assert r['intervalle'][0] >= el - 1e-7 and r['intervalle'][1] <= eh + 1e-7
    assert r['intervalle'][0] <= litterale(J, F, I, Nd)[0] + 1e-9


def test_niveau_de_bonferroni_croit_avec_le_nombre_de_strates():
    # mêmes données par strate : plus de strates => niveau par strate plus exigeant => intervalle par strate plus large
    un = garanti([2], [18], [0], [1000])
    deux = garanti([2, 2], [18, 18], [0, 0], [1000, 1000])
    assert un['H'] == 1 and deux['H'] == 2
    lu, uu = litterale([2], [18], [0], [1000])
    ld, ud = litterale([2, 2], [18, 18], [0, 0], [1000, 1000])
    assert ud > uu and ld < lu                       # deux strates identiques de poids 1/2 chacune : même combinaison, niveau 1 - 0,05/2
    assert abs(deux['precision_litterale'][1] - ud) < 1e-9
    assert deux['intervalle'][1] >= un['intervalle'][1] - 1e-12


def test_alpha_plus_petit_donne_un_intervalle_plus_large():
    J, F, I, Nd = [2, 5], [18, 25], [0, 0], [3000, 800]
    a = garanti(J, F, I, Nd, alpha=0.10)['intervalle']
    b = garanti(J, F, I, Nd, alpha=0.05)['intervalle']
    c = garanti(J, F, I, Nd, alpha=0.01)['intervalle']
    assert c[0] <= b[0] <= a[0] and c[1] >= b[1] >= a[1]


# ------------------------------------------------------------------ strates particulières
def test_strate_sans_couple_tire_est_0_1_et_comptee_dans_H():
    # trois strates du domaine ; la troisième (400 couples) n'a rien de tiré
    J, F, I, Nd = [2, 1, 0], [18, 9, 0], [0, 0, 0], [1000, 100, 400]
    r = garanti(J, F, I, Nd)
    assert r['H'] == 3 and r['strates_sans_couple_tire'] == 1 and r['volume_strates_sans_couple_tire'] == 400
    assert abs(r['part_du_volume_sans_couple_tire'] - 400 / 1500) < 1e-15
    lo, hi = litterale(J, F, I, Nd)                # CP au niveau 1 - 0,05/3, borne [0 ; 1] pour la strate non tirée
    assert abs(r['precision_litterale'][0] - lo) < 1e-7 and abs(r['precision_litterale'][1] - hi) < 1e-7
    assert r['intervalle'][1] >= 400 / 1500                                  # au moins le poids de la strate non tirée en borne haute
    assert r['intervalle'][0] <= (1000 / 1500) * O.cp_exact(2, 20, 0.05 / 6)[0] + 1e-9    # la strate non tirée ne relève pas la borne basse


def test_strate_sans_couple_du_domaine_dans_la_population_n_est_pas_comptee_dans_H():
    # H = strates où le domaine a un couple dans la population : une strate de volume 0 ne compte pas
    r = garanti([2, 0], [18, 0], [0, 0], [1000, 0])
    assert r['H'] == 1 and r['strates_sans_couple_tire'] == 0
    r2 = garanti([2], [18], [0], [1000])
    assert abs(r['precision_litterale'][0] - r2['precision_litterale'][0]) < 1e-12


def test_strate_entierement_tiree_n_a_aucune_incertitude():
    r = garanti([2, 5], [8, 15], [0, 0], [10, 20])
    assert r['strates_recensees'] == 2
    exact = 7 / 30
    assert abs(r['intervalle'][0] - exact) < 1e-12 and abs(r['intervalle'][1] - exact) < 1e-12


def test_domaine_vide_pas_d_intervalle():
    assert garanti([0, 0], [0, 0], [0, 0], [0, 0]) is None
    assert M.intervalle_garanti_justes([0, 0], [0, 0], [0, 0], [0, 0]) is None


def test_incoherence_effectifs_arrete_sans_repli():
    with pytest.raises(SystemExit):
        garanti([5], [20], [0], [10])           # 25 tirés pour 10 dans la population


def test_zero_juste_grande_strate_borne_haute_au_moins_la_borne_de_la_strate_ponderee():
    # cas de l'orchestration : 20 tirés sur 51 195 couples (72 % du volume), aucun juste
    J, F, I, Nd = [0, 0], [20, 15], [0, 0], [51195, 19800]
    r = garanti(J, F, I, Nd)
    assert r['intervalle'][0] == 0.0
    w = 51195 / (51195 + 19800)
    assert r['intervalle'][1] >= w * O.cp_exact(0, 20, 0.05 / 4)[1] + (19800 / 70995) * O.cp_exact(0, 15, 0.05 / 4)[1] - 1e-9


def test_estimation_ponctuelle_etendue_et_declaree_sinon_non():
    r = garanti([0, 3], [20, 17], [0, 0], [1000, 100], p_point=0.9)
    assert r['etendu_pour_inclure_l_estimation_ponctuelle'] is True and r['intervalle'][1] >= 0.9
    r = garanti([0, 3], [20, 17], [0, 0], [1000, 100], p_point=0.05)
    assert r['etendu_pour_inclure_l_estimation_ponctuelle'] is False
    assert r['intervalle'] == garanti([0, 3], [20, 17], [0, 0], [1000, 100])['intervalle']


# ------------------------------------------------------------------ couverture exacte par énumération
def verite_precision(config):
    K = sum(c[1] for c in config)
    den = sum(c[0] - c[2] for c in config)
    return K / den if den else None


def iv_precision(J, F, I, Nd):
    r = M.intervalle_garanti_precision(J, F, I, Nd)
    return None if r is None else tuple(r['intervalle'])


def toutes_configs(Ns, ns, pas=1, Upas=None):
    """Toutes les populations (K_h justes, U_h indécidables) des strates de tailles Ns ; (N, K, U, n) par strate."""
    par_strate = []
    for N in Ns:
        par_strate.append([(N, K, U) for K in range(0, N + 1, pas) for U in (range(0, N - K + 1, Upas or pas))])
    for combo in itertools.product(*par_strate):
        cfg = [(N, K, U, n) for (N, K, U), n in zip(combo, ns)]
        if verite_precision(cfg) is not None:
            yield cfg


@pytest.mark.parametrize('Ns,ns,pas,Upas', [
    ((14,), (7,), 1, 1),                  # une strate, tirage de la moitié
    ((40,), (10,), 1, 3),                 # une strate, tirage du quart
    ((9, 7), (4, 3), 1, 1),               # deux strates
    ((20, 12), (5, 4), 3, 4),             # deux strates, grille
    ((6, 6, 5), (3, 3, 2), 2, 2),         # trois strates
    ((8, 6, 5), (3, 0, 5), 1, 2),         # une strate non tirée (n = 0) et une strate recensée (n = N)
])
def test_couverture_exacte_au_moins_95_pour_cent_pour_toute_population(Ns, ns, pas, Upas):
    pire = Fraction(1)
    cas = None
    n_cfg = 0
    for cfg in toutes_configs(Ns, ns, pas, Upas):
        n_cfg += 1
        c, n_ech, contre = O.couverture_exacte(cfg, iv_precision, verite_precision)
        if c < pire:
            pire, cas = c, (cfg, contre)
    assert n_cfg > 0
    assert pire >= Fraction(95, 100), ('couverture exacte < 95 %%', float(pire), cas)


def test_couverture_exacte_avec_indecidables_concentres_dans_une_strate():
    # les indécidables ne sont pas répartis comme les jugés : c'est le cas qui motive l'extension (RESULTATS § 0)
    pire = Fraction(1)
    for U1 in range(0, 25, 4):
        for K1 in range(0, 25 - U1 + 1, 4):
            for K2 in range(0, 13):
                cfg = [(24, K1, U1, 6), (12, K2, 0, 4)]
                c, _, contre = O.couverture_exacte(cfg, iv_precision, verite_precision)
                pire = min(pire, c)
                assert c >= Fraction(95, 100), (cfg, float(c), contre)


def verite_justes(config):
    return sum(c[1] for c in config)


def iv_justes(J, F, I, Nd):
    r = M.intervalle_garanti_justes(J, F, I, Nd)
    return None if r is None else tuple(r['intervalle'])


@pytest.mark.parametrize('Ns,ns', [((14,), (6,)), ((9, 7), (4, 3)), ((30,), (8,))])
def test_couverture_exacte_des_justes_totaux_au_moins_95_pour_cent(Ns, ns):
    for cfg in (list(itertools.product(*[[(N, K, U) for K in range(N + 1) for U in range(N - K + 1)] for N in Ns]))[::7]):
        config = [(N, K, U, n) for (N, K, U), n in zip(cfg, ns)]
        c, _, contre = O.couverture_exacte(config, iv_justes, verite_justes)
        assert c >= Fraction(95, 100), (config, float(c), contre)


def test_estimation_HT_toujours_dans_l_intervalle_sur_toute_la_population_enumeree():
    """Critère de validation (§ 5) : l'estimation ponctuelle est toujours dans l'intervalle, sans extension (tous les échantillons de petites populations)."""
    for Ns, ns in [((14,), (7,)), ((9, 7), (4, 3)), ((6, 5, 4), (3, 2, 2)), ((20, 10), (6, 0))]:
        for cfg in toutes_configs(Ns, ns, 1 if len(Ns) < 3 else 2, 1 if len(Ns) < 3 else 2):
            Nd = [c[0] for c in cfg]
            listes = [list(O.echantillons_strate(*c)) for c in cfg]
            for combo in itertools.product(*listes):
                J = [c[0][0] for c in combo]
                F = [c[0][1] for c in combo]
                I = [c[0][2] for c in combo]
                den = sum(N / n * (j + f) for N, j, f, (_, _, _, n) in zip(Nd, J, F, cfg) if n)
                if den == 0:
                    continue
                p = sum(N / n * j for N, j, (_, _, _, n) in zip(Nd, J, cfg) if n) / den
                lo, hi = M.intervalle_garanti_precision(J, F, I, Nd)['intervalle']
                assert lo - 1e-12 <= p <= hi + 1e-12, (cfg, J, F, I, p, lo, hi)


# ------------------------------------------------------------------ justes totaux (justes par texte)
@pytest.mark.parametrize('graine', O.graines())
def test_justes_totaux_contenus_dans_la_construction_independante(graine):
    """Justes du domaine : CP de J_h sur n_h = J+F+I au niveau 1 - alpha/H, somme N_h L_h, somme N_h U_h (le programme peut resserrer par les bornes déterministes)."""
    rng = random.Random(graine)
    for _ in range(60):
        J, F, I, Nd = tirage_aleatoire(rng)
        r = M.intervalle_garanti_justes(J, F, I, Nd)
        if r is None:
            continue
        strates = [h for h in range(len(Nd)) if Nd[h] > 0]
        H = len(strates)
        lo = hi = 0.0
        for h in strates:
            n = J[h] + F[h] + I[h]
            if n == 0:
                hi += Nd[h]
            elif n == Nd[h]:
                lo += J[h]
                hi += J[h]
            else:
                a, b = O.cp_exact(J[h], n, 0.05 / (2 * H))
                lo += Nd[h] * a
                hi += Nd[h] * b
        assert r['intervalle'][0] >= lo - 1e-6 and r['intervalle'][1] <= hi + 1e-6, (J, F, I, Nd, r['intervalle'], (lo, hi))
        assert r['intervalle'][0] >= sum(J) - 1e-9                       # au moins les justes tirés
        assert r['intervalle'][1] <= sum(Nd) - sum(F) - sum(I) + 1e-9      # au plus ce qui reste en dehors des non-justes tirés
        assert r['H'] == H


@pytest.mark.parametrize('graine', O.graines())
def test_justes_totaux_egaux_a_la_construction_independante_avec_bornes_deterministes(graine):
    """Justes du domaine (RESULTATS § 0 : « Clopper-Pearson simultané de la proportion de justes parmi les couples du domaine, niveau 1 - 0,05/H ») avec les
    bornes déterministes de LISEZMOI (au moins les justes tirés, au plus N_h moins les non-justes tirés ; strate non tirée : [0 ; N_h] ; strate recensée : exacte)."""
    rng = random.Random(graine)
    for _ in range(80):
        J, F, I, Nd = tirage_aleatoire(rng)
        r = M.intervalle_garanti_justes(J, F, I, Nd)
        if r is None:
            continue
        strates = [h for h in range(len(Nd)) if Nd[h] > 0]
        H = len(strates)
        lo = hi = 0.0
        for h in strates:
            n = J[h] + F[h] + I[h]
            if n == 0:
                hi += Nd[h]
            elif n == Nd[h]:
                lo += J[h]
                hi += J[h]
            else:
                a, b = O.cp_exact(J[h], n, 0.05 / (2 * H))
                lo += max(Nd[h] * a, J[h])
                hi += min(Nd[h] * b, Nd[h] - (n - J[h]))
        assert abs(r['intervalle'][0] - lo) < 1e-6 and abs(r['intervalle'][1] - hi) < 1e-6, (J, F, I, Nd, r['intervalle'], (lo, hi))
        assert abs(r['niveau_par_strate'] - (1 - 0.05 / H)) < 1e-15
