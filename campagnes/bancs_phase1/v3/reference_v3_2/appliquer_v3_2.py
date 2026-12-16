#!/usr/bin/env python3
"""Applique les décisions de seconde adjudication (06/12) à la référence v3.1.

Produit reference_v3_2/ : les trois familles (rq, ep, mn), JOURNAL.json, JOURNAL.md,
LISEZMOI.md, MANIFESTE.json, et une copie de ce script. Ne lit aucun autre dossier
de /home/user/donnees/. Refuse d'écraser un dossier de sortie existant.

Exécution : python3 -I appliquer_v3_2.py
"""
import collections
import copy
import hashlib
import json
import os
import shutil
import sys

SRC = '/home/user/donnees/bancs_phase1/v3/reference_v3_1/'
DEST = '/home/user/donnees/bancs_phase1/v3/reference_v3_2/'
DEC = ('/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/'
       'scratchpad/semantic-auditor_a_revoir/decisions.json')
FAMILLES = ['reference_quantification', 'espace_partie_temps', 'modalite_negation_contextes']
VERDICTS_CONNUS = {'corriger', 'suivre', 'garder', 'ne_pas_suivre'}
# Clés non de jugement : conservées depuis l'élément d'origine si l'élément nouveau ne les porte pas.
CLES_CONSERVEES = {'variantes', 'id', 'n', 'langue', 'traduction', 'paraphrase_infidele',
                   'traduction_infidele', 'raison_infidelite', 'remarque_fidelite'}


class Echec(Exception):
    pass


def check(cond, msg):
    if not cond:
        raise Echec(msg)


