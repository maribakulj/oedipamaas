"""Ablation A-pref (campagne c5 du 19/12 ; docs/mesures/CAMPAGNE_C5_1912.md, § 3) : pour chaque couple conclu de E7, l'indicateur
« la première preuve n'emploie que des sens de rang 1 », sous la politique `historique` et sous `rang_traduction_cumule`.

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5 ; écrite avant l'implémentation) : ce script lit des sorties JSONL de mesure et les joint ;
c'est de l'outillage d'expérimentation de la campagne, hors du moteur, comme etats/scripts_communs/*.py (normaliser_couples.py, faire_passe.py).
Tout ce qui interroge le moteur ou ses ressources (le rang d'un sens : clés de K, index) est en Prolog : scripts/rangs_des_appuis.pl.

Chaîne (voir JOURNAL.md) :
    1. python3 -I filtre_a_pref.py appuis  RUN_HISTORIQUE RUN_PREF  APPUIS.jsonl           les appuis lexicaux de toutes les preuves des deux rejeux (distincts)
    2. swipl scripts/rangs_des_appuis.pl BASE APPUIS.jsonl RANGS.jsonl                    (le rang de chaque appui, lu dans rangs_sens.pl par le prédicat du moteur)
    3. python3 -I filtre_a_pref.py filtre  E7_COUPLES RUN_HISTORIQUE RUN_PREF RANGS.jsonl SORTIE.jsonl

DÉFINITIONS (mesure, non critères ; chacune est une lecture de la spécification, § 3 « les codes dont la première preuve ... n'emploie que des sens de rang 1 »)
  - « la première preuve » d'un code : la première des preuves RENDUES par le noyau, dans l'ordre du noyau (sort/2 des preuve/6, satisfaction.pl :
    statut_certifie/7) ; le champ `ordre` des rejeux (ADAPTATION B1) la conserve ; le champ `ps` de E7 est trié et ne la conserve pas.
  - un appui lexical : un appui de la preuve dont le lien est lexical (chemin ou couverture) pour un atome type/genre/propriete/evenement/relation ;
    les liens non lexicaux (cle, alias, egal) n'ont pas de sens témoin et ne sont pas comptés. Les témoins de couverture sont comptés comme ceux d'un chemin
    (docs/POLITIQUE_PREFERENCE.md, § 7.2 : la clé de la politique les range de même).
  - le rang d'un appui : celui de preference:rang_du_sens/5 (le plus petit rang de l'index sous l'une des clés de W) ; null : le sens n'a PAS de rang. Un appui
    sans rang n'est jamais compté de rang 1 (consigne).
  - indicateur : true si la preuve a au moins un appui lexical et tous ont le rang 1 ; false si un appui a un rang différent de 1 ou n'a pas de rang ;
    null si la preuve n'a AUCUN appui lexical (l'énoncé « n'emploie que des sens de rang 1 » y serait vrai par vacuité : ce n'est pas tranché ici, le champ
    `raison` le dit) ou si le code n'est pas conclu dans ce rejeu.
"""
import json, sys, os, collections


def lire_jsonl(chemin):
    with open(chemin, encoding='utf-8') as f:
        for l in f:
            if l.strip():
                yield json.loads(l)


def cle_couple(r):
    return (r['langue'], r['fiche'], r['type_de_texte'], r['notation'])


def codes_conclus(dossier):
    """{(langue, fiche, type_de_texte, notation): code compact} pour les codes conditionnels de codage_preuves.jsonl d'un rejeu (les textes interrompus ou
    en erreur n'ont aucun code). Un code deux fois dans un même texte est une erreur."""
    res = {}
    for d in lire_jsonl(os.path.join(dossier, 'codage_preuves.jsonl')):
        if d['v']['statut'] in ('interrompu', 'erreur'):
            continue
        for code in d['conditionnels']:
            k = (d['langue'], d['k'], d['g'], code['n'])
            assert k not in res, ('code en double', k)
            res[k] = code
    return res


def appuis_de_la_preuve(preuve):
    """les appuis lexicaux (dicts lt, cat, w, t, k, s0, o) d'une entrée de `ordre`"""
    return preuve['j']


def cle_appui(a):
    return (a['lt'], a['cat'], a['w'], str(a['s0']))


def appuis_distincts(dossiers):
    vus = {}
    for dos in dossiers:
        for code in codes_conclus(dos).values():
            for p in code['ordre']:
                for a in appuis_de_la_preuve(p):
                    vus[cle_appui(a)] = {'lt': a['lt'], 'cat': a['cat'], 'w': a['w'], 's0': str(a['s0'])}
    return [vus[k] for k in sorted(vus)]


