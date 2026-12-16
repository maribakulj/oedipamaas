#!/usr/bin/env python3
"""Accord entre les annotateurs A et B de la mesure M1(c), AVANT adjudication.

    python3 -I accord_m1c.py

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python de mesure statistique hors du moteur, non distribué
avec lui ; même statut que accord_pilote.py (banc de compilation, pilote), dont la méthode est reprise : κ de Cohen et intervalle
à 95 % par bootstrap sur les éléments, 2000 tirages, graine fixe (1412). Bibliothèque standard seulement.

C'est une MESURE : aucune adjudication, aucune feuille modifiée, aucune lecture du dossier cle/.
Entrées : les copies archivées des réponses (annotations_initiales/{fr,en}/{A,B}/), et les feuilles d'origine
(feuilles/sens_{fr,en}.json) pour contrôler les identifiants.
Sorties (dans accord/) : resultats_accord_m1c.json, RESULTATS_ACCORD_M1C.md. Déterministe : pas d'horodatage.
"""
import json
import math
import pathlib
import random
import collections
import sys

M = pathlib.Path('/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7/m1c')
ARCH = M / 'annotations_initiales'
FEUILLES = M / 'feuilles'
SORTIE = M / 'accord'

GRAINE = 1412
N_BOOT = 2000
VALEURS_E1 = ('oui', 'non', 'incertain')
VALEURS_E2 = ('oui', 'non', 'incertain')

ANOMALIES = []


def anomalie(msg):
    ANOMALIES.append(msg)


# ------------------------------------------------------------------------------------------------------------ statistiques

def kappa(a, b):
    """κ de Cohen (nominal). None si l'accord attendu vaut 1 (κ indéfini)."""
    n = len(a)
    assert n == len(b) and n > 0
    po = sum(1 for x, y in zip(a, b) if x == y) / n
    ca, cb = collections.Counter(a), collections.Counter(b)
    pe = sum(ca[k] * cb.get(k, 0) for k in ca) / (n * n)
    return None if pe == 1 else (po - pe) / (1 - pe)


def quantile(vals, q):
    v = sorted(vals)
    pos = q * (len(v) - 1)
    lo = int(math.floor(pos))
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def mesure(paires, etiquettes):
    """paires : liste de couples (étiquette A, étiquette B), une par élément.
    Retourne effectif, accord brut, κ, matrice de confusion et IC 95 % par bootstrap sur les éléments."""
    n = len(paires)
    out = {'n': n}
    if n == 0:
        out.update({'kappa': None, 'accord_brut': None, 'matrice_lignes_A_colonnes_B': None,
                    'ic95_bootstrap': None, 'note': 'effectif nul'})
        return out
    a = [x for x, _ in paires]
    b = [y for _, y in paires]
    out['accord_brut'] = sum(1 for x, y in paires if x == y) / n
    out['kappa'] = kappa(a, b)
    m = {x: {y: 0 for y in etiquettes} for x in etiquettes}
    for x, y in paires:
        m[x][y] += 1
    out['matrice_lignes_A_colonnes_B'] = m
    # Bootstrap : rééchantillonnage des éléments avec remise, graine fixe, N_BOOT tirages.
    rng = random.Random(GRAINE)
    vals, ecartes = [], 0
    for _ in range(N_BOOT):
        tir = [paires[rng.randrange(n)] for _ in range(n)]
        k = kappa([x for x, _ in tir], [y for _, y in tir])
        if k is None:
            ecartes += 1
        else:
            vals.append(k)
    if vals:
        ic = {'bas': quantile(vals, 0.025), 'haut': quantile(vals, 0.975)}
    else:
        ic = {'bas': None, 'haut': None}
    ic.update({'tirages': N_BOOT, 'tirages_ecartes_kappa_indefini': ecartes, 'graine': GRAINE})
    out['ic95_bootstrap'] = ic
    return out


def binariser(v, positif, negatif):
    return 'oui' if v in positif else negatif


# ------------------------------------------------------------------------------------------------------------ chargement

def charger(lang, who):
    chemin = ARCH / lang / who / f'reponses_{lang}_{who}.json'
    data = json.loads(chemin.read_text(encoding='utf-8'))
    if not isinstance(data, list):
        raise SystemExit(f'format inattendu : {chemin}')
    par_id = {}
    for obj in data:
        if not isinstance(obj, dict) or 'id' not in obj or 'e1' not in obj:
            raise SystemExit(f'objet mal formé dans {chemin} : {obj!r}')
        if obj['id'] in par_id:
            raise SystemExit(f'identifiant en double dans {chemin} : {obj["id"]}')
        if obj['e1'] not in VALEURS_E1:
            anomalie(f'{lang}/{who} {obj["id"]} : e1 hors valeurs : {obj["e1"]!r}')
        if 'e2' in obj and obj['e2'] not in VALEURS_E2:
            anomalie(f'{lang}/{who} {obj["id"]} : e2 hors valeurs : {obj["e2"]!r}')
        if obj['e1'] == 'non' and 'e2' in obj:
            anomalie(f'{lang}/{who} {obj["id"]} : e2 présent alors que e1 = non (e2 ignoré pour l\'accord)')
        if obj['e1'] in ('oui', 'incertain') and 'e2' not in obj:
            anomalie(f'{lang}/{who} {obj["id"]} : e1 = {obj["e1"]} sans e2')
        par_id[obj['id']] = obj
    return data, par_id


