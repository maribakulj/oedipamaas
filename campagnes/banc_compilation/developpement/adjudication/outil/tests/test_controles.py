"""Tests des contrôles de `preparer_adjudication.py` (anonymat, mots interdits) sur des paquets fabriqués."""
import sys, pathlib, json

ICI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent))
sys.dont_write_bytecode = True
import preparer_adjudication as P          # noqa: E402

P.initialiser()


def fabriquer(tmp_path, fiche_x=None, releve='# Relevé : unité aaaa0001 (11H(TEST)1, en)\n\nX et Y.\n', phase1='### aaaa0001 — 11H(TEST)1 (en)\n\n- libellé\n'):
    d = tmp_path / 'paquets' / 'lot_01'
    (d / 'phase2' / 'aaaa0001').mkdir(parents=True, exist_ok=True)
    (d / 'phase1').mkdir(parents=True, exist_ok=True)
    (d / 'phase1' / 'aaaa0001.md').write_text(phase1, encoding='utf-8')
    (d / 'phase2' / 'aaaa0001' / 'fiche_X.json').write_text(json.dumps(fiche_x or {'annotateur': 'X', 'commentaire': 'ras'}), encoding='utf-8')
    (d / 'phase2' / 'aaaa0001' / 'fiche_Y.json').write_text(json.dumps({'annotateur': 'Y', 'commentaire': 'ras'}), encoding='utf-8')
    (d / 'phase2' / 'aaaa0001' / 'releve.md').write_text(releve, encoding='utf-8')
    return tmp_path


def test_anonymat_propre(tmp_path):
    assert P.controle_anonymat(fabriquer(tmp_path)) == []


def test_anonymat_detecte_une_etiquette_d_annotateur(tmp_path):
    assert P.controle_anonymat(fabriquer(tmp_path, fiche_x={'annotateur': 'E'}))
    assert P.controle_anonymat(fabriquer(tmp_path, fiche_x={'annotateur': 'annotateur_I'}))


def test_anonymat_detecte_une_mention_dans_le_texte(tmp_path):
    assert P.controle_anonymat(fabriquer(tmp_path, fiche_x={'annotateur': 'X', 'commentaire': 'comme la fiche E'}))
    assert P.controle_anonymat(fabriquer(tmp_path, fiche_x={'annotateur': 'X', 'commentaire': 'annotateur F a dit'}))


def test_anonymat_detecte_une_lettre_dans_un_releve(tmp_path):
    assert P.controle_anonymat(fabriquer(tmp_path, releve='# Titre\n\nLa fiche E dit autre chose.\n'))
    assert P.controle_anonymat(fabriquer(tmp_path, releve='# Titre\n\nUne citation « T. Jubellius » ne compte pas ; X et Y non plus.\n')) == []


def test_mots_interdits_hors_libelle(tmp_path):
    hits = P.controle_mots(fabriquer(tmp_path, releve='# Titre\n\nla strate de l\'unité\n'))
    assert [h['mot'] for h in hits if h['anomalie']] == ['strate']
    hits = P.controle_mots(fabriquer(tmp_path, releve='# Titre\n\nX\n', phase1='### aaaa0001 — x (en)\n\nPraemonstratense friar\n'))
    assert [(h['origine'], h['nature'], h['anomalie']) for h in hits] == [('feuille', 'fragment d\'un mot plus long', False)]


def test_identifiant_d_unite_contenant_f11_n_est_pas_une_anomalie(tmp_path):
    hits = P.controle_mots(fabriquer(tmp_path, releve='# Relevé : unité df117a4f (96B431, fr)\n\nX\n'))
    assert hits and not any(h['anomalie'] for h in hits) and hits[0]['nature'] == 'identifiant d\'unité'
