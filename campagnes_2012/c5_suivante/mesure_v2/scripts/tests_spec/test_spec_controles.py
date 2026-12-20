"""§ 8 : contrôles de cohérence bloquants. Chaque contrôle doit bloquer (code de sortie non nul, message) sur une entrée fabriquée qui le viole,
et laisser passer l'entrée saine (cas positif). Les contrôles 2, 3 et 4 ne portent que sur des grandeurs calculées : leur violation s'obtient en
appelant la fonction de contrôle avec des valeurs fabriquées (aucune entrée du programme ne peut les violer).

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_controles.py
"""
import json
import pathlib
import shutil

import numpy as np
import pytest

import mesurer_v2 as M
import outils_spec as O

GARDES = [('31A', 'f1', 'juste'), ('31B', 'f2', 'juste'), ('31C', 'f3', 'fausse'), ('41A', 'f1', 'juste')]
RETIRES = [('73D82', 'f1', 'fausse'), ('45A1', 'f1', 'juste'), ('52B', 'f3', 'fausse')]
AJOUTES = [('73D83', 'f1', 'juste'), ('52C', 'f3', 'fausse')]


def base(racine):
    """Campagne saine : retourne le chemin de la campagne. Les retirés et les ajoutés sont recensés ; la strate des gardés est tirée à 3 couples sur 4
    (le couple 41A n'est pas tiré), pour que les poids ne soient pas tous égaux à 1."""
    cp, rep = [], {}
    for lot, sig in ((GARDES, '11111111'), (RETIRES, '10000000'), (AJOUTES, '01111111')):
        for n, f, v in lot:
            c = O.couple('fr', f, n, sig=sig)
            cp.append(c)
            if n != '41A':
                rep[O.cle_couple(c)] = v
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = ('juste', 'fausse', 'juste')[j]
    return O.fabriquer_campagne(pathlib.Path(racine) / 'c', cp, rep)


def lire(p):
    return json.loads(pathlib.Path(p).read_text(encoding='utf-8'))


def ecrire(p, o):
    pathlib.Path(p).write_text(json.dumps(o, ensure_ascii=False), encoding='utf-8')


def lancer(camp, tmp_path, *args):
    return O.lancer_mesure(camp, tmp_path / 's', *args)


def assert_bloque(resultat, numero):
    code, out, err, res = resultat
    assert code == 2, (code, err[-500:])
    assert 'CONTRÔLE %d ÉCHEC' % numero in err, err[-800:]
    assert res is not None and res['publiable'] is False
    assert res['controles'][str(numero)]['ok'] is False and res['controles'][str(numero)]['message']


def test_entree_saine_passe_les_six_controles(tmp_path):
    code, out, err, res = lancer(base(tmp_path), tmp_path)
    assert code == 0, err
    assert res['publiable'] is True and all(res['controles'][str(i)]['ok'] for i in range(1, 7))


# ---------------------------------------------------------------- contrôle 1
def test_controle_1_couple_manquant_dans_un_etat(tmp_path):
    camp = base(tmp_path)
    f = camp / 'etats' / 'E3' / 'couples.jsonl'
    lignes = f.read_text(encoding='utf-8').splitlines()
    f.write_text('\n'.join(lignes[1:]) + '\n', encoding='utf-8')               # un couple de la population disparaît de E3
    assert_bloque(lancer(camp, tmp_path), 1)


def test_controle_1_couple_hors_population(tmp_path):
    camp = base(tmp_path)
    f = camp / 'etats' / 'E5' / 'couples.jsonl'
    with open(f, 'a', encoding='utf-8') as fh:
        fh.write(json.dumps({'langue': 'fr', 'fiche': 'f1', 'type_de_texte': 'positif', 'notation': '99Z', 'statut': 'conclu', 'nombre_hypotheses': 1, 's1_b2': False}) + '\n')
    assert_bloque(lancer(camp, tmp_path), 1)


def test_controle_1_signature_de_la_population_en_desaccord_avec_un_etat(tmp_path):
    camp = base(tmp_path)
    f = camp / 'echantillon' / 'population.jsonl'
    lignes = [json.loads(l) for l in f.read_text(encoding='utf-8').splitlines()]
    lignes[0]['signature'] = '11110111'                                        # la population dit « absent de E4 », couples.jsonl de E4 le contient
    f.write_text(''.join(json.dumps(l) + '\n' for l in lignes), encoding='utf-8')
    code, out, err, res = lancer(camp, tmp_path)
    assert code != 0 and ('CONTRÔLE' in err or 'DONNÉE MANQUANTE' in err), err[-500:]


