"""Propriétés 7 et 8 : reproductibilité (empreintes, relance dans une copie) et caractère aléatoire du tirage dans les grandes strates."""
import collections
import hashlib
import math
import random
import subprocess
import sys

import pytest

import oracle_tirage as O

SEUIL_P = 1e-3
FEUILLES = ['feuilles/%s/%s.%s' % (ex, lg, x) for ex in 'AB' for lg in ('fr', 'en') for x in ('json', 'md')]


def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def _verifier(dossier):
    return subprocess.run(['sha256sum', '-c', '--quiet', 'SHA256SUMS'], cwd=dossier, capture_output=True, text=True)


# --------------------------------------------------------------- 7. reproductibilité
@pytest.mark.parametrize('sous', ['.', 'tirage_v1_avec_reemploi'])
def test_sha256sums(sous):
    r = _verifier(O.OBJET / sous)
    assert r.returncode == 0, r.stdout + r.stderr


def test_negatif_sha256sums_voit_une_alteration(tmp_path):
    (tmp_path / 'f').write_text('a')
    (tmp_path / 'SHA256SUMS').write_text('%s  f\n' % sha(tmp_path / 'f'))
    assert _verifier(tmp_path).returncode == 0
    (tmp_path / 'f').write_text('b')
    assert _verifier(tmp_path).returncode != 0


def test_limite_tous_les_fichiers_livres_sont_couverts():
    listes = {l.split('  ', 1)[1] for l in (O.OBJET / 'SHA256SUMS').read_text().splitlines()}
    presents = {str(p.relative_to(O.OBJET)) for p in O.OBJET.rglob('*') if p.is_file()}
    presents = {p for p in presents if not p.startswith(('tests_spec/', 'tirage_v1_avec_reemploi/')) and '__pycache__' not in p}
    assert sorted(presents - listes - {'SHA256SUMS'}) == []


def test_manifeste_entrees_et_sorties():
    m = O.lire_json(O.OBJET / 'MANIFESTE.json')
    assert {f: h for f, h in m['sorties_sha256'].items() if sha(O.OBJET / f) != h} == {}
    assert {f: h for f, h in m['entrees_sha256'].items() if sha(f) != h} == {}
    assert m['script_sha256'] == sha(O.OBJET / 'scripts' / 'tirer_precision_e11.py')
    assert m['graine'] == O.GRAINE_TIRAGE


def test_relance_dans_une_copie_octet_pour_octet(tmp_path):
    copie = tmp_path / 'sortie'
    subprocess.run([sys.executable, '-I', '-B', str(O.OBJET / 'scripts' / 'tirer_precision_e11.py'), '--sortie', str(copie)],
                   check=True, stdout=subprocess.DEVNULL)
    a, b = O.lire_json(copie / 'allocation.json'), O.lire_json(O.OBJET / 'allocation.json')
    # seul champ qui porte le dossier de sortie par construction
    assert a.pop('source_des_effectifs') == str(copie / 'effectifs.json') and b.pop('source_des_effectifs') == str(O.OBJET / 'effectifs.json')
    assert a == b
    noms = ['population_e11.jsonl', 'effectifs.json', 'allocation.md', 'tirage.json', 'cle_privee.json', 'exclusions.json',
            'notations_tirees.txt', 'parents.tsv', 'controle_format.json', 'LISEZMOI.md'] + FEUILLES
    assert [n for n in noms if (copie / n).read_bytes() != (O.OBJET / n).read_bytes()] == []


# --------------------------------------------------------------- 8. représentativité dans les grandes strates
def _categories(k, statut):
    return {'texte': (k[1], k[3]), 'type': k[3], 'statut': statut, 'classe_iconclass': k[2][0]}


def _valeurs_p(tires, strate_de, pop, rng):
    membres = collections.defaultdict(list)
    for k, s in strate_de.items():
        membres[s].append(k)
    p = {}
    for s, m in sorted(membres.items()):
        m.sort(key=lambda k: (k[1], k[3], k[2]))
        idx = [i for i, k in enumerate(m) if k in tires]
        if len(m) < 300 or len(idx) == len(m):
            continue
        for nom in ('texte', 'type', 'statut', 'classe_iconclass'):
            v = O.p_representativite([_categories(k, pop[0][k])[nom] for k in m], idx, rng)
            if v is not None:
                p[(s, nom)] = v
        # rang moyen des tirés dans l'ordre canonique (loi normale, correction de population finie)
        N, n = len(m), len(idx)
        z = (sum(idx) / n - (N - 1) / 2) / ((N * N - 1) / 12 / n * (N - n) / (N - 1)) ** 0.5
        p[(s, 'rang_moyen')] = math.erfc(abs(z) / 2 ** 0.5)
    return p


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
def test_representativite_des_grandes_strates(graine, tirage, strate_de, pop):
    p = _valeurs_p({O.couple(t) for t in tirage['tirage']}, strate_de, pop, random.Random(graine))
    print('\n'.join('%s %s p=%.4f' % (s, n, v) for (s, n), v in sorted(p.items())))
    assert len(p) >= 30
    assert {k: v for k, v in p.items() if v < SEUIL_P} == {}


def test_negatif_tirage_des_premiers_couples_detecte(tirage, strate_de, pop):
    n = collections.Counter(t['strate'] for t in tirage['tirage'])
    membres = collections.defaultdict(list)
    for k, s in strate_de.items():
        membres[s].append(k)
    biaise = {k for s, m in membres.items() for k in sorted(m, key=lambda k: (k[1], k[3], k[2]))[:n[s]]}
    p = _valeurs_p(biaise, strate_de, pop, random.Random(O.GRAINE_FIXE))
    s = 'fr|commun|S2|11111111|pr0lx0'
    assert p[(s, 'texte')] < SEUIL_P or p[(s, 'rang_moyen')] < SEUIL_P
    assert p[(s, 'rang_moyen')] < SEUIL_P


def test_limite_une_seule_categorie():
    assert O.p_representativite(['a'] * 100, list(range(10)), random.Random(0), reps=9) is None