def sha256_fichier(chemin):
    with open(chemin, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def sha256_texte(texte):
    return hashlib.sha256(texte.encode('utf-8')).hexdigest()


def canon(x):
    return json.dumps(x, sort_keys=True, ensure_ascii=False, separators=(',', ':'))


def sha_canon(x):
    return sha256_texte(canon(x))


def serialiser(x):
    return json.dumps(x, indent=2, ensure_ascii=False) + '\n'


def aplatir(familles_data):
    """Retourne index id -> (famille, liste_parent, position) et liste des ids dans l'ordre."""
    index = {}
    ordre = []
    for fam, data in familles_data.items():
        for pos, e in enumerate(data):
            for v_liste, v_pos in [(data, pos)]:
                check(e['id'] not in index, 'id en double : ' + e['id'])
                index[e['id']] = (fam, data, pos)
                ordre.append(e['id'])
            for vpos, v in enumerate(e['variantes']):
                check(v['id'] not in index, 'id en double : ' + v['id'])
                index[v['id']] = (fam, e['variantes'], vpos)
                ordre.append(v['id'])
    return index, ordre


def lire_element(index, id_):
    fam, liste, pos = index[id_]
    return liste[pos]


def statut_compte(familles_data):
    c = collections.defaultdict(collections.Counter)
    for fam, data in familles_data.items():
        for e in data:
            for v in [e] + e['variantes']:
                c[fam][v['statut_reference']] += 1
    return c


def provisoires(familles_data):
    res = []
    for fam, data in familles_data.items():
        for e in data:
            for v in [e] + e['variantes']:
                if v.get('provisoire'):
                    res.append((v['id'], v['provisoire']))
    return res


def main():
    check(not os.path.exists(DEST), 'dossier de sortie déjà présent, refus d\'écraser : ' + DEST)

    # --- Entrées et empreintes ---
    entrees = {}
    familles_avant = {}
    for fam in FAMILLES:
        chemin = SRC + fam + '.json'
        entrees[fam + '.json (v3.1)'] = sha256_fichier(chemin)
        with open(chemin, encoding='utf-8') as f:
            familles_avant[fam] = json.load(f)
    entrees['decisions.json'] = sha256_fichier(DEC)
    with open(DEC, encoding='utf-8') as f:
        decisions = json.load(f)
    entrees['appliquer_v3_2.py'] = sha256_fichier(os.path.abspath(__file__))

    # --- Référence des éléments avant ---
    index_avant, ordre_avant = aplatir(familles_avant)
    check(len(ordre_avant) == len(set(ordre_avant)), 'ids non uniques avant')
    familles_nouv = copy.deepcopy(familles_avant)
    index, ordre = aplatir(familles_nouv)
    compte_avant = {fam: (len(familles_avant[fam]), sum(1 + len(e['variantes']) for e in familles_avant[fam]))
                    for fam in FAMILLES}
    statuts_avant = statut_compte(familles_avant)
    prov_avant = provisoires(familles_avant)

    # --- Contrôles sur les décisions ---
    ids_dec = [d['id'] for d in decisions]
    check(len(ids_dec) == len(set(ids_dec)), 'décision en double')
    for d in decisions:
        check(d['verdict'] in VERDICTS_CONNUS, 'verdict inconnu : ' + d['id'] + ' ' + str(d['verdict']))
        check(d['id'] in index_avant, 'id de décision absent de la v3.1 : ' + d['id'])
        check(index_avant[d['id']][0] == d['famille'], 'famille incohérente : ' + d['id'])
        el_av = lire_element(index_avant, d['id'])
        check(el_av['statut_reference'] == d['statut_v3_1'],
              'statut_v3_1 ne correspond pas à la v3.1 : ' + d['id'])
        if d['element_nouveau'] is not None:
            check(d['element_nouveau']['id'] == d['id'], 'id interne incohérent : ' + d['id'])
            check(d['element_nouveau']['statut_reference'] == d['statut_nouveau'],
                  'statut_nouveau ne correspond pas à element_nouveau : ' + d['id'])
        if d['verdict'] == 'corriger':
            check(d['element_nouveau'] is not None, 'corriger sans element_nouveau : ' + d['id'])

    # --- Application ---
    journal = []
    modifies = set()
    anomalies = []
    for d in decisions:
        id_ = d['id']
        fam, liste, pos = index[id_]
        ancien = liste[pos]
        ancien_canon_sha = sha_canon(ancien)
        entree = {
            'id': id_,
            'famille': d['famille'],
            'verdict': d['verdict'],
            'cause': d['cause'],
            'provisoire': d['provisoire'],
            'ancien_statut': ancien['statut_reference'],
            'ancien_provisoire': ancien.get('provisoire'),
            'ancien_element_sha256': ancien_canon_sha,
        }
        if d['verdict'] in ('corriger', 'suivre') and d['element_nouveau'] is not None:
            nouv = copy.deepcopy(d['element_nouveau'])
            for k in ancien:
                if k not in nouv:
                    check(k in CLES_CONSERVEES,
                          'clé de jugement absente de element_nouveau : ' + id_ + ' / ' + k)
                    nouv[k] = ancien[k]
            if d['provisoire'] is not None:
                nouv['provisoire'] = d['provisoire']
            else:
                check('provisoire' not in nouv or nouv['provisoire'] is None,
                      'provisoire incohérent : ' + id_)
                nouv.pop('provisoire', None)
                check('provisoire' not in ancien, 'provisoire d\'origine supprimé sans décision : ' + id_)
            liste[pos] = nouv
            modifies.add(id_)
            entree['action'] = 'remplace'
            entree['nouveau_statut'] = nouv['statut_reference']
            entree['nouveau_provisoire'] = nouv.get('provisoire')
            entree['nouveau_element_sha256'] = sha_canon(nouv)
        else:
            # suivre sans element_nouveau, garder, ne_pas_suivre : aucun changement d'élément
            entree['action'] = 'aucun_changement'
            entree['nouveau_statut'] = ancien['statut_reference']
            entree['nouveau_provisoire'] = ancien.get('provisoire')
            entree['nouveau_element_sha256'] = ancien_canon_sha
            if d['verdict'] == 'suivre':
                anomalies.append(id_ + ' : suivre sans element_nouveau, signalé, élément inchangé')
            if d['provisoire'] is not None and ancien.get('provisoire') != d['provisoire']:
                anomalies.append(id_ + ' : provisoire de la décision (' + str(d['provisoire'])
                                 + ') non reporté, l\'élément n\'a pas changé (verdict ' + d['verdict']
                                 + ', provisoire d\'origine : ' + str(ancien.get('provisoire')) + ')')
        entree['raison_decision'] = d.get('justification', '')
        entree['confiance'] = d.get('confiance')
        journal.append(entree)

    # --- Contrôles après application ---
    index_apres, ordre_apres = aplatir(familles_nouv)
    check(len(ordre_apres) == len(set(ordre_apres)), 'ids non uniques après')
    check(set(ordre_apres) == set(ordre_avant), 'ensemble des ids modifié')
    check(ordre_apres == ordre_avant, 'ordre des ids modifié')
    for fam in FAMILLES:
        n_top = len(familles_nouv[fam])
        n_tot = sum(1 + len(e['variantes']) for e in familles_nouv[fam])
        check((n_top, n_tot) == compte_avant[fam], 'nombre d\'éléments modifié : ' + fam)
    for id_ in ids_dec:
        if id_ in modifies:
            el = lire_element(index_apres, id_)
            check(el['id'] == id_, 'id après application incohérent : ' + id_)
    n_verif_inchanges = 0
    for id_ in ordre_avant:
        if id_ in modifies:
            continue
        a_av = lire_element(index_avant, id_)
        a_ap = lire_element(index_apres, id_)
        if index_avant[id_][1] is familles_avant[index_avant[id_][0]]:
            # élément de premier niveau : sa liste de variantes est comparée séparément
            a_av = {k: v for k, v in a_av.items() if k != 'variantes'}
            a_ap = {k: v for k, v in a_ap.items() if k != 'variantes'}
        check(canon(a_av) == canon(a_ap), 'élément hors décisions modifié : ' + id_)
        n_verif_inchanges += 1
    # les variantes d'un cas de base doivent être conservées
    for fam in FAMILLES:
        for e_av, e_ap in zip(familles_avant[fam], familles_nouv[fam]):
            check([v['id'] for v in e_av['variantes']] == [v['id'] for v in e_ap['variantes']],
                  'liste de variantes modifiée : ' + e_av['id'])
    statuts_apres = statut_compte(familles_nouv)
    prov_apres = provisoires(familles_nouv)

    # --- Écriture ---
    os.makedirs(DEST)
    sorties = {}
    for fam in FAMILLES:
        chemin = DEST + fam + '.json'
        with open(chemin, 'w', encoding='utf-8') as f:
            f.write(serialiser(familles_nouv[fam]))
    # relecture et contrôle
    for fam in FAMILLES:
        with open(DEST + fam + '.json', encoding='utf-8') as f:
            relu = json.load(f)
        check(canon(relu) == canon(familles_nouv[fam]), 'relecture différente : ' + fam)
        sorties[fam + '.json'] = sha256_fichier(DEST + fam + '.json')

    journal_json = DEST + 'JOURNAL.json'
    with open(journal_json, 'w', encoding='utf-8') as f:
        f.write(serialiser(journal))
    with open(journal_json, encoding='utf-8') as f:
        check(len(json.load(f)) == len(decisions), 'journal relu incohérent')
    sorties['JOURNAL.json'] = sha256_fichier(journal_json)

    # --- Comptes ---
    comptes_verdict = collections.Counter((d['famille'], d['verdict']) for d in decisions)
    comptes_cause = collections.Counter((d['famille'], d['cause']) for d in decisions)
    modifies_fam = collections.Counter(index[i][0] for i in modifies)
    lignes = []
    lignes.append('# JOURNAL de la référence v3.2 (seconde adjudication, 06/12)\n')
    lignes.append('Généré par `appliquer_v3_2.py` (python3 -I) à partir de la v3.1 et de `decisions.json`'
                  ' (SHA-256 dans MANIFESTE.json). Aucune valeur n\'a été saisie à la main.\n')
    lignes.append('## 1. Comptes par famille et par verdict\n')
    lignes.append('| famille | ' + ' | '.join(sorted(VERDICTS_CONNUS)) + ' | total |')
    lignes.append('|---|' + '---|' * (len(VERDICTS_CONNUS) + 1))
    for fam in FAMILLES:
        vals = [comptes_verdict[(fam, v)] for v in sorted(VERDICTS_CONNUS)]
        lignes.append('| ' + fam + ' | ' + ' | '.join(str(x) for x in vals) + ' | ' + str(sum(vals)) + ' |')
    lignes.append('\nÉléments effectivement remplacés : ' + str(len(modifies)) + ' (' +
                  ', '.join(fam + ' ' + str(modifies_fam[fam]) for fam in FAMILLES) + ').\n')
    lignes.append('## 2. Comptes par cause\n')
    causes = sorted({d['cause'] for d in decisions})
    lignes.append('| famille | ' + ' | '.join(causes) + ' |')
    lignes.append('|---|' + '---|' * len(causes))
    for fam in FAMILLES:
        lignes.append('| ' + fam + ' | ' + ' | '.join(str(comptes_cause[(fam, c)]) for c in causes) + ' |')
    lignes.append('\n## 3. Statuts avant / après (tous éléments, cas et variantes)\n')
    tous_statuts = sorted({s for fam in FAMILLES for s in list(statuts_avant[fam]) + list(statuts_apres[fam])})
    for fam in FAMILLES:
        lignes.append('### ' + fam + '\n')
        lignes.append('| statut | avant (v3.1) | après (v3.2) | écart |')
        lignes.append('|---|---|---|---|')
        for s in tous_statuts:
            a = statuts_avant[fam].get(s, 0)
            b = statuts_apres[fam].get(s, 0)
            if a or b:
                lignes.append('| ' + s + ' | ' + str(a) + ' | ' + str(b) + ' | ' + ('%+d' % (b - a)) + ' |')
        lignes.append('')
    lignes.append('## 4. Éléments provisoires\n')
    lignes.append('- v3.1 : ' + str(len(prov_avant)) + ' ; v3.2 : ' + str(len(prov_apres)) + '.\n')
    lignes.append('## 5. Entrées du journal\n')
    lignes.append('| id | famille | verdict | cause | action | statut avant | statut après | provisoire avant | provisoire après |')
    lignes.append('|---|---|---|---|---|---|---|---|---|')
    for e in journal:
        lignes.append('| ' + ' | '.join(str(x) for x in [
            e['id'], e['famille'], e['verdict'], e['cause'], e['action'], e['ancien_statut'],
            e['nouveau_statut'], e['ancien_provisoire'], e['nouveau_provisoire']]) + ' |')
    lignes.append('\n## 6. Contrôles\n')
    lignes.append('- Chaque id existe une seule fois (v3.1 et v3.2) : oui.')
    lignes.append('- Ordre et ensemble des ids inchangés : oui.')
    lignes.append('- Nombre d\'éléments par famille inchangé (sommet et total) : oui.')
    lignes.append('- Éléments hors décisions identiques après sérialisation canonique : ' +
                  str(n_verif_inchanges) + ' contrôlés, 0 écart.')
    lignes.append('- Liste des variantes des cas de base conservée : oui.')
    lignes.append('- statut_v3_1 de chaque décision égal à la v3.1 ; statut_nouveau égal à element_nouveau : oui.')
    lignes.append('- Les trois JSON produits se relisent et sont égaux en contenu : oui.\n')
    lignes.append('## 7. Anomalies et signalements\n')
    if anomalies:
        for a in anomalies:
            lignes.append('- ' + a)
    else:
        lignes.append('- Aucune.')
    lignes.append('')
    journal_md = DEST + 'JOURNAL.md'
    with open(journal_md, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lignes))
    sorties['JOURNAL.md'] = sha256_fichier(journal_md)

    # --- LISEZMOI ---
    prov_avant_ids = sorted(prov_avant)
    prov_apres_ids = sorted(prov_apres)
    L = []
    L.append('# Référence v3.2 des familles rq, ep et mn (seconde adjudication, 06/12/2026)\n')
    L.append('- **Version :** v3.2 = v3.1 + la seconde adjudication du 06/12 : les 28 éléments « à revoir » de '
             'la v3.1 et les 4 réserves de forme (2 `suivre`, 2 `ne_pas_suivre`).')
    L.append('- **Décisions :** `decisions.json` (SHA-256 dans MANIFESTE.json), produites par semantic-auditor '
             'en second adjudicateur. Application mécanique par `appliquer_v3_2.py`.')
    L.append('- **Éléments modifiés :** ' + str(len(modifies)) + ' (rq ' + str(modifies_fam['reference_quantification'])
             + ', ep ' + str(modifies_fam['espace_partie_temps']) + ', mn ' +
             str(modifies_fam['modalite_negation_contextes']) + ').')
    L.append('- **Historique :** la v3.1 (`../reference_v3_1/`) et la v3 (`../reference/`) sont gardées, inchangées.')
    L.append('- **Journal :** `JOURNAL.json` (une entrée par décision) et `JOURNAL.md` (comptes, statuts avant/après, contrôles).')
    L.append('- **Autres familles :** elles n\'ont pas de v3.2 ; leur référence reste la v3.\n')
    L.append('## Éléments provisoires de la v3.2 (' + str(len(prov_apres_ids)) + ')\n')
    for id_, p in prov_apres_ids:
        L.append('- `' + id_ + '` : ' + p)
    L.append('\n## Éléments provisoires de la v3.1 (' + str(len(prov_avant_ids)) + ', gardés pour mémoire)\n')
    for id_, p in prov_avant_ids:
        L.append('- `' + id_ + '` : ' + p)
    L.append('')
    leyzmoi = DEST + 'LISEZMOI.md'
    with open(leyzmoi, 'w', encoding='utf-8') as f:
        f.write('\n'.join(L))
    sorties['LISEZMOI.md'] = sha256_fichier(leyzmoi)

    # copie du script dans le dossier de sortie
    shutil.copyfile(os.path.abspath(__file__), DEST + 'appliquer_v3_2.py')
    sorties['appliquer_v3_2.py'] = sha256_fichier(DEST + 'appliquer_v3_2.py')

    manifeste = {
        'version': 'v3.2',
        'date': '2026-12-06',
        'entrees_sha256': entrees,
        'sorties_sha256': sorties,
        'controles': {
            'ids_uniques': True,
            'nombre_elements_inchange': True,
            'hors_decisions_identiques': n_verif_inchanges,
            'elements_modifies': len(modifies),
            'decisions': len(decisions),
            'provisoires_v3_1': len(prov_avant),
            'provisoires_v3_2': len(prov_apres),
        },
    }
    with open(DEST + 'MANIFESTE.json', 'w', encoding='utf-8') as f:
        f.write(serialiser(manifeste))

    print('OK decisions=%d modifies=%d inchanges_verifies=%d' % (len(decisions), len(modifies), n_verif_inchanges))
    print('provisoires v3.1=%d v3.2=%d' % (len(prov_avant), len(prov_apres)))
    for a in anomalies:
        print('ANOMALIE: ' + a)


if __name__ == '__main__':
    try:
        main()
    except Echec as e:
        print('ECHEC CONTROLE : ' + str(e), file=sys.stderr)
        sys.exit(1)