def test_controle_1_somme_des_effectifs_de_strates_differente_de_la_population(tmp_path):
    camp = base(tmp_path)
    ref = lire(camp / 'reference.json')
    cle = lire(camp / 'echantillon' / 'cle.json')
    for i, v in cle.items():
        if v['cellule'].startswith('fr|commun|S2|11111111'):
            ref[i]['reponse'] = 'fausse'                       # aucun juste dans cette strate : pas d'estimation hors de [0, 1] avant le contrôle
            v['N_cellule'] += 1                                # N_h = 5 pour une strate de 4 couples : Σ N_h != taille de la population
            v['poids'] = v['N_cellule'] / v['n_cellule']
    ecrire(camp / 'reference.json', ref)
    ecrire(camp / 'echantillon' / 'cle.json', cle)
    code, out, err, res = lancer(camp, tmp_path)
    assert code != 0 and 'CONTRÔLE' in err, err[-500:]
    assert res is not None and res['publiable'] is False and res['controles']['1']['ok'] is False


# ---------------------------------------------------------------- contrôle 5
def test_controle_5_jugement_sur_un_couple_non_tire(tmp_path):
    camp = base(tmp_path)
    ref = lire(camp / 'reference.json')
    ref['p9999'] = {'reponse': 'juste'}                                        # identifiant absent de la clé de tirage
    ecrire(camp / 'reference.json', ref)
    assert_bloque(lancer(camp, tmp_path), 5)


def test_controle_5_couple_tire_hors_de_sa_strate(tmp_path):
    camp = base(tmp_path)
    cle = lire(camp / 'echantillon' / 'cle.json')
    ref = lire(camp / 'reference.json')
    g = next(i for i in sorted(cle) if cle[i]['cellule'].startswith('fr|commun|S2|11111111') and ref[i]['reponse'] == 'fausse')
    r = next(i for i in sorted(cle) if cle[i]['cellule'].startswith('fr|commun|S2|10000000') and ref[i]['reponse'] == 'fausse')
    cle[g]['cellule'], cle[r]['cellule'] = cle[r]['cellule'], cle[g]['cellule']          # deux couples tirés rangés dans la strate de l'autre : effectifs par strate inchangés
    ecrire(camp / 'echantillon' / 'cle.json', cle)
    code, out, err, res = lancer(camp, tmp_path)
    assert code != 0 and 'CONTRÔLE' in err, err[-500:]
    assert res['publiable'] is False


def test_controle_5_poids_different_de_N_sur_n(tmp_path):
    camp = base(tmp_path)
    cle = lire(camp / 'echantillon' / 'cle.json')
    k = sorted(cle)[0]
    cle[k]['poids'] = cle[k]['poids'] * 2
    ecrire(camp / 'echantillon' / 'cle.json', cle)
    assert_bloque(lancer(camp, tmp_path), 5)


# ---------------------------------------------------------------- contrôle 6
def etats_ablation(camp, dest, modif=None):
    """Copie de couples.jsonl de E7 dans dest (répertoire d'état d'une ablation), éventuellement modifiée."""
    dest.mkdir(parents=True, exist_ok=True)
    lignes = (camp / 'etats' / 'E7' / 'couples.jsonl').read_text(encoding='utf-8').splitlines()
    if modif:
        lignes = modif(lignes)
    (dest / 'couples.jsonl').write_text('\n'.join(lignes) + '\n', encoding='utf-8')
    return dest


def test_controle_6_ablation_identique_passe(tmp_path):
    camp = base(tmp_path)
    abl = etats_ablation(camp, tmp_path / 'abl')
    code, out, err, res = lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (abl, camp / 'etats' / 'E7'))
    assert code == 0, err
    assert res['controles']['6']['ok'] is True and res['controles']['6']['statut'] == 'verifie'


def test_controle_6_ablation_dans_un_autre_ordre_et_clefs_permutees_passe(tmp_path):
    # normalisation (§ 11) : l'ordre des lignes et l'ordre des clés ne comptent pas
    camp = base(tmp_path)
    def modif(l):
        out = []
        for x in reversed(l):
            d = json.loads(x)
            out.append(json.dumps(dict(reversed(list(d.items()))), ensure_ascii=False))
        return out
    abl = etats_ablation(camp, tmp_path / 'abl', modif)
    code, out, err, res = lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (abl, camp / 'etats' / 'E7'))
    assert code == 0, err