def ids_feuille(lang):
    d = json.loads((FEUILLES / f'sens_{lang}.json').read_text(encoding='utf-8'))
    return [e['id'] for e in d['elements']]


# ------------------------------------------------------------------------------------------------------------- une langue

def traiter(lang):
    _, A = charger(lang, 'A')
    _, B = charger(lang, 'B')
    ids_f = ids_feuille(lang)
    if len(ids_f) != len(set(ids_f)):
        raise SystemExit(f'identifiants en double dans la feuille {lang}')
    if set(A) != set(B):
        raise SystemExit(f'{lang} : ensembles d\'identifiants A et B différents')
    if set(A) != set(ids_f):
        raise SystemExit(f'{lang} : identifiants des réponses différents de la feuille')
    if len(ids_f) != 120:
        anomalie(f'{lang} : effectif de la feuille = {len(ids_f)} (attendu 120)')

    # E1 : sur tous les éléments, dans l'ordre de la feuille.
    e1_paires = [(A[i]['e1'], B[i]['e1']) for i in ids_f]
    e1_3 = mesure(e1_paires, VALEURS_E1)
    e1_b1 = mesure([(binariser(x, {'oui'}, 'autre'), binariser(y, {'oui'}, 'autre')) for x, y in e1_paires], ('oui', 'autre'))
    e1_b2 = mesure([(binariser(x, {'oui', 'incertain'}, 'non'), binariser(y, {'oui', 'incertain'}, 'non')) for x, y in e1_paires],
                   ('oui', 'non'))

    # E2 : éléments où les deux annotateurs ont un E2.
    both = [i for i in ids_f if 'e2' in A[i] and 'e2' in B[i]]
    only_A = [i for i in ids_f if 'e2' in A[i] and 'e2' not in B[i]]
    only_B = [i for i in ids_f if 'e2' in B[i] and 'e2' not in A[i]]
    neither = [i for i in ids_f if 'e2' not in A[i] and 'e2' not in B[i]]
    e2 = mesure([(A[i]['e2'], B[i]['e2']) for i in both], VALEURS_E2)

    # Effectif à adjuger (contrôle croisé avec adjudication/ : même règle).
    def a_adjuger(i):
        a, b = A[i], B[i]
        if a['e1'] != b['e1'] or a.get('e2') != b.get('e2'):
            return True
        return 'incertain' in (a['e1'], b['e1'], a.get('e2'), b.get('e2'))

    adj = [i for i in ids_f if a_adjuger(i)]

    return {
        'langue': lang,
        'effectifs': {'elements_feuille': len(ids_f), 'reponses_A': len(A), 'reponses_B': len(B)},
        'E1_trois_categories': e1_3,
        'E1_binarise_oui_contre_non_ou_incertain': e1_b1,
        'E1_binarise_oui_ou_incertain_contre_non': e1_b2,
        'E2': e2,
        'E2_presence': {
            'deux_E2': len(both),
            'seulement_A_a_un_E2': len(only_A),
            'seulement_B_a_un_E2': len(only_B),
            'aucun_E2': len(neither),
            'ids_seulement_A_a_un_E2': sorted(only_A),
            'ids_seulement_B_a_un_E2': sorted(only_B),
        },
        'effectif_a_adjuger': len(adj),
        'ids_a_adjuger': sorted(adj),
    }


# -------------------------------------------------------------------------------------------------------------- sorties

def fmt(x, nd=4):
    if x is None:
        return 'indéfini'
    return f'{x:.{nd}f}'.replace('.', ',')


def ic_txt(m):
    ic = m.get('ic95_bootstrap')
    if not ic or ic['bas'] is None:
        return 'indéfini'
    return f"[{fmt(ic['bas'])} ; {fmt(ic['haut'])}]"


def tableau(m, etiquettes):
    if not m.get('matrice_lignes_A_colonnes_B'):
        return '(effectif nul)\n'
    mat = m['matrice_lignes_A_colonnes_B']
    lignes = ['| A \\ B | ' + ' | '.join(etiquettes) + ' |', '|' + '---|' * (len(etiquettes) + 1)]
    for x in etiquettes:
        lignes.append(f'| {x} | ' + ' | '.join(str(mat[x][y]) for y in etiquettes) + ' |')
    return '\n'.join(lignes) + '\n'


