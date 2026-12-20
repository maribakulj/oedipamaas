"""Tirage de l'échantillon de la campagne c5 du 19/12 (CAMPAGNE_C5_1912.md § 4.3 ; graine 20261219) et réemploi des annotations du 14/12.

    python3 -I 02_tirage.py POPULATION.jsonl SORTIE_DIR DIR_1412

DIR_1412 = bancs_phase1/v3/precision_codage_libre (echantillon/cle.json, annotations/{fr,en}_{A,B}.json, adjudication/decisions.json).
Écrit tirage.json (tous les couples tirés, avec cellule, effectifs, poids d'inclusion) et reemplois.json (couples tirés déjà annotés le 14/12, avec leur
référence adjugée ; ils ne vont pas sur les feuilles).

Règles (§ 4.3) citées :
- strates : langue x classe (commun, perdu, gagne, transitoire) x S1/S2 ; effectifs par langue : commun S1 30, S2 30 ; perdu S1 20, S2 30 ;
  gagne S1 20, S2 30 ; transitoire 20 ; une strate plus petite que son effectif est prise entière.
- Si le budget total dépasse 520 nouveaux couples, effectifs réduits proportionnellement AVANT le tirage (plus fort reste).
- Tirage uniforme sans remise dans chaque cellule, graine 20261219 (une seule instance random.Random), couples triés par (fiche, type, notation)
  avant tirage.
- Réemploi : un couple tiré identique (langue, fiche, type_de_texte, notation) à l'un des 200 couples du 14/12 reçoit la référence adjugée du 14/12
  (accord des deux annotateurs, sinon décision de l'adjudicateur ; règle de mesurer_precision.py du 14/12), marqué reemploi_1412.
Détail de mise en œuvre consigné (non prévu littéralement par le protocole) : dans une strate (langue, classe, S) qui réunit plusieurs signatures,
l'effectif est réparti entre signatures proportionnellement à leur effectif, plus fort reste (égalité départagée par l'ordre des signatures), pour que chaque
transition soit représentée. La cellule de tirage et de pondération est donc (langue, classe, S, signature) ; poids d'inclusion = N_cellule / n_cellule,
où n_cellule compte les couples réemployés (ils sont tirés comme les autres).
Cas non prévu : une classe transitoire non vide n'a pas de règle claire sur S1/S2 (« transitoire 20 ») : le script s'arrête (la population n'en a aucune).

DEUXIÈME PHASE (complément, règle de l'orchestrateur du 20/12, avant toute annotation ; ÉCART DE MISE EN ŒUVRE au protocole, consigné comme tel) :
justification : le § 4.3 ne donne pas de strate aux filtres A-pref et A-lex du § 3 ; leur précision serait sinon estimée sur une poignée d'éléments.
- dans les seules cellules « commun » (présentes dans E0 et E7), chaque cellule (langue, S, signature) est subdivisée selon le motif de filtres : fr :
  (a_pref_rang, a_lex) ; en : a_pref_rang ; null compte comme faux (non retenu), le nombre de null est rapporté ;
- les couples de la première phase restent tirés ; dans chaque sous-cellule on tire en plus, uniformément sans remise parmi les couples non encore tirés,
  ce qui manque pour atteindre 15 éléments (toute la sous-cellule si elle est plus petite), avec random.Random("20261219:complement"), sous-cellules
  dans l'ordre trié de leur nom, candidats dans l'ordre canonique trié (fiche, type, notation) ;
- poids des couples des cellules « commun » : N_sous-cellule / n_sous-cellule (tirage uniforme conditionnel à n_sous-cellule ; sans biais : voir tests/test_c5.py) ;
  les autres cellules gardent leurs poids ; champs phase (1 ou 2) et cellule_phase1 conservés ;
- si le complément dépasse 250 éléments, le script s'arrête (code 4) avant d'écrire quoi que ce soit.
Les graines : phase 1 random.Random(20261219) inchangée (mêmes couples qu'avant le complément) ; phase 2 random.Random("20261219:complement")."""
import json, sys, random, pathlib, fractions, collections

GRAINE = 20261219
GRAINE_COMPLEMENT = '20261219:complement'
CIBLE_SOUS_CELLULE = 15
PLAFOND_COMPLEMENT = 250
BUDGET = 520
LANGUES = ('fr', 'en')
CLASSES = ('commun', 'perdu', 'gagne', 'transitoire')
STRATES = ('S1', 'S2')
CIBLE = {('commun', 'S1'): 30, ('commun', 'S2'): 30, ('perdu', 'S1'): 20, ('perdu', 'S2'): 30, ('gagne', 'S1'): 20, ('gagne', 'S2'): 30}



