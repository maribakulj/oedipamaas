"""Robustesse : des entrées VALIDES (cohérentes avec la spécification) que le programme ne doit pas refuser.

Le seul intervalle principal est le Clopper-Pearson garanti (RESULTATS_V2.md § 0) ; les méthodes approchées (Korn-Graubard, Wilson) sont publiées « à titre
indicatif » (PROTOCOLE § 5). Aucune entrée cohérente ne devrait donc empêcher la publication de l'intervalle garanti.
Tests écrits d'après la spécification : un échec est un résultat à rapporter (défaut du programme, ou spécification à compléter).

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_robustesse.py
"""
import outils_spec as O


def _en(cp, rep):
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = 'fausse'


def test_estimation_HT_d_un_sous_domaine_superieure_a_son_volume_n_arrete_pas_la_mesure(tmp_path):
    """Une strate de 4 couples (2 tirés, poids 2) ; la famille « 3 » n'a qu'un couple dans la population (31A), tiré et juste : l'estimation HT du total
    des justes de ce sous-domaine vaut 2 pour un volume de 1. C'est une valeur normale de Horvitz-Thompson (le total estimé n'est pas borné par le volume).
    Le programme s'arrête pourtant (« proportion estimée hors de [0, 1] ») alors que l'intervalle garanti est défini."""
    cp = [O.couple('fr', 'f1', '31A'), O.couple('fr', 'f2', '41B'), O.couple('fr', 'f1', '41C'), O.couple('fr', 'f2', '41D')]
    rep = {O.cle_couple(cp[0]): 'juste', O.cle_couple(cp[1]): 'fausse'}
    _en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-400:]
    assert res['publiable'] is True


def test_strate_recensee_d_un_seul_couple_n_arrete_pas_la_mesure(tmp_path):
    """Une strate dont tous les couples sont tirés n'a aucune incertitude (« strate entière », allocation, planchers) ; une strate d'un seul couple
    est donc possible. La variance d'un recensement est nulle : ce n'est pas une donnée manquante."""
    cp = [O.couple('fr', 'f1', '31A'), O.couple('fr', 'f2', '31B'), O.couple('fr', 'f1', '41C', strate='S1')]       # la strate S1 n'a qu'un couple
    rep = {O.cle_couple(c): 'fausse' for c in cp}
    _en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-400:]


def test_fichier_d_etat_absent_message_prevu_et_pas_de_trace_d_exception(tmp_path):
    """Interface : code 1 avec le message « DONNÉE MANQUANTE OU INCOHÉRENTE : ... » pour une donnée absente (ici codage_preuves.jsonl de E6)."""
    cp = [O.couple('fr', 'f1', '31A'), O.couple('fr', 'f2', '31B')]
    rep = {O.cle_couple(c): 'fausse' for c in cp}
    _en(cp, rep)
    camp = O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    (camp / 'etats' / 'E6' / 'codage_preuves.jsonl').unlink()
    code, out, err, res = O.lancer_mesure(camp, tmp_path / 's')
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err and 'Traceback' not in err, err[-300:]