def ecrire_md(res, chemin):
    L = []
    L.append('# Accord M1(c) avant adjudication')
    L.append('')
    L.append('Mesure externe (script `accord_m1c.py`, bibliothèque standard). Aucune adjudication, aucune feuille modifiée.')
    L.append('Unité : élément (un identifiant). Annotateurs : A et B. κ de Cohen ; IC à 95 % par bootstrap sur les éléments '
             f'({N_BOOT} tirages, graine {GRAINE}). Les réponses lues sont les copies archivées dans `annotations_initiales/`.')
    L.append('')
    for r in res['langues']:
        lang = r['langue']
        L.append(f'## Langue {lang}')
        L.append('')
        L.append(f"Effectifs : {r['effectifs']['elements_feuille']} éléments dans la feuille ; "
                 f"{r['effectifs']['reponses_A']} réponses de A, {r['effectifs']['reponses_B']} de B.")
        L.append('')
        e1 = r['E1_trois_categories']
        L.append('### E1, trois catégories (oui / non / incertain)')
        L.append('')
        L.append(f"- n = {e1['n']} ; accord brut = {fmt(e1['accord_brut'])} ; κ = {fmt(e1['kappa'])} ; IC 95 % κ = {ic_txt(e1)}")
        L.append(f"- tirages bootstrap écartés (κ indéfini) : {e1['ic95_bootstrap']['tirages_ecartes_kappa_indefini']}")
        L.append('')
        L.append(tableau(e1, VALEURS_E1))
        for cle, titre in (('E1_binarise_oui_contre_non_ou_incertain', 'E1 binarisé : oui contre non ∪ incertain'),
                           ('E1_binarise_oui_ou_incertain_contre_non', 'E1 binarisé : oui ∪ incertain contre non')):
            b = r[cle]
            L.append(f'### {titre}')
            L.append('')
            L.append(f"- n = {b['n']} ; accord brut = {fmt(b['accord_brut'])} ; κ = {fmt(b['kappa'])} ; IC 95 % κ = {ic_txt(b)}")
            L.append('')
            L.append(tableau(b, ('oui', 'autre') if 'contre_non_ou' in cle else ('oui', 'non')))
        e2 = r['E2']
        p = r['E2_presence']
        L.append('### E2 (éléments où les deux annotateurs ont un E2)')
        L.append('')
        L.append(f"- n = {e2['n']} ; accord brut = {fmt(e2['accord_brut'])} ; κ = {fmt(e2['kappa'])} ; IC 95 % κ = {ic_txt(e2)}")
        L.append(f"- tirages bootstrap écartés (κ indéfini) : {e2['ic95_bootstrap']['tirages_ecartes_kappa_indefini'] if e2.get('ic95_bootstrap') else 'sans objet'}")
        L.append('')
        L.append(tableau(e2, VALEURS_E2))
        L.append('Présence de E2 (compté à part, hors κ E2) :')
        L.append('')
        L.append(f"- deux E2 : {p['deux_E2']} ; seulement A a un E2 : {p['seulement_A_a_un_E2']} ; "
                 f"seulement B a un E2 : {p['seulement_B_a_un_E2']} ; aucun E2 : {p['aucun_E2']}")
        L.append('')
        L.append(f"Éléments à adjuger (A et B diffèrent sur E1 ou E2, présence comprise, ou un « incertain ») : **{r['effectif_a_adjuger']}**")
        L.append('')
    L.append('## Anomalies')
    L.append('')
    if ANOMALIES:
        for a in ANOMALIES:
            L.append(f'- {a}')
    else:
        L.append('Aucune anomalie de format.')
    L.append('')
    chemin.write_text('\n'.join(L), encoding='utf-8')


def main():
    SORTIE.mkdir(parents=True, exist_ok=True)
    langues = [traiter('fr'), traiter('en')]
    res = {
        'mesure': 'M1(c) accord avant adjudication',
        'methode': {'kappa': 'Cohen nominal', 'ic95': f'bootstrap percentiles, {N_BOOT} tirages, graine {GRAINE}, '
                                                       'rééchantillonnage des éléments'},
        'anomalies': ANOMALIES,
        'langues': langues,
    }
    (SORTIE / 'resultats_accord_m1c.json').write_text(
        json.dumps(res, ensure_ascii=False, indent=2, sort_keys=True) + '\n', encoding='utf-8')
    ecrire_md(res, SORTIE / 'RESULTATS_ACCORD_M1C.md')
    print('ok', [(r['langue'], r['effectif_a_adjuger']) for r in langues], 'anomalies', len(ANOMALIES))


if __name__ == '__main__':
    main()