def indicateur(appuis, rangs):
    """(valeur, raison, rangs) pour une liste d'appuis lexicaux ; rangs : {(lt, cat, w, s0): rang entier ou None}.
    valeur : True | False | None (voir l'en-tête)."""
    detail = []
    for a in appuis:
        r = rangs[cle_appui(a)]
        detail.append({'lt': a['lt'], 'cat': a['cat'], 'w': a['w'], 't': a['t'], 'k': a['k'], 's0': str(a['s0']), 'o': a['o'], 'rang': r})
    if not detail:
        return None, 'sans_appui_lexical', detail
    if any(d['rang'] is None for d in detail):
        return False, 'appui_sans_rang', detail
    if all(d['rang'] == 1 for d in detail):
        return True, 'tous_de_rang_1', detail
    return False, 'un_appui_de_rang_superieur_a_1', detail


def premiere_preuve(code, rangs):
    """(valeur, raison, detail de la première preuve) d'un code compact (avec `ordre`), None si le code n'est pas conclu"""
    if code is None:
        return None, 'non_conclu_dans_ce_rejeu', None
    assert code['ordre'], 'code conclu sans preuve'
    p = code['ordre'][0]
    assert p['i'] == 1
    v, raison, detail = indicateur(appuis_de_la_preuve(p), rangs)
    return v, raison, {'sigma': p['sigma'], 'nombre_preuves': len(code['ordre']), 'appuis': detail,
                       'nombre_appuis_lexicaux': len(detail), 'nombre_sans_rang': sum(1 for d in detail if d['rang'] is None),
                       'nombre_non_rang_1': sum(1 for d in detail if d['rang'] is not None and d['rang'] != 1)}


def signature(detail):
    return None if detail is None else [(d['lt'], d['cat'], d['w'], d['t'], d['k'], d['s0'], d['o']) for d in detail['appuis']]


def filtre(couples_e7, code_hist, code_pref, rangs):
    """une ligne par couple de E7 (exactement), dans l'ordre de couples_e7"""
    sortie = []
    for c in couples_e7:
        k = cle_couple(c)
        vh, rh, dh = premiere_preuve(code_hist.get(k), rangs)
        vp, rp, dp = premiere_preuve(code_pref.get(k), rangs)
        sortie.append({'langue': c['langue'], 'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'],
                       's1_b2': c['s1_b2'],
                       'a_pref_historique': vh, 'a_pref_rang': vp,
                       'raison_historique': rh, 'raison_rang': rp,
                       'conclu_sous_historique': k in code_hist, 'conclu_sous_rang_traduction_cumule': k in code_pref,
                       'meme_premiere_preuve': (signature(dh) == signature(dp)) if (dh is not None and dp is not None) else None,
                       'historique': dh, 'rang_traduction_cumule': dp})
    return sortie


def charger_rangs(chemin):
    r = {}
    for a in lire_jsonl(chemin):
        r[(a['lt'], a['cat'], a['w'], str(a['s0']))] = a['rang']
    return r


def comptes(lignes):
    """comptes par langue x S1/S2 des couples retenus par chaque filtre (a_pref_* vrai), avec les effectifs de la population"""
    c = collections.OrderedDict()
    for r in sorted(lignes, key=lambda r: (r['langue'], not r['s1_b2'])):
        strate = '%s|%s' % (r['langue'], 'S1' if r['s1_b2'] else 'S2')
        e = c.setdefault(strate, collections.Counter())
        e['couples'] += 1
        for champ in ('a_pref_historique', 'a_pref_rang'):
            e[champ + '=true'] += r[champ] is True
            e[champ + '=false'] += r[champ] is False
            e[champ + '=null'] += r[champ] is None
        e['retenus_par_les_deux'] += (r['a_pref_historique'] is True and r['a_pref_rang'] is True)
        e['retenus_seulement_sous_rang_traduction_cumule'] += (r['a_pref_historique'] is not True and r['a_pref_rang'] is True)
        e['retenus_seulement_sous_historique'] += (r['a_pref_historique'] is True and r['a_pref_rang'] is not True)
    return {k: dict(v) for k, v in c.items()}


def main(argv):
    cmd = argv[1]
    if cmd == 'appuis':
        *dossiers, sortie = argv[2:]
        L = appuis_distincts(dossiers)
        with open(sortie, 'w', encoding='utf-8') as f:
            for a in L:
                f.write(json.dumps(a, ensure_ascii=False, sort_keys=True) + '\n')
        print(len(L), 'appuis distincts')
    elif cmd == 'filtre':
        e7, hist, pref, rangs, sortie = argv[2:7]
        couples = list(lire_jsonl(os.path.join(e7, 'couples.jsonl')))
        lignes = filtre(couples, codes_conclus(hist), codes_conclus(pref), charger_rangs(rangs))
        with open(sortie, 'w', encoding='utf-8') as f:
            for r in lignes:
                f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + '\n')
        cs = comptes(lignes)
        json.dump(cs, open(os.path.splitext(sortie)[0] + '.comptes.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
        print(json.dumps(cs, ensure_ascii=False, indent=1, sort_keys=True))
    else:
        raise SystemExit('usage : voir l\'en-tête')


if __name__ == '__main__':
    main(sys.argv)
