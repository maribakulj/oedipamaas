"""Ablation A-lex (campagne c5 du 19/12 ; docs/mesures/CAMPAGNE_C5_1912.md, § 3) : pour chaque couple FRANÇAIS conclu de E7, l'indicateur « au moins une preuve dont
chaque appui lexical français a deux signaux indépendants », d'après le classement de outils/k/classer_alignements.pl (PR #50, non modifié).

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5 ; écrite avant l'implémentation) : ce script joint des sorties de mesure (JSONL de E7, TSV du classement) ;
outillage d'expérimentation de la campagne, hors du moteur, comme etats/scripts_communs/*.py. Les clés de recherche d'un mot (celles de K) viennent de
etats/E7_pref/scripts/rangs_des_appuis.pl (Prolog, code de E7) ; le classement vient de l'outil Prolog de la PR #50.

Chaîne (voir etats/E7_lex/JOURNAL.md) :
    1. swipl outils/k/classer_alignements.pl --k etats/E7/k --sortie etats/E7_lex/sorties --synsets ... (worktree de la PR #50)
    2. python3 -I filtre_a_lex.py appuis  E7 APPUIS.jsonl
    3. swipl etats/E7_pref/scripts/rangs_des_appuis.pl BASE APPUIS.jsonl CLES.jsonl                 (les clés de recherche de chaque mot : champ `cles`)
    4. python3 -I filtre_a_lex.py filtre  E7 SORTIES_DU_CLASSEMENT CLES.jsonl SORTIE.jsonl

DÉFINITIONS (lectures de la spécification ; chacune est portée par un champ de la sortie, aucune n'est cachée)
  - appui lexical français d'une preuve : un appui `j` de la preuve (champ `ps` de E7) dont le lien est lexical (chemin ou couverture), langue du texte `fr`.
  - son classement : le couple (clé de recherche du mot, synset du sens témoin S0) du classement de la PR (couples.tsv ; un couple est la « unité de vote » de K, le triplet
    (entrée DBnary, traduction, synset) d'une PR étant un de ses appuis). Un sens témoin S0 de K (nœud entier, convention wn30_pos_offset : chiffre de catégorie puis le
    décalage) est le synset `wn30:DECALAGE-n` quand la catégorie est 1. « deux signaux indépendants » = la classe `couple_corrobore` de O3-A (= un appui `corrobore` :
    S2 et (S1 ou S7), PR #50 ; S1 + S7 sans S2 est `incertain`, raison `deux_signaux_non_independants`, donc non indépendant). C'est la variante O3-A-R1 (aucun retrait),
    la variante O3-A+ est notée à part (champ `classe_o3a_plus`).
  - un appui de catégorie autre que `n` (verbe, adjectif, relation) est HORS du périmètre du classement (alignements nominaux) : classe `hors_perimetre_categorie`, jamais
    `couple_corrobore`. Un couple (clé, synset) absent du classement : `absent_du_classement`.
  - une clé de recherche : un mot du texte a plusieurs clés (k/cles.pl:cles_du_lemme/2, celles de K) ; l'appui reçoit la meilleure classe parmi les couples (clé, synset) trouvés.
  - champs de sortie : `a_lex` : true si au moins une preuve a au moins un appui lexical français et tous sont `couple_corrobore` ; false si aucune preuve n'a cette propriété
    et toutes ont au moins un appui lexical français ; null si aucune preuve n'a cette propriété et que l'une d'elles n'a aucun appui lexical français (la vacuité n'est
    pas tranchée ici) ; `a_lex_avec_vacuite` : la lecture où une preuve sans appui lexical français satisfait la condition ; `a_lex_nominaux_seuls` : la lecture où seuls
    les appuis nominaux comptent (au moins un appui nominal, tous `couple_corrobore`).
"""
import json, sys, os, csv, collections

csv.field_size_limit(sys.maxsize)


def lire_jsonl(chemin):
    with open(chemin, encoding='utf-8') as f:
        for l in f:
            if l.strip():
                yield json.loads(l)


def charger_alternatives(chemin):
    return {d['id']: d for d in lire_jsonl(chemin)}


def appuis_fr_d_un_code(code, alts):
    """[[appui, ...] par preuve] : les appuis lexicaux français (dicts lt, cat, w, t, k, s0) de chaque preuve du champ `ps` d'un code de E7"""
    res = []
    for p in code['ps']:
        res.append([{'lt': alts[j['c']]['lt'], 'cat': alts[j['c']]['cat'], 'w': alts[j['c']]['w'], 't': alts[j['c']]['t'], 'k': j['k'], 's0': str(j['s0'])}
                    for j in p['j'] if alts[j['c']]['lt'] == 'fr'])
    return res