def motif_filtres(p):
    """Motif de filtres d'un couple de E7 (règle du 20/12, deuxième phase) : fr (a_pref_rang, a_lex) ; en a_pref_rang ; null (None) compte comme faux."""
    pr = 1 if p['a_pref_rang'] else 0
    if p['langue'] == 'fr':
        return 'pr%dlx%d' % (pr, 1 if p['a_lex'] else 0)
    return 'pr%d' % pr


def repartir(total, effectifs, cles):
    """plus fort reste ; égalité départagée par l'ordre de cles"""
    n = sum(effectifs[c] for c in cles)
    exact = {c: fractions.Fraction(effectifs[c] * total, n) for c in cles}
    q = {c: int(exact[c]) for c in cles}
    reste = total - sum(q.values())
    for c in sorted(cles, key=lambda c: (-(exact[c] - q[c]), cles.index(c)))[:reste]:
        q[c] += 1
    assert sum(q.values()) == total
    return q


def ordre_canonique(p):
    return (p['fiche'], p['type_de_texte'], p['notation'])


def phase1(pop, graine=GRAINE):
    """Tirage du § 4.3 (première phase, inchangée). Retourne (tirage, detail, budget, cible)."""
    if any(p['classe'] == 'transitoire' for p in pop):
        raise SystemExit("classe transitoire non vide : le protocole (« transitoire 20 », sans S1/S2) est inapplicable tel quel ; arrêt et rapport")
    cellules = collections.defaultdict(list)
    for p in pop:
        cellules[(p['langue'], p['classe'], p['strate'], p['signature'])].append(p)
    for c in cellules.values():
        c.sort(key=ordre_canonique)
    strates = collections.defaultdict(list)
    for (lg, cl, s, sig) in sorted(cellules):
        strates[(lg, cl, s)].append(sig)

    # --- effectifs visés par strate (budget § 4.3)
    cible = {(lg, cl, s): CIBLE[(cl, s)] for lg in LANGUES for cl in ('commun', 'perdu', 'gagne') for s in STRATES}
    N_strate = {k: sum(len(cellules[(k[0], k[1], k[2], sig)]) for sig in strates.get(k, [])) for k in cible}
    prevu = {k: min(cible[k], N_strate[k]) for k in cible}
    budget = {'plafond': BUDGET, 'total_prevu_avant_reduction': sum(prevu.values()), 'reduction_appliquee': False}
    if sum(prevu.values()) > BUDGET:
        cles = sorted(prevu)
        red = repartir(BUDGET, prevu, cles)      # réduction proportionnelle avant tirage
        prevu = {k: min(prevu[k], red[k]) for k in cles}
        budget['reduction_appliquee'] = True
    budget['total_prevu'] = sum(prevu.values())

    rng = random.Random(graine)
    tirage = []
    detail = {}
    non_representees = []
    for lg in LANGUES:
        for cl in CLASSES:
            for s in STRATES:
                k = (lg, cl, s)
                if k not in strates:
                    continue
                sigs = strates[k]
                eff = {sig: len(cellules[(lg, cl, s, sig)]) for sig in sigs}
                q = repartir(prevu[k], eff, sigs)
                for sig in sigs:
                    cell = cellules[(lg, cl, s, sig)]
                    nom = '%s|%s|%s|%s' % (lg, cl, s, sig)
                    detail[nom] = {'population': eff[sig], 'effectif_strate_vise': prevu[k], 'population_strate': N_strate[k], 'echantillon': q[sig],
                                   'poids_inclusion': str(fractions.Fraction(eff[sig], q[sig])) if q[sig] else None}
                    if q[sig] == 0:
                        non_representees.append(nom)
                        continue
                    for p in rng.sample(cell, q[sig]):
                        t = dict(p)
                        t.update({'cellule': nom, 'cellule_phase1': nom, 'phase': 1, 'N_cellule': eff[sig], 'n_cellule': q[sig], 'poids': eff[sig] / q[sig],
                                  'poids_fraction': str(fractions.Fraction(eff[sig], q[sig]))})
                        tirage.append(t)
    if non_representees:
        raise SystemExit("cellule non représentée par le quota (protocole inapplicable sans règle de minimum) : %s" % non_representees)
    return tirage, detail, budget, cible