def test_controle_6_un_couple_en_moins_bloque(tmp_path):
    camp = base(tmp_path)
    abl = etats_ablation(camp, tmp_path / 'abl', lambda l: l[1:])
    assert_bloque(lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (abl, camp / 'etats' / 'E7')), 6)


def test_controle_6_un_statut_different_bloque(tmp_path):
    camp = base(tmp_path)
    def modif(l):
        d = json.loads(l[0])
        d['statut'] = 'autre'
        return [json.dumps(d)] + l[1:]
    abl = etats_ablation(camp, tmp_path / 'abl', modif)
    assert_bloque(lancer(camp, tmp_path, '--ablation', 'E9=%s:%s' % (abl, camp / 'etats' / 'E7')), 6)


def test_controle_6_un_nombre_d_hypotheses_different_bloque(tmp_path):
    camp = base(tmp_path)
    def modif(l):
        d = json.loads(l[-1])
        d['nombre_hypotheses'] += 1
        return l[:-1] + [json.dumps(d)]
    abl = etats_ablation(camp, tmp_path / 'abl', modif)
    assert_bloque(lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (abl, camp / 'etats' / 'E7')), 6)


def test_controle_6_une_seule_ablation_fausse_parmi_deux_bloque(tmp_path):
    camp = base(tmp_path)
    bon = etats_ablation(camp, tmp_path / 'ok')
    mauvais = etats_ablation(camp, tmp_path / 'ko', lambda l: l[:-1])
    ref = camp / 'etats' / 'E7'
    assert_bloque(lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (bon, ref), '--ablation', 'E9=%s:%s' % (mauvais, ref)), 6)


def test_controle_6_repertoire_d_ablation_absent_bloque(tmp_path):
    camp = base(tmp_path)
    code, out, err, res = lancer(camp, tmp_path, '--ablation', 'E8=%s:%s' % (tmp_path / 'nexiste_pas', camp / 'etats' / 'E7'))
    assert code != 0 and 'CONTRÔLE 6' in err


def test_controle_6_syntaxe_invalide_bloque(tmp_path):
    camp = base(tmp_path)
    code, out, err, res = lancer(camp, tmp_path, '--ablation', 'sans_separateur')
    assert code != 0 and ('CONTRÔLE 6' in err or 'usage' in err.lower())


# ---------------------------------------------------------------- contrôles 2, 3 et 4 : fonctions de contrôle, valeurs fabriquées
def ident(J_S=10.0, J_ret=4.0, J_ajo=3.0, N_S=20.0, N_ret=6.0, N_ajo=5.0):
    return {'J_S': J_S, 'J_retires': J_ret, 'J_ajoutes': J_ajo, 'J_Sprime': J_S - J_ret + J_ajo,
            'N_S': N_S, 'N_retires': N_ret, 'N_ajoutes': N_ajo, 'N_Sprime': N_S - N_ret + N_ajo,
            'ecart_J': 0.0, 'ecart_N': 0.0, 'ecart_volume_exact': 0}


def trans(**kw):
    ic = ident()
    somme = kw.pop('somme', 0.0)
    ic.update(kw)
    return {'fr': {'E0->E1': {'identite_comptable': ic, 'somme_des_parts_moins_delta_P': somme}}}


def test_controle_3_identite_comptable_saine_passe():
    assert M.controle_3(trans())['ok'] is True


@pytest.mark.parametrize('modif', [
    {'J_Sprime': 10.0},                 # J(S') != J(S) - J_retirés + J_ajoutés alors que l'écart déclaré est nul : le contrôle doit recalculer
    {'N_Sprime': 21.0},
    {'ecart_J': 1.0}, {'ecart_N': -2.0}, {'ecart_volume_exact': 3},
    {'somme': 1e-6},                    # la somme des deux parts de Shapley n'est pas ΔP
])
def test_controle_3_identite_comptable_violee_bloque(modif):
    r = M.controle_3(trans(**modif))
    assert r['ok'] is False and r['message']


def test_controle_3_limite_ecart_a_l_arrondi_flottant_passe():
    assert M.controle_3(trans(ecart_J=1e-13, ecart_N=-1e-13, somme=1e-15))['ok'] is True


def registre_bootstrap(Pb, point):
    Pb = np.asarray(Pb, dtype=float)
    Jr = Pb * 1000.0
    Fr = (1.0 - Pb) * 1000.0
    return {'dom_x': {'Jr': Jr, 'Fr': Fr, 'h': {'P': point}}}