def codes_fr(e7):
    """{(fiche, type_de_texte, notation): [appuis par preuve]} pour les textes français de codage_preuves.jsonl de E7 (conditionnels)"""
    alts = charger_alternatives(os.path.join(e7, 'alternatives.jsonl'))
    res = {}
    for d in lire_jsonl(os.path.join(e7, 'codage_preuves.jsonl')):
        if d['langue'] != 'fr' or d['v']['statut'] in ('interrompu', 'erreur'):
            continue
        for code in d['conditionnels']:
            k = (d['k'], d['g'], code['n'])
            assert k not in res
            res[k] = appuis_fr_d_un_code(code, alts)
    return res


def synset_de_s0(s0):
    """'110287213' -> 'wn30:10287213-n' (catégorie 1 seulement) ; None sinon"""
    if len(s0) == 9 and s0[0] == '1' and s0.isdigit():
        return 'wn30:%s-n' % s0[1:]
    return None


ORDRE_CLASSES = ['couple_corrobore', 'couple_incertain', 'couple_non_soutenu']


def charger_couples_tsv(chemin):
    """{(cle, synset): (classe O3-A-R1, classe O3-A+-R1)}"""
    r = {}
    with open(chemin, encoding='utf-8', newline='') as f:
        for ligne in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
            r[(ligne['cle'], ligne['synset'])] = (ligne['O3-A-R1_classe'], ligne['O3-A+-R1_classe'])
    return r


def charger_appuis_tsv(chemin, cles_utiles):
    """{(cle, synset): [(classe_o3a, raison_o3a, n2, s1, s7)]} pour les couples utiles seulement"""
    r = collections.defaultdict(list)
    with open(chemin, encoding='utf-8', newline='') as f:
        for ligne in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
            k = (ligne['cle'], ligne['synset'])
            if k in cles_utiles:
                r[k].append((ligne['classe_o3a'], ligne['raison_o3a'], ligne['n2'], ligne['s1'], ligne['s7']))
    return r


def classer_appui(a, cles, couples, appuis_tsv=None):
    """le classement d'un appui lexical français : dict classe, classe_o3a_plus, cle, synset, raisons"""
    if a['cat'] != 'n':
        return {'classe': 'hors_perimetre_categorie', 'classe_o3a_plus': None, 'synset': None, 'cle': None, 'raisons': []}
    syn = synset_de_s0(a['s0'])
    if syn is None:
        return {'classe': 'hors_perimetre_categorie', 'classe_o3a_plus': None, 'synset': None, 'cle': None, 'raisons': ['s0_hors_convention:' + a['s0']]}
    trouves = [(k, couples[(k, syn)]) for k in cles if (k, syn) in couples]
    if not trouves:
        return {'classe': 'absent_du_classement', 'classe_o3a_plus': None, 'synset': syn, 'cle': None, 'raisons': []}
    trouves.sort(key=lambda t: (ORDRE_CLASSES.index(t[1][0]) if t[1][0] in ORDRE_CLASSES else 99, t[0]))
    k, (cl, clp) = trouves[0]
    raisons = []
    if appuis_tsv is not None:
        raisons = sorted({'%s/%s/n2=%s/S1=%s/S7=%s' % (c, r, n2, s1, s7) for (c, r, n2, s1, s7) in appuis_tsv.get((k, syn), [])})
    return {'classe': cl, 'classe_o3a_plus': clp, 'synset': syn, 'cle': k, 'raisons': raisons, 'nombre_cles_appariees': len(trouves)}


def indicateurs(preuves_classees):
    """preuves_classees : [[classement d'appui, ...] par preuve] -> (a_lex, a_lex_avec_vacuite, a_lex_nominaux_seuls)"""
    def ok_strict(p):
        return len(p) > 0 and all(c['classe'] == 'couple_corrobore' for c in p)
    def ok_vacuite(p):
        return all(c['classe'] == 'couple_corrobore' for c in p)
    def ok_nominaux(p):
        n = [c for c in p if c['classe'] != 'hors_perimetre_categorie']
        return len(n) > 0 and all(c['classe'] == 'couple_corrobore' for c in n)
    if any(ok_strict(p) for p in preuves_classees):
        a = True
    elif any(len(p) == 0 for p in preuves_classees):
        a = None
    else:
        a = False
    return a, any(ok_vacuite(p) for p in preuves_classees), any(ok_nominaux(p) for p in preuves_classees)


