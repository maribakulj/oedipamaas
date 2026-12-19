"""Clés : la clé v1 de kit/cles.py égale `normaliser_nom/2` du moteur (appelé par swipl) ; propriétés de la clé v2 proposée (non adoptée)."""
import csv
import os
import subprocess

import pytest

import cles
from conftest import AGREG, MOTEUR_CLES, NOMS_PROPRES

ENV = dict(os.environ, LC_ALL='C.UTF-8')


def hexa(nom):
    return ' '.join(f'{ord(c):x}' for c in nom) if nom else '-'


def deshexa(h):
    return '' if h == '-' else ''.join(chr(int(x, 16)) for x in h.split(' '))


def moteur(noms):
    """normaliser_nom/2 du moteur, un appel Prolog pour tout le lot (noms transmis en points de code : aucune perte d'encodage)"""
    entree = '\n'.join(hexa(n) for n in noms) + '\n'
    r = subprocess.run(['swipl', '-q', MOTEUR_CLES, '--', NOMS_PROPRES], input=entree.encode('ascii'), capture_output=True, env=ENV, timeout=900)
    assert r.returncode == 0, r.stderr.decode('utf-8', 'replace')[:500]
    sortie = r.stdout.decode('ascii').split('\n')
    assert sortie[-1] == ''
    sortie = sortie[:-1]
    assert len(sortie) == len(noms)
    return [deshexa(x) for x in sortie]


def v1_du_17_12(s):
    """normaliser_nom de frequences_banc.py (chaîne du 17/12), recopié : le même pli, puis les capitales, puis les espaces"""
    acc = dict(zip("éèêëàâîïôöùûüçÉÈÀÇ", "eeeeaaiioouuucEEAC"))
    return ' '.join(''.join(acc.get(c, c) for c in s).upper().split())


NOMS_A_LA_MAIN = [
    'Joseph', "Joseph d'Arimathie", 'Joseph d\u2019Arimathie', 'JOSEPH OF ARIMATHAEA', 'Jean-Baptiste', 'JEAN BAPTISTE', 'Marie-Madeleine', 'Jérôme', 'JÉRÔME', 'jérôme',
    'Œdipe', 'Pâris', 'PÂRIS', 'Paris', 'Île-de-France', 'Ærøskøbing', 'Gaspard', 'Melchiore', 'Balthazar', 'Balthasar', 'Rois Mages', 'rois  mages ',
    '\tTrois\u00a0Rois\u2003Mages\n', 'Jésus; ', 'Sæckingen', 'Peñafort', 'Münchhausen', 'Straße', 'ǆ ﬁ ŉ', 'ÉMILE ZOLA', 'Émile Zola', 'İstanbul', 'ıſ', 'a\u001cb', 'a\u0085b',
    '', ' ', 'x', 'Çà et là', 'François-Xavier', 'Hermann-Joseph de Steinfeld', 'Saül', 'Léandre', 'Vénus', 'Leucothoë', 'Ἀθηνᾶ', 'Ελένη', 'Москва', 'ᾀ', 'ᾳ',
]


def test_v1_identique_au_moteur_sur_noms_choisis():
    assert [cles.cle_v1(n) for n in NOMS_A_LA_MAIN] == moteur(NOMS_A_LA_MAIN)


def test_v1_identique_au_moteur_sur_cles_de_la_base_et_variantes_de_casse():
    """un échantillon déterministe (un nom sur 7) des clés de la base, et trois graphies de chacun : clé, minuscules, initiales"""
    with open(AGREG, encoding='utf-8', newline='') as f:
        toutes = sorted({r['cle'] for r in csv.DictReader(f, delimiter='\t')})
    noms = []
    for k in toutes[::7]:
        noms += [k, k.lower(), k.title()]
    assert len(noms) > 2000
    attendu = moteur(noms)
    obtenu = [cles.cle_v1(n) for n in noms]
    assert obtenu == attendu
    assert [v1_du_17_12(n) for n in noms] == attendu       # la fonction du 17/12 donne la même clé sur cet échantillon