def test_controle_4_moyenne_des_repliques_proche_de_l_estimation_passe():
    rng = np.random.default_rng(3)
    Pb = rng.normal(0.5, 0.05, 4000).clip(0.01, 0.99)
    assert M.controle_4(registre_bootstrap(Pb, 0.5))['ok'] is True


def test_controle_4_moyenne_des_repliques_loin_de_l_estimation_bloque():
    rng = np.random.default_rng(3)
    Pb = rng.normal(0.5, 0.05, 4000).clip(0.01, 0.99)              # demi-largeur ~ 0,098 ; l'estimation 0,75 en est à 0,25
    r = M.controle_4(registre_bootstrap(Pb, 0.75))
    assert r['ok'] is False and r['message'] and r['nb_echecs'] == 1


def test_controle_4_limite_ecart_juste_sous_la_demi_largeur_passe_et_juste_au_dessus_bloque():
    Pb = np.array([0.4] * 2000 + [0.6] * 2000)                     # moyenne 0,5 ; quantiles 2,5 % et 97,5 % : 0,4 et 0,6 ; demi-largeur 0,1
    assert M.controle_4(registre_bootstrap(Pb, 0.5 + 0.099))['ok'] is True
    assert M.controle_4(registre_bootstrap(Pb, 0.5 + 0.101))['ok'] is False


def test_controle_2_somme_par_texte_et_estimation_d_ensemble(tmp_path):
    camp = base(tmp_path)
    D = M.Donnees(camp)
    D.lire_natures(camp / 'etats')
    mot = M.Moteur(D, 10, 10)
    plan = M.Plan(D)
    dom = plan.etat('C', 7, 0)
    h = mot.ht(dom)
    assert M.controle_2(D, mot, {dom.nom: {'dom': dom, 'h': dict(h)}})['ok'] is True
    h_faux = dict(h)
    h_faux['Jhat'] = h['Jhat'] + 0.5                      # une seconde définition des justes, qui diffère de la somme par texte
    r = M.controle_2(D, mot, {dom.nom: {'dom': dom, 'h': h_faux}})
    assert r['ok'] is False and r['message']
    h_arrondi = dict(h)
    h_arrondi['Jhat'] = h['Jhat'] * (1 + 1e-13)           # limite : écart à l'arrondi flottant près
    assert M.controle_2(D, mot, {dom.nom: {'dom': dom, 'h': h_arrondi}})['ok'] is True


# ---------------------------------------------------------------- données manquantes ou incohérentes : arrêt par le message prévu, code 1, aucun repli
@pytest.mark.parametrize('chemin', [
    'echantillon/population.jsonl', 'echantillon/cle.json', 'echantillon/tirage.json', 'reference.json', 'etats/textes/textes.json',
    'etats/E3/couples.jsonl', 'etats/E6/codage_preuves.jsonl', 'etats/E7_pref/textes_exclus.json', 'etats/E7_lex/filtre_a_lex.jsonl',
])
def test_fichier_d_entree_absent_arret_code_1(tmp_path, chemin):
    camp = base(tmp_path)
    (camp / chemin).unlink()
    code, out, err, res = lancer(camp, tmp_path)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err and 'Traceback' not in err, err[-500:]
    assert res is None                                    # aucun résultat partiel publié


def test_reponse_inconnue_arret_code_1(tmp_path):
    camp = base(tmp_path)
    ref = lire(camp / 'reference.json')
    ref[sorted(ref)[0]]['reponse'] = 'peut-etre'
    ecrire(camp / 'reference.json', ref)
    code, out, err, res = lancer(camp, tmp_path)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err


def test_jugement_manquant_pour_un_couple_tire_arret_code_1(tmp_path):
    camp = base(tmp_path)
    ref = lire(camp / 'reference.json')
    del ref[sorted(ref)[0]]
    ecrire(camp / 'reference.json', ref)
    code, out, err, res = lancer(camp, tmp_path)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err


def test_couple_en_double_dans_la_population_arret_code_1(tmp_path):
    camp = base(tmp_path)
    f = camp / 'echantillon' / 'population.jsonl'
    lignes = f.read_text(encoding='utf-8').splitlines()
    f.write_text('\n'.join(lignes + [lignes[0]]) + '\n', encoding='utf-8')
    code, out, err, res = lancer(camp, tmp_path)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err


def test_nombre_tire_du_manifeste_different_arret_code_1(tmp_path):
    camp = base(tmp_path)
    ecrire(camp / 'echantillon' / 'tirage.json', {'nombre_tire': 999})
    code, out, err, res = lancer(camp, tmp_path)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err