def filtre(couples_e7, codes, cles_par_appui, couples, appuis_tsv=None):
    """une ligne par couple FRANÇAIS de E7 (exactement), dans l'ordre de couples_e7"""
    sortie = []
    for c in couples_e7:
        if c['langue'] != 'fr':
            continue
        preuves = codes[(c['fiche'], c['type_de_texte'], c['notation'])]
        classees, detail = [], []
        for p in preuves:
            cl = [classer_appui(a, cles_par_appui[(a['lt'], a['cat'], a['w'], a['s0'])], couples, appuis_tsv) for a in p]
            classees.append(cl)
            detail.append([{'w': a['w'], 't': a['t'], 'cat': a['cat'], 'k': a['k'], 's0': a['s0'], 'synset': x['synset'], 'cle': x['cle'], 'classe': x['classe'],
                            'classe_o3a_plus': x['classe_o3a_plus'], 'raisons': x['raisons']} for a, x in zip(p, cl)])
        a_lex, a_vac, a_nom = indicateurs(classees)
        sortie.append({'langue': 'fr', 'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'], 's1_b2': c['s1_b2'],
                       'a_lex': a_lex, 'a_lex_avec_vacuite': a_vac, 'a_lex_nominaux_seuls': a_nom,
                       'nombre_preuves': len(preuves),
                       'nombre_preuves_sans_appui_lexical_fr': sum(1 for p in preuves if not p),
                       'preuves': detail})
    return sortie


def comptes(lignes):
    c = collections.OrderedDict()
    for r in sorted(lignes, key=lambda r: not r['s1_b2']):
        strate = 'fr|%s' % ('S1' if r['s1_b2'] else 'S2')
        e = c.setdefault(strate, collections.Counter())
        e['couples'] += 1
        for champ in ('a_lex', 'a_lex_avec_vacuite', 'a_lex_nominaux_seuls'):
            e[champ + '=true'] += r[champ] is True
            e[champ + '=false'] += r[champ] is False
            e[champ + '=null'] += r[champ] is None
    return {k: dict(v) for k, v in c.items()}


def main(argv):
    cmd = argv[1]
    if cmd == 'appuis':
        e7, sortie = argv[2:4]
        vus = {}
        for ps in codes_fr(e7).values():
            for p in ps:
                for a in p:
                    vus[(a['lt'], a['cat'], a['w'], a['s0'])] = {'lt': a['lt'], 'cat': a['cat'], 'w': a['w'], 's0': a['s0']}
        with open(sortie, 'w', encoding='utf-8') as f:
            for k in sorted(vus):
                f.write(json.dumps(vus[k], ensure_ascii=False, sort_keys=True) + '\n')
        print(len(vus), 'appuis lexicaux français distincts')
    elif cmd == 'filtre':
        e7, sorties, cles_f, sortie = argv[2:6]
        cles = {(a['lt'], a['cat'], a['w'], str(a['s0'])): a['cles'] for a in lire_jsonl(cles_f)}
        couples = charger_couples_tsv(os.path.join(sorties, 'couples.tsv'))
        couples_e7 = list(lire_jsonl(os.path.join(e7, 'couples.jsonl')))
        codes = codes_fr(e7)
        utiles = set()
        for ps in codes.values():
            for p in ps:
                for a in p:
                    syn = synset_de_s0(a['s0'])
                    if a['cat'] == 'n' and syn:
                        for k in cles[(a['lt'], a['cat'], a['w'], a['s0'])]:
                            utiles.add((k, syn))
        appuis_tsv = charger_appuis_tsv(os.path.join(sorties, 'appuis.tsv'), utiles)
        lignes = filtre(couples_e7, codes, cles, couples, appuis_tsv)
        with open(sortie, 'w', encoding='utf-8') as f:
            for r in lignes:
                f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + '\n')
        cs = comptes(lignes)
        json.dump(cs, open(os.path.splitext(sortie)[0] + '.comptes.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
        print(json.dumps(cs, ensure_ascii=False, indent=1, sort_keys=True))
    else:
        raise SystemExit("usage : voir l'en-tête")


if __name__ == '__main__':
    main(sys.argv)