def complement(pop, tirage1, graine=GRAINE_COMPLEMENT):
    """Deuxième phase (règle du 20/12 ; écart de mise en œuvre au § 4.3). Retourne (tirage, sous_cellules) : tirage = les couples de la première phase
    (inchangés, dans le même ordre) puis ceux du complément ; les couples « commun » portent la cellule langue|commun|S|signature|motif, N, n et le poids
    N_sous-cellule / n_sous-cellule ; sous_cellules = détail par sous-cellule."""
    sous = collections.defaultdict(list)
    for p in pop:
        if p['classe'] == 'commun':
            sous[(p['langue'], 'commun', p['strate'], p['signature'], motif_filtres(p))].append(p)
    for c in sous.values():
        c.sort(key=ordre_canonique)
    cle = lambda t: (t['langue'], t['fiche'], t['type_de_texte'], t['notation'])
    tires = {cle(t) for t in tirage1}
    deja = collections.Counter()
    for t in tirage1:
        if t['classe'] == 'commun':
            deja[(t['langue'], 'commun', t['strate'], t['signature'], motif_filtres(t))] += 1
    rng = random.Random(graine)
    ajout = []
    detail = {}
    for k in sorted(sous):
        cell = sous[k]
        N = len(cell)
        m = deja[k]
        manque = max(0, min(CIBLE_SOUS_CELLULE, N) - m)
        candidats = [p for p in cell if cle(p) not in tires]      # ordre canonique trié
        assert manque <= len(candidats)
        nom = '|'.join(k)
        for p in rng.sample(candidats, manque):
            ajout.append((nom, p))
        detail[nom] = {'population': N, 'cellule_phase1': '|'.join(k[:4]), 'effectif_vise': CIBLE_SOUS_CELLULE, 'phase1': m, 'phase2': manque, 'echantillon': m + manque,
                       'poids_inclusion': str(fractions.Fraction(N, m + manque))}
    out = [dict(t) for t in tirage1]
    for t in out:
        if t['classe'] == 'commun':
            nom = '|'.join((t['langue'], 'commun', t['strate'], t['signature'], motif_filtres(t)))
            t['cellule'] = nom
    for nom, p in ajout:
        t = dict(p)
        t.update({'cellule': nom, 'cellule_phase1': '|'.join(nom.split('|')[:4]), 'phase': 2})
        out.append(t)
    for t in out:
        if t['classe'] == 'commun':
            d = detail[t['cellule']]
            t.update({'N_cellule': d['population'], 'n_cellule': d['echantillon'], 'poids': d['population'] / d['echantillon'],
                      'poids_fraction': d['poids_inclusion']})
        t['motif_filtres'] = motif_filtres(t) if t['classe'] == 'commun' else None
    return out, detail


