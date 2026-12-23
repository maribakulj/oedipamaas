"""Fixtures : tout l'attendu est reconstruit ici depuis les sources, une fois par session."""
import collections
import json
import subprocess
import sys

import pytest

import oracle_tirage as O


@pytest.fixture(scope='session')
def exclus():
    return O.classes_non_identiques()


@pytest.fixture(scope='session')
def passe1():
    return O.lire_passe('passe1')


@pytest.fixture(scope='session')
def pop(passe1, exclus):
    return O.population(passe1, exclus[0])


@pytest.fixture(scope='session')
def pop1912():
    return O.lire_population_1912()


@pytest.fixture(scope='session')
def strate_de(pop, pop1912):
    return O.stratifier(pop[0], pop1912)


@pytest.fixture(scope='session')
def N_h(strate_de):
    return collections.Counter(strate_de.values())


@pytest.fixture(scope='session')
def allocation_independante(N_h, tmp_path_factory):
    """allouer_echantillon.py (désigné par la spécification) relancé sur MES N_h, dans un dossier temporaire."""
    d = tmp_path_factory.mktemp('allocation')
    eff = {lg: {s: n for s, n in sorted(N_h.items()) if s.startswith(lg + '|')} for lg in ('en', 'fr')}
    (d / 'effectifs.json').write_text(json.dumps({'effectifs': eff}), encoding='utf-8')
    subprocess.run([sys.executable, '-I', '-B', str(O.ALLOUER), '--effectifs', str(d / 'effectifs.json'), '--sortie', str(d / 'allocation.json'),
                    '--table', str(d / 'allocation.md'), '--objectif-fr', '0.05', '--objectif-en', '0.05', '--processus', '4'],
                   check=True, stdout=subprocess.DEVNULL, cwd=d)
    return O.lire_json(d / 'allocation.json')


@pytest.fixture(scope='session')
def n_attendus(allocation_independante, N_h):
    n = {s['strate']: s['n_h'] for d in allocation_independante['langues'].values() for s in d['strates']}
    for s in N_h:
        if s.endswith('|nouveau_E11'):      # spécification : recensée en entier
            n[s] = N_h[s]
    return n


@pytest.fixture(scope='session')
def tirage():
    return O.lire_json(O.OBJET / 'tirage.json')


@pytest.fixture(scope='session')
def cle():
    return O.lire_json(O.OBJET / 'cle_privee.json')


@pytest.fixture(scope='session')
def feuilles():
    return {(ex, lg): O.lire_json(O.OBJET / 'feuilles' / ex / (lg + '.json')) for ex in 'AB' for lg in ('fr', 'en')}


@pytest.fixture(scope='session')
def textes():
    t = {}
    for x in O.lire_jsonl(O.E11 / 'entrees' / 'commande_P-comp.jsonl'):
        assert x['id'] not in t and x['langue'] == x['id'][:2]
        t[x['id']] = x['texte']
    return t


@pytest.fixture(scope='session')
def lib():
    return O.lire_base()


@pytest.fixture(scope='session')
def hierarchie():
    return O.lire_hierarchie()


@pytest.fixture(scope='session')
def parents(hierarchie):
    return hierarchie[0]
