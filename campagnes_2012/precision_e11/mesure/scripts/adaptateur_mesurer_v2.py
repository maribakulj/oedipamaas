"""Adaptateur : fait lire le tirage E11 aux fonctions de mesurer_v2.py, importées sans copie et sans modification.

mesurer_v2.py charge lui-même les données du 19/12 (classe Donnees) : seule cette partie n'est pas réutilisable. Ses classes Moteur et Domaine et
ses contrôles ne lisent de l'objet de données que les champs construits ici (mêmes noms, mêmes sens). Aucune formule d'estimation dans ce fichier.

Python justifié (docs/ARCHITECTURE_LANGAGES.md § 5 ; protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md § 12, point 1) : outil de mesure indépendant du
moteur, qui réutilise le programme de mesure Python existant. Rien n'est importé de oedipamaas/ ni de tests/oracle/.
"""
import collections
import importlib.util
import sys
import types

CODES = {'juste': 0, 'fausse': 1, 'indecidable': 2}


def charger_mesurer_v2(chemin):
    """Importe mesurer_v2.py par son chemin, sans écrire de __pycache__ à côté de lui."""
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location('mesurer_v2', chemin)
    if spec is None:
        sys.exit('DONNÉE MANQUANTE OU INCOHÉRENTE : fichier absent : %s' % chemin)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def construire(mv, population, cle, reference):
    """population : liste des couples (langue, fiche, type_de_texte, notation, strate) ; cle : {id: tirage} ; reference : liste {id, langue, reponse}.
    Retourne l'objet de données attendu par mv.Moteur et mv.controle_5. Toute incohérence arrête (mv.arret), sans repli."""
    np = mv.np
    cles = [(p['langue'], p['fiche'], p['type_de_texte'], p['notation']) for p in population]
    idx = {k: i for i, k in enumerate(cles)}
    if len(idx) != len(cles):
        mv.arret('couple en double dans la population')
    rep = {}
    for r in reference:
        if r['id'] in rep:
            mv.arret('jugement en double : %s' % r['id'])
        rep[r['id']] = r
    manq = sorted(set(cle) - set(rep))
    if manq:
        mv.arret('%d couples tirés sans jugement (ex. %s)' % (len(manq), manq[:3]))
    extra = sorted(set(rep) - set(cle))
    elements = []
    for i in sorted(cle):
        c, r = cle[i], rep[i]
        if r['reponse'] not in CODES:
            mv.arret('réponse inconnue %r pour %s' % (r['reponse'], i))
        if r['langue'] != c['langue']:
            mv.arret('langue du jugement différente de celle de la clé : %s' % i)
        elements.append({'id': i, 'cellule': c['strate'], 'N_cellule': c['N_h'], 'n_cellule': c['n_h'], 'poids': c['N_h'] / c['n_h'], 'langue': c['langue'],
                         'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'], 'reponse': r['reponse']})
    noms = sorted({e['cellule'] for e in elements})
    cid = {c: i for i, c in enumerate(noms)}
    e_cell = np.array([cid[e['cellule']] for e in elements], dtype=np.int32)
    cell_n = np.bincount(e_cell, minlength=len(noms))
    cell_N = np.zeros(len(noms))
    for e, c in zip(elements, e_cell):
        if cell_N[c] and cell_N[c] != e['N_cellule']:
            mv.arret('N_h variable dans la strate %s' % e['cellule'])
        cell_N[c] = e['N_cellule']
    cellule_recon = [p['strate'] for p in population]
    eff = collections.Counter(cellule_recon)
    for c, nom in enumerate(noms):
        if eff[nom] != cell_N[c]:
            mv.arret('strate %s : N_h de la clé %d != effectif de la population %d' % (nom, cell_N[c], eff[nom]))
        if any(e['n_cellule'] != cell_n[c] for e in elements if e['cellule'] == nom):
            mv.arret('strate %s : n_h de la clé != nombre de couples tirés' % nom)
    if set(eff) != set(noms):
        mv.arret('strates de la population sans couple tiré : %s' % sorted(set(eff) - set(noms)))
    textes = sorted({(e['langue'], e['type_de_texte'], e['fiche']) for e in elements})
    tidx = {t: i for i, t in enumerate(textes)}
    return types.SimpleNamespace(
        elements=elements, noms_cellules=noms, cell_N=cell_N, cell_n=cell_n, e_cell=e_cell,
        e_y=np.array([CODES[e['reponse']] for e in elements], dtype=np.int8),
        e_w=np.array([e['poids'] for e in elements], dtype=float),
        e_pop=np.array([idx.get((e['langue'], e['fiche'], e['type_de_texte'], e['notation']), -1) for e in elements], dtype=np.int64),
        e_texte=np.array([tidx[(e['langue'], e['type_de_texte'], e['fiche'])] for e in elements], dtype=np.int32),
        cellule_recon=cellule_recon, cles=cles, ref_hors_cle=extra)