def main(argv):
    pop = [json.loads(l) for l in open(argv[0], encoding='utf-8')]
    sortie = pathlib.Path(argv[1])
    D14 = pathlib.Path(argv[2])
    tirage1, detail1, budget, cible = phase1(pop)
    tirage, sous = complement(pop, tirage1)
    n_compl = sum(1 for t in tirage if t['phase'] == 2)
    if n_compl > PLAFOND_COMPLEMENT:
        print("ESCALADE : le complément (%d) dépasse %d ; effectifs par sous-cellule : %s" % (n_compl, PLAFOND_COMPLEMENT, json.dumps({k: v['phase2'] for k, v in sous.items()})))
        sys.exit(4)
    detail = {k: v for k, v in detail1.items() if '|commun|' not in k}
    detail.update(sous)
    nulls = collections.Counter()
    for p in pop:
        if p['classe'] == 'commun':
            for ch in ('a_pref_historique', 'a_pref_rang') + (('a_lex',) if p['langue'] == 'fr' else ()):
                if p[ch] is None:
                    nulls['%s|%s|%s' % (p['langue'], p['strate'], ch)] += 1
    # --- réemploi du 14/12
    cle14 = json.load(open(D14 / 'echantillon' / 'cle.json', encoding='utf-8'))
    dec = {d['id']: d for d in json.load(open(D14 / 'adjudication' / 'decisions.json', encoding='utf-8'))}
    ref14 = {}
    for lg in LANGUES:
        A = {r['id']: r for r in json.load(open(D14 / 'annotations' / ('%s_A.json' % lg), encoding='utf-8'))}
        B = {r['id']: r for r in json.load(open(D14 / 'annotations' / ('%s_B.json' % lg), encoding='utf-8'))}
        for i in A:
            a, b = A[i], B[i]
            if a['reponse'] == b['reponse'] and a.get('specificite') == b.get('specificite'):
                ref14[i] = {'reponse': a['reponse'], 'specificite': a.get('specificite'), 'origine': 'accord'}
            else:
                ref14[i] = {'reponse': dec[i]['reponse'], 'specificite': dec[i].get('specificite'), 'origine': 'adjudication'}
    assert set(ref14) == set(cle14)
    par_couple14 = {(v['langue'], v['fiche'], v['type_de_texte'], v['notation']): i for i, v in cle14.items()}
    assert len(par_couple14) == 200

    reemplois = []
    for t in tirage:
        k = (t['langue'], t['fiche'], t['type_de_texte'], t['notation'])
        t['reemploi_1412'] = k in par_couple14
        t['id_1412'] = par_couple14.get(k)
        if t['reemploi_1412']:
            r = ref14[t['id_1412']]
            reemplois.append(dict(t, reponse=r['reponse'], specificite=r['specificite'], origine_reference_1412=r['origine'], marque='reemploi_1412'))

    # information : combien des 200 couples du 14/12 sont dans chaque état (par la signature de U)
    par_cle_pop = {(p['langue'], p['fiche'], p['type_de_texte'], p['notation']): p for p in pop}
    info = {'couples_1412': 200, 'dans_U': 0, 'hors_U': 0, 'par_etat': {'E%d' % i: {'fr': 0, 'en': 0} for i in range(8)}, 'hors_U_par_langue_type': collections.Counter()}
    for k in par_couple14:
        p = par_cle_pop.get(k)
        if p is None:
            info['hors_U'] += 1
            info['hors_U_par_langue_type']['%s|%s' % (k[0], k[2])] += 1
            continue
        info['dans_U'] += 1
        for i, c in enumerate(p['signature']):
            if c == '1':
                info['par_etat']['E%d' % i][k[0]] += 1
    info['hors_U_par_langue_type'] = dict(sorted(info['hors_U_par_langue_type'].items()))

    ecart = ("ÉCART DE MISE EN ŒUVRE au protocole (CAMPAGNE_C5_1912.md § 4.3), règle de l'orchestrateur du 20/12, avant toute annotation : le § 4.3 ne donne pas de strate "
             "aux filtres A-pref et A-lex du § 3 ; leur précision serait sinon estimée sur une poignée d'éléments. Deuxième phase de stratification dans les seules cellules commun : "
             "sous-cellules par motif de filtres (fr : a_pref_rang x a_lex ; en : a_pref_rang ; null compté comme faux), complément jusqu'à %d éléments par sous-cellule "
             "(toute la sous-cellule si plus petite), random.Random('%s'), poids N_sous-cellule / n_sous-cellule ; les couples de la première phase restent tirés." % (CIBLE_SOUS_CELLULE, GRAINE_COMPLEMENT))
    json.dump({'graine': GRAINE, 'graine_complement': GRAINE_COMPLEMENT, 'python': sys.version.split()[0], 'budget': budget, 'cellules': detail, 'cellules_phase1': detail1,
               'cible_par_strate': {'|'.join(k): v for k, v in sorted(cible.items())},
               'detail_de_mise_en_oeuvre': "répartition de l'effectif d'une strate entre signatures proportionnellement à leur effectif, plus fort reste ; cellule de tirage = langue|classe|S|signature (phase 1) ; "
                                           "dans les cellules commun, cellule de tirage et de pondération = langue|commun|S|signature|motif (phase 2)",
               'ecart_de_mise_en_oeuvre': ecart,
               'complement': {'nombre': n_compl, 'plafond_escalade': PLAFOND_COMPLEMENT, 'par_sous_cellule': {k: v['phase2'] for k, v in sous.items()},
                              'nulls_dans_cellules_commun': dict(sorted(nulls.items()))},
               'nombre_tire': len(tirage), 'nombre_phase1': sum(1 for t in tirage if t['phase'] == 1), 'nombre_reemplois': len(reemplois), 'nombre_nouveaux': len(tirage) - len(reemplois),
               'info_1412_dans_les_etats': info, 'tirage': tirage},
              open(sortie / 'tirage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    json.dump(reemplois, open(sortie / 'reemplois.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    open(sortie / 'notations_tirees.txt', 'w', encoding='utf-8').write('\n'.join(sorted({t['notation'] for t in tirage})) + '\n')
    print(json.dumps({'tires': len(tirage), 'phase1': sum(1 for t in tirage if t['phase'] == 1), 'complement': n_compl, 'reemplois': len(reemplois), 'budget': budget}), len(detail))


if __name__ == '__main__':
    main(sys.argv[1:])