def test_v1_identique_au_moteur_sur_tous_les_points_de_code():
    """chaque point de code Unicode (hors substituts), seul, au milieu d'un nom, et en tête/queue pour les espaces.
    Seules différences admises : un caractère dont la majuscule n'existe pas dans la base Unicode de Python (version plus ancienne que celle
    du moteur) ; le test les exige explicitement bornées à ce cas."""
    import unicodedata
    cps = [c for c in range(1, 0x110000) if not 0xD800 <= c <= 0xDFFF]
    noms = [chr(0x41) + chr(c) + chr(0x42) for c in cps]
    attendu = moteur(noms)
    ecarts = []
    for c, nom, att in zip(cps, noms, attendu):
        if cles.cle_v1(nom) != att:
            ecarts.append((c, att))
    for c, att in ecarts:
        cible = att[1:-1] if len(att) == 3 else None
        assert cible is not None and len(cible) == 1 and unicodedata.category(cible) == 'Cn', \
            f"écart non admis au point de code U+{c:04X} : le moteur donne {hexa(att)}"
    assert len(ecarts) < 100


@pytest.mark.parametrize('nom', [' ', '\t', '\u00a0', '\u2003', '\u3000', '\u0085', '\u2028', '\u001c'])
def test_v1_espaces_en_tete_et_en_queue_comme_le_moteur(nom):
    noms = [nom + 'x', 'x' + nom, nom + 'x' + nom + 'y' + nom]
    assert [cles.cle_v1(n) for n in noms] == moteur(noms)


# --- clé v2 : PROPOSITION NON ADOPTÉE (DIAGNOSTIC.md § 2.4 A1 et § 5.3 N1) --------------------------------------------------------------------------

@pytest.mark.parametrize('nom, v1, v2', [
    ('Jean-Baptiste', 'JEAN-BAPTISTE', 'JEAN BAPTISTE'),
    ('Marie\u2011Madeleine', 'MARIE\u2011MADELEINE', 'MARIE MADELEINE'),
    ('Joseph d\u2019Arimathie', 'JOSEPH D\u2019ARIMATHIE', "JOSEPH D'ARIMATHIE"),
    ('JÉRÔME', 'JERÔME', 'JEROME'),
    ('Jérôme', 'JEROME', 'JEROME'),
    ('Œdipe', 'ŒDIPE', 'OEDIPE'),
    ('Pâris', 'PARIS', 'PARIS'),
    ('PÂRIS', 'PÂRIS', 'PARIS'),
    ('Île', 'ÎLE', 'ILE'),
    ('Rois – Mages', 'ROIS – MAGES', 'ROIS MAGES'),
    ('Joseph', 'JOSEPH', 'JOSEPH'),
])
def test_v2_exemples_du_diagnostic(nom, v1, v2):
    assert cles.cle_v1(nom) == v1
    assert cles.cle_v2(nom) == v2


def test_v2_idempotente_et_replie_v1():
    for n in NOMS_A_LA_MAIN:
        k = cles.cle_v2(n)
        assert cles.cle_v2(k) == k
    for n in ['Jean-Baptiste', 'JÉRÔME', 'Œdipe', 'Pâris', 'Joseph d\u2019Arimathie']:
        assert cles.cle_v2(cles.cle_v1(n)) == cles.cle_v2(n)      # passer par v1 puis v2 ne change pas v2


def test_v2_ne_change_pas_une_cle_ascii_sans_tiret_ni_apostrophe_typographique():
    with open(AGREG, encoding='utf-8', newline='') as f:
        toutes = sorted({r['cle'] for r in csv.DictReader(f, delimiter='\t')})
    for k in toutes:
        if k.isascii() and '-' not in k:
            assert cles.cle_v2(k) == cles.cle_v1(k), k


def test_cli_cles_sortie_tsv():
    r = subprocess.run(['python3', '-I', os.path.join(os.path.dirname(MOTEUR_CLES), '..', 'kit', 'cles.py'), 'Jean-Baptiste', 'Joseph'],
                       capture_output=True, text=True, env=ENV)
    assert r.returncode == 0
    assert r.stdout.split('\n')[:3] == ['nom\tcle_v1\tcle_v2\tmemes_cles', 'Jean-Baptiste\tJEAN-BAPTISTE\tJEAN BAPTISTE\tnon', 'Joseph\tJOSEPH\tJOSEPH\toui']
