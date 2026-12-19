"""Journal de relecture : chaîne d'empreintes, ajout seul, refus de réécriture (kit/journal.py ; PROCEDURE_RELECTURE.md, § 7.1)."""
import os
import shutil
import subprocess
import sys

import pytest

import journal
from conftest import KIT


@pytest.fixture
def dossier(tmp_path):
    """un journal vide neuf (copie de celui du kit) et deux fiches de test"""
    shutil.copy(os.path.join(KIT, 'journal.tsv'), tmp_path / 'journal.tsv')
    shutil.copy(os.path.join(KIT, 'journal.ancre'), tmp_path / 'journal.ancre')
    (tmp_path / 'fiches').mkdir()
    for fam in ('P-1', 'P-2'):
        (tmp_path / 'fiches' / f'fiche_{fam}_v1.md').write_text(f'fiche {fam} vide\n', encoding='utf-8')
    return tmp_path


def jn(d):
    return str(d / 'journal.tsv')


def fiche(d, fam='P-1', v=1):
    return str(d / 'fiches' / f'fiche_{fam}_v{v}.md')


def remplir(d, n=4):
    for i in range(n):
        journal.ajouter(jn(d), 'H1', fiche(d, 'P-1' if i % 2 == 0 else 'P-2'), 10 + i, 'ouverture' if i < 2 else 'seance',
                        date=f'2026-12-2{i}T09:00:00Z')


def lignes_brutes(d):
    return open(jn(d), encoding='utf-8').read().split('\n')


def test_journal_du_kit_est_vide_avec_ses_colonnes():
    t = open(os.path.join(KIT, 'journal.tsv'), encoding='utf-8').read()
    assert t == '\t'.join(journal.COLONNES) + '\n'
    assert open(os.path.join(KIT, 'journal.ancre'), encoding='utf-8').read() == ''
    assert journal.verifier(os.path.join(KIT, 'journal.tsv')) == []


def test_chaine_intacte_apres_ajouts(dossier):
    remplir(dossier)
    assert journal.verifier(jn(dossier)) == []
    ls = journal.lire(jn(dossier))
    assert [l[0] for l in ls] == ['1', '2', '3', '4']
    assert ls[0][8] == journal.ZERO
    for i in range(1, 4):
        assert ls[i][8] == ls[i - 1][9]
    assert ls[0][9] == journal.empreinte(journal.ZERO, ls[0][:8])


def test_alteration_dune_ligne_passee_detectee(dossier):
    remplir(dossier)
    brut = lignes_brutes(dossier)
    c = brut[2].split('\t')          # ligne 2 du journal (indice 2 : 0 = en-tête)
    c[5] = '999'                      # la durée change
    brut[2] = '\t'.join(c)
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut))
    a = journal.verifier(jn(dossier))
    assert any('ligne 2' in x and 'altérée' in x for x in a), a


def test_alteration_avec_empreinte_recalculee_detectee_par_la_ligne_suivante(dossier):
    remplir(dossier)
    brut = lignes_brutes(dossier)
    c = brut[2].split('\t')
    c[5] = '999'
    c[9] = journal.empreinte(c[8], c[:8])        # l'attaquant recalcule l'empreinte de SA ligne
    brut[2] = '\t'.join(c)
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut))
    a = journal.verifier(jn(dossier))
    assert any('ligne 3' in x for x in a), a      # la ligne suivante ne se raccorde plus


def test_ligne_retiree_ou_inseree_detectee(dossier):
    remplir(dossier)
    brut = lignes_brutes(dossier)
    del brut[2]
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut))
    assert journal.verifier(jn(dossier)) != []


def test_troncature_detectee_par_lancre(dossier):
    remplir(dossier)
    brut = lignes_brutes(dossier)
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut[:-2]) + '\n')   # on retire la dernière ligne : la chaîne reste valide
    a = journal.verifier(jn(dossier))
    assert any('tronqué' in x for x in a), a


def test_ajout_refuse_si_la_chaine_est_alteree_et_rien_nest_ecrit(dossier):
    remplir(dossier)
    brut = lignes_brutes(dossier)
    c = brut[1].split('\t')
    c[2] = 'H9'
    brut[1] = '\t'.join(c)
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut))
    avant = open(jn(dossier), 'rb').read(), open(str(dossier / 'journal.ancre'), 'rb').read()
    with pytest.raises(journal.Refus):
        journal.ajouter(jn(dossier), 'H1', fiche(dossier), 5, 'seance')
    assert (open(jn(dossier), 'rb').read(), open(str(dossier / 'journal.ancre'), 'rb').read()) == avant


def test_refus_de_reecriture_dune_ligne_existante(dossier):
    remplir(dossier)
    avant = open(jn(dossier), 'rb').read()
    for numero in (1, 2, 4, 6):                     # une ligne passée ou un numéro sauté
        with pytest.raises(journal.Refus):
            journal.ajouter(jn(dossier), 'H1', fiche(dossier), 5, 'seance', numero=numero)
    assert open(jn(dossier), 'rb').read() == avant
    journal.ajouter(jn(dossier), 'H1', fiche(dossier), 5, 'seance', numero=5)       # le numéro suivant est accepté
    assert len(journal.lire(jn(dossier))) == 5


def test_le_journal_nest_ouvert_quen_ajout(dossier):
    """les lignes passées sont conservées octet pour octet après un nouvel ajout"""
    remplir(dossier)
    avant = open(jn(dossier), 'rb').read()
    journal.ajouter(jn(dossier), 'H2', fiche(dossier, 'P-2'), 7, 'seconde_lecture')
    apres = open(jn(dossier), 'rb').read()
    assert apres.startswith(avant) and len(apres) > len(avant)


@pytest.mark.parametrize('kw', [
    dict(relecteur='', action='seance', duree_min=5),
    dict(relecteur='H 1', action='seance', duree_min=5),
    dict(relecteur='H1', action='effacer', duree_min=5),
    dict(relecteur='H1', action='seance', duree_min=-1),
    dict(relecteur='H1', action='seance', duree_min='abc'),
    dict(relecteur='H1', action='seance', duree_min=5, date='21/12/2026'),
])
def test_entrees_invalides_refusees(dossier, kw):
    avant = open(jn(dossier), 'rb').read()
    with pytest.raises(journal.Refus):
        journal.ajouter(jn(dossier), fiche=fiche(dossier), **kw)
    assert open(jn(dossier), 'rb').read() == avant


def test_nom_de_fiche_invalide_ou_fiche_absente(dossier):
    (dossier / 'autre.md').write_text('x', encoding='utf-8')
    with pytest.raises(journal.Refus):
        journal.ajouter(jn(dossier), 'H1', str(dossier / 'autre.md'), 5, 'seance')
    with pytest.raises(journal.Refus):
        journal.ajouter(jn(dossier), 'H1', str(dossier / 'fiches' / 'fiche_P-9_v1.md'), 5, 'seance')


def test_fiche_signee_modifiee_sur_place_detectee(dossier):
    journal.ajouter(jn(dossier), 'H1', fiche(dossier), 30, 'ouverture')
    journal.ajouter(jn(dossier), 'H1', fiche(dossier), 20, 'signature')
    assert journal.verifier(jn(dossier), str(dossier / 'fiches')) == []
    with open(fiche(dossier), 'a', encoding='utf-8') as f:
        f.write('correction sur place\n')
    a = journal.verifier(jn(dossier), str(dossier / 'fiches'))
    assert any('modifiée sur place' in x for x in a), a
    # une fiche non signée peut changer librement
    assert journal.verifier(jn(dossier)) == []


def test_ancre_absente_jamais_recreee_en_silence(dossier):
    remplir(dossier, 2)
    os.remove(dossier / 'journal.ancre')
    with pytest.raises(journal.Refus):
        journal.ajouter(jn(dossier), 'H1', fiche(dossier), 5, 'seance')
    assert not os.path.exists(dossier / 'journal.ancre')


def test_ajout_interrompu_entre_journal_et_ancre_est_complete(dossier):
    remplir(dossier, 2)
    brut = open(str(dossier / 'journal.ancre'), encoding='utf-8').read().split('\n')
    open(str(dossier / 'journal.ancre'), 'w', encoding='utf-8').write(brut[0] + '\n')      # l'ancre a une ligne de moins
    assert journal.verifier_ancre(journal.lire(jn(dossier)), journal.lire_ancre(jn(dossier))) == []     # une ligne de retard est tolérée
    journal.ajouter(jn(dossier), 'H1', fiche(dossier), 5, 'seance')
    assert journal.verifier(jn(dossier)) == []
    assert len(journal.lire_ancre(jn(dossier))) == 3


def test_cli_codes_de_sortie(dossier):
    base = [sys.executable, '-I', os.path.join(KIT, 'journal.py')]
    r = subprocess.run(base + ['ajouter', '--journal', jn(dossier), '--relecteur', 'H1', '--fiche', fiche(dossier), '--duree', '45', '--action', 'ouverture'],
                       capture_output=True, text=True)
    assert r.returncode == 0 and 'empreinte de tête' in r.stdout
    r = subprocess.run(base + ['verifier', '--journal', jn(dossier), '--fiches', str(dossier / 'fiches')], capture_output=True, text=True)
    assert r.returncode == 0
    brut = lignes_brutes(dossier)
    c = brut[1].split('\t')
    c[5] = '1'
    brut[1] = '\t'.join(c)
    open(jn(dossier), 'w', encoding='utf-8').write('\n'.join(brut))
    r = subprocess.run(base + ['verifier', '--journal', jn(dossier)], capture_output=True, text=True)
    assert r.returncode == 3 and 'ANOMALIE' in r.stdout
    r = subprocess.run(base + ['ajouter', '--journal', jn(dossier), '--relecteur', 'H1', '--fiche', fiche(dossier), '--duree', '5', '--action', 'seance'],
                       capture_output=True, text=True)
    assert r.returncode == 3 and 'REFUS' in r.stderr
    assert subprocess.run(base + ['inconnu'], capture_output=True, text=True).returncode == 2
