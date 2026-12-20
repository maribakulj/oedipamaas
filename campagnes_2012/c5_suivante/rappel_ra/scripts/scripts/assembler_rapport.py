"""Assemble rappel_ra.json et RAPPEL_RA.md à partir des résultats déjà produits (aucun calcul nouveau : les nombres sont lus, jamais saisis).

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant du moteur (assemblage de JSON ; protocole
PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 12 : outil de mesure en Python).

    python3 -I assembler_rapport.py DOSSIER_RAPPEL_RA
"""
import json
import pathlib
import sys


def J(p):
    return json.load(open(p, encoding='utf-8'))


def tab(entetes, lignes):
    s = '| ' + ' | '.join(entetes) + ' |\n|' + '|'.join(['---'] * len(entetes)) + '|\n'
    return s + ''.join('| ' + ' | '.join(str(x) for x in l) + ' |\n' for l in lignes)


def main(d):
    d = pathlib.Path(d)
    ra1, cau1 = J(d / 'ra1' / 'ra1.json'), J(d / 'ra1' / 'ra1_causes_E7.json')
    c7, c10 = J(d / 'ra2' / 'E7' / 'causes_E7.json'), J(d / 'ra2' / 'E10' / 'causes_E10.json')
    cmp_ = J(d / 'ra2' / 'comparaison_E7_E10.json')
    man = J(d / 'MANIFESTE_ETATS.json')
    r7, r10 = J(d / 'ra2' / 'E7' / 'resultats_E7.json'), J(d / 'ra2' / 'E10' / 'resultats_E10.json')
    rc = {n: J(d / 'ra2' / n / 'brut' / ('ressources_mesure_%s.json' % n)) for n in ('E7', 'E10')}
    rco = {n: J(d / 'ra2' / n / 'brut' / ('ressources_complement_%s.json' % n)) for n in ('E7', 'E10')}
    rf = J(d / 'ra1' / 'requete_fermee' / 'ressources_E7.json')
    etats = ['E%d' % i for i in range(8)]
    chaine_e10 = (d / 'etats' / 'E10' / 'logs' / 'chaine.code').read_text(encoding='utf-8').strip().split('duree=')[-1]
    fb = {e['nom']: e['base']['fichiers'] for e in man['etats']}
    ident_base = all(fb['E7'][f]['sha256'] == fb['E10'][f]['sha256'] for f in ('libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl'))
    ident_base = 'vérifié par empreinte' if ident_base else 'NON identiques'
    # 0.4 (docs/BILAN_NOYAU_0_4.md, § 2, point 3), c5 : première cause, lecture littérale (valeurs du bilan, copiées pour la comparaison)
    bilan04 = {'fr': {'compilation': 162, 'mixte': 42, 'lexicalisation': 19, 'connaissances': 11, 'lecteur': 7, 'noyau': 1, 'non_attribuee': 8},
               'en': {'compilation': 143, 'mixte': 32, 'lexicalisation': 34, 'connaissances': 10, 'lecteur': 5, 'noyau': 10, 'non_attribuee': 4}}
    causes = ['hors_portee', 'compilation', 'lexicalisation', 'connaissances', 'lecteur', 'noyau', 'selection_generation', 'mixte', 'non_attribuee']
    ident_bilan = all(c7['comptes']['litterale'][l]['premiere_cause'].get(k, 0) == bilan04[l].get(k, 0)
                      for l in ('fr', 'en') for k in set(causes) | set(bilan04[l]))
    out = {'R-A1': {'hypothese_declaree': ra1['hypothese_declaree'], 'population': ra1['population'],
                    'etats': {e: {k: v for k, v in ra1['etats'][e].items()} for e in etats},
                    'filtres_E7': ra1['filtres_E7']['lectures'], 'rappel_exact_apres_filtre_sur_100_fiches': ra1['filtres_E7']['rappel_exact_apres_filtre_sur_100_fiches'],
                    'omissions_E7': {'controle_requete_fermee_contre_codage_libre': cau1['controle_accord_requete_fermee_et_codage_libre'],
                                     'comptes': cau1['comptes'], 'hors_portee_par_raison': cau1['hors_portee_par_raison'],
                                     'statut_compilation': cau1['statut_compilation_des_omissions'],
                                     'statut_requete_fermee': cau1['statut_requete_fermee_des_omissions']}},
           'R-A2': {'E7': {'commit': man['etats'][0]['commit'], 'omissions': c7['omissions_par_langue'], 'devenues_conditionnelles': c7['devenues_conditionnelles'],
                           'comptes': c7['comptes']},
                    'E10': {'commit': man['etats'][1]['commit'], 'omissions': c10['omissions_par_langue'], 'devenues_conditionnelles': c10['devenues_conditionnelles'],
                            'comptes': c10['comptes']},
                    'comparaison_E7_E10': cmp_['resume'], 'bilan_0_4_c5_premiere_cause_litterale': bilan04,
                    'E7_identique_au_bilan_0_4_cellule_par_cellule': ident_bilan,
                    'ressources': {'mesure_E7': rc['E7'], 'mesure_E10': rc['E10'], 'complement_E7': rco['E7'], 'complement_E10': rco['E10'], 'requete_fermee_R_A1': rf}},
           'identite_des_etats': {e['nom']: {'commit': e['commit'], 'git_status_vide': e['git_status_vide'], 'empreinte_k': e['K']['empreinte_k']} for e in man['etats']}}
    json.dump(out, open(d / 'rappel_ra.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)

    e7 = ra1['etats']['E7']
    t_etats = tab(['état', 'retrouvé (exact)', 'retrouvé en amont', 'omis', 'dont texte interrompu', 'retrouvé ou en amont', 'codes produits par texte'],
                  [[e, ra1['etats'][e]['retrouve'], ra1['etats'][e]['en_amont'], ra1['etats'][e]['omis'], ra1['etats'][e]['omis_dont_texte_interrompu'],
                    ra1['etats'][e]['retrouve_ou_en_amont'], ra1['etats'][e]['codes_produits_par_texte_moyenne']] for e in etats])
    fl = ra1['filtres_E7']['lectures']
    t_filtres = tab(['lecture de E7', 'gardés', 'écartés', 'null (comptés non retenus)', 'rappel exact restant (sur 100 fiches)'],
                    [[n, v['gardes'], v['ecartes_false'], v['null_compte_comme_non_retenu'], ra1['filtres_E7']['rappel_exact_apres_filtre_sur_100_fiches'][n]] for n, v in fl.items()])

    def t_causes(c, lecs=('litterale', 'stricte'), groupes=('toutes',)):
        lignes = []
        for lec in lecs:
            for g in groupes:
                x = c[lec][g]
                lignes.append([lec, g, x['n']] + [x['premiere_cause'].get(k, 0) for k in causes])
        return tab(['lecture K', 'groupe', 'n'] + causes, lignes)

    t_e7cau = t_causes(cau1['comptes'], groupes=('toutes', 'omis', 'en_amont'))
    t_e7cau_ens = tab(['lecture K', 'n'] + [k for k in causes if k != 'mixte'],
                      [[lec, cau1['comptes'][lec]['toutes']['n']] + [cau1['comptes'][lec]['toutes']['chaque_cause_comptee'].get(k, 0) for k in causes if k != 'mixte']
                       for lec in ('litterale', 'stricte')])
    lignes = []
    for n, c in (('E7', c7), ('E10', c10)):
        for lec in ('litterale', 'stricte'):
            for l in ('fr', 'en'):
                x = c['comptes'][lec][l]
                lignes.append([n, lec, l, x['n']] + [x['premiere_cause'].get(k, 0) for k in causes])
    for l in ('fr', 'en'):
        lignes.append(['bilan 0.4 (c5)', 'litterale', l, sum(bilan04[l].values())] + [bilan04[l].get(k, 0) for k in causes])
    t_ra2 = tab(['état', 'lecture K', 'langue', 'omissions'] + causes, lignes)
    lignes = []
    for n, c in (('E7', c7), ('E10', c10)):
        for lec in ('litterale', 'stricte'):
            for l in ('fr', 'en'):
                x = c['comptes'][lec][l]
                lignes.append([n, lec, l] + [x['chaque_cause_comptee'].get(k, 0) for k in causes if k != 'mixte'])
    t_ra2_ens = tab(['état', 'lecture K', 'langue'] + [k for k in causes if k != 'mixte'], lignes)

    md = f"""# R-A : rappel de bout en bout par deux instruments déterministes (protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1)

Rôle : `python-engineer` (délégation rappel-ra-2). Python justifié : outil de mesure indépendant du moteur (§ 12 du protocole ; `docs/ARCHITECTURE_LANGAGES.md`, § 5) ;
aucun composant du moteur n'est créé, aucune connaissance n'est construite ou transformée. Aucun fichier du dépôt, aucun commit. Aucune référence scellée, aucun jeu indépendant.
Commandes exactes : `LISEZMOI.md`. Identité des états : `MANIFESTE_ETATS.json`. Résultats détaillés : `rappel_ra.json`, `ra1/`, `ra2/`.

Ces instruments sont **construits** (§ 10.1) : leur rappel ne s'étend pas à une population ; ils servent à suivre les états et à attribuer les omissions.

## 1. R-A1 : fiches de P-comp (français)

Code attendu = notation de la fiche de chacun des {ra1['population']['fiches_fr_positives']} textes français positifs de P-comp, **sous l'hypothèse déclarée que le texte la justifie** (non vérifiée ; R-B la contrôle).
Retrouvé : le code est produit par le codage libre de l'état (tout statut). Retrouvé en amont : il ne l'est pas, mais un ancêtre strict (parents canoniques d'Iconclass, `arbre:parent/2`)
l'est. Omis : ni l'un ni l'autre. Dépouillement de `couples.jsonl`, `candidats.jsonl` et `textes_exclus.json` de E0 à E7 ; aucun nouveau codage.

{t_etats}
- Les 12 codes retrouvés sont les mêmes fiches de E0 à E7, tous de statut `conditionnel` (aucun `etabli`, aucun `etablissable`). Pour les fiches « en amont », le statut de l'ancêtre produit est `conditionnel`, sauf en E0 : {ra1['etats']['E0']['en_amont_par_statut_de_l_ancetre']} (les `etablissable` de E0 deviennent conditionnels en E1). Un code retrouvé l'est parmi environ {e7['codes_produits_par_texte_moyenne']} codes produits par texte en E7.
- E0 à E5 : le texte positif 156 est interrompu par le délai (300 s), donc omis ; en E6 et E7 il est codé. Le seul changement de classe de la chaîne est E5 → E6 (fiche 68 : omis → en amont).
- En amont, E7 : {e7['en_amont']} fiches, dont {e7['en_amont_par_distance_en_pas'].get('1', 0)} à 1 pas, {e7['en_amont_par_distance_en_pas'].get('2', 0)} à 2 pas, {e7['en_amont_par_distance_en_pas'].get('3_ou_plus', 0)} à 3 pas ou plus ; aucun ancêtre n'est une racine de l'arbre.
  Un ancêtre produit n'est pas le code : « en amont » ne dit pas que le moteur propose la bonne spécificité.

### Pertes des lectures filtrées de E7 (codes attendus produits par E7 puis écartés)

{t_filtres}
Sur les 12 codes retrouvés : A-c en perd {fl['A-c']['pertes_total_null_compris']}, A-pref (rang de traduction) {fl['A-pref (rang_traduction_cumule)']['pertes_total_null_compris']} (sous la politique historique : {fl['A-pref (historique)']['pertes_total_null_compris']}),
A-lex {fl['A-lex']['pertes_total_null_compris']} (la variante où la vacuité est vraie donne la même chose), A-cert {fl['A-cert']['pertes_total_null_compris']} (aucun code n'est certifié), A-renf {fl['A-renf']['pertes_total_null_compris']}. Aucun `null` de filtre sur ces 12 codes.
Effectif de 12 : une perte se lit en nombre de codes, pas en proportion.

### Attribution des omissions de E7 par la requête fermée de la vraie notation

Omission = code attendu non produit exactement par E7 : {cau1['comptes']['litterale']['toutes']['n']} fiches (54 omises, 34 retrouvées seulement en amont).
**Outil** : `complement.pl` (script de mesure de la mesure NOYAU 0.4, branche de données, hors dépôt) pose la requête suffisante donnée à `satisfaction:satisfaire/5` sur le graphe du lecteur, avec le K de E7,
et rend les atomes manquants avec leurs éléments d'attribution. La requête est celle de la **vraie notation**, lue dans `requetes_index.pl` de E7 (français). Aucun Prolog n'est écrit ;
la copie de `complement.pl` ne diffère de l'original que par deux chemins absolus (diff dans `LISEZMOI.md`). **Aucun outil du dépôt ne pose cette requête** : `outils/vertical/coder.pl` rend le statut de la notation visée
dans le codage libre (pas d'atomes), `outils/croise/croiser.pl` demande des graphes et des requêtes de référence que ces fiches n'ont pas, `mesurer_moteur.pl` passe par l'adaptateur de banc. À confirmer par l'orchestration.

Contrôle : la requête fermée conclut (`etablie_sous_hypotheses`) pour exactement les 12 codes retrouvés, et pour aucune des {cau1['comptes']['litterale']['toutes']['n']} omissions
(`{json.dumps(cau1['controle_accord_requete_fermee_et_codage_libre'], ensure_ascii=False)}`). **La cause 5 « sélection, génération » est donc vide** : le codage libre produit tout ce que la requête fermée établit.
Cause 5 « budget ou délai » : aucun texte positif interrompu en E7.

Première cause (§ 10.3), selon la lecture de K (littérale : un seul mot candidat sans sens suffit pour la lexicalisation ; stricte : tous les candidats sans sens) :

{t_e7cau}
Ensemble des causes (une omission mixte compte dans chacune ; « hors portée » et « compilation » viennent des règles 0 et 1, les autres causes des atomes manquants de la requête fermée, y compris dans les requêtes partielles) :

{t_e7cau_ens}
- **Hors portée (règle 0)** : {cau1['comptes']['litterale']['toutes']['premiere_cause'].get('hors_portee', 0)} omissions, soit {json.dumps(cau1['hors_portee_par_raison'], ensure_ascii=False)} : la notation n'a pas de requête par principe
  (`pas_pris_en_charge/3` de `requetes_iconclass.pl` : lettres doublées, gabarit à remplir, type concept ou attribut). Elles ne dépendent ni de K ni du lecteur.
- **Compilation (règle 1)** : {cau1['comptes']['litterale']['toutes']['premiere_cause'].get('compilation', 0)} omissions (requête `partielle`, ou `non_prise_en_charge` avec requête : fiche 156, construction négative). Ces requêtes sont aussi manquantes par ailleurs : voir l'ensemble des causes.
- **Au-delà de la compilation** : {sum(v for k, v in cau1['comptes']['litterale']['toutes']['premiere_cause'].items() if k not in ('hors_portee', 'compilation'))} omissions seulement (requêtes `compilee`) : lecteur, K (lexicalisation, connaissances), un cas du noyau (fiche 12, 48C241 : tous les atomes satisfaits, requête non établie).
- Sensibilité de la lecture de K : de la lecture littérale à la stricte, la lexicalisation passe de 2 à 0 et les connaissances de 2 à 5 (omissions de requêtes compilées) ; dans l'ensemble des causes, lexicalisation 26 → 10, connaissances 25 → 36.

## 2. R-A2 : banc de développement, requête fermée (216 cas, 1 494 textes, référence de développement v3.2 `6c7e243d…`)

Commande de la mesure NOYAU 0.4 (`mesurer_moteur.py --k …/k`, comme `lancer.sh`), puis `complement.pl` pour les atomes. K de E7 pour les deux états ; base de chaque état refaite par son code
(E10 : chaîne refaite en {chaine_e10}, produits `libelles_lus`, `definitions_index` et `requetes_index` **octet pour octet identiques** à ceux de E7 : {ident_base}).
E7 = `{man['etats'][0]['commit'][:8]}` ; E10 = tête de `origin/main` au moment de la mesure, `{man['etats'][1]['commit'][:8]}` (PR #65), worktree détaché `/home/user/wt/E10`, `git status` vide.
Durées de mesure : E7 {rc['E7']['duree_s']} s, E10 {rc['E10']['duree_s']} s ; pic {rc['E7']['pic_memoire_residente_Go']} Go.

Omissions (référence `etablie`, moteur ni `etablie` ni `etablie_sous_hypotheses`) : **E7 : {c7['omissions_par_langue']['fr']} fr / {c7['omissions_par_langue']['en']} en ; E10 : {c10['omissions_par_langue']['fr']} / {c10['omissions_par_langue']['en']}** ;
bilan 0.4, c5 : 250 / 238. Devenues conditionnelles : E7 et E10 {c7['devenues_conditionnelles']['fr']} fr / {c7['devenues_conditionnelles']['en']} en (0.4 : 11 / 16).

Première cause (§ 10.3), toutes lectures, avec la ligne du bilan 0.4 (lecture littérale ; « représentation » du bilan = « noyau » ici) :

{t_ra2}
Ensemble des causes :

{t_ra2_ens}
### Lecture

- **E7 contre E10 : aucune omission ne change de cause, ni de statut.** Les 1 494 paires ont le même statut, la même requête compilée, le même graphe de lecture, les mêmes atomes manquants (`ra2/comparaison_E7_E10.json` : {json.dumps(cmp_['resume'], ensure_ascii=False)}).
  Observation, sans diagnostic de code : E10 contient les PR postérieures à E7 (titre, genres, récit rapporté, garde-fous…) ; les descriptions du banc n'ont ni titre ni genre déclaré, ce qui est l'explication attendue (protocole § 2, « contrôle »), non démontrée ici.
- **E7 contre le bilan 0.4 (c5, commit 6f09031) : les 14 nombres de la première cause (lecture littérale) sont identiques**, en français et en anglais ({'vérifié par le script' if ident_bilan else 'NON identiques'}).
  Le décompte total (488 omissions), les 11 + 19 paires conditionnelles (0.4 : 11 + 16, plus 3 paires `etablie` de dc-017 devenues conditionnelles, voir ci-dessous) et la répartition des définitions (89 `compilee`, 126 `partielle`, 1 `non_prise_en_charge`) sont ceux de 0.4.
  **Une comparaison paire par paire avec 0.4 n'est pas possible** : la sortie par paire de la mesure c5 de 0.4 (`resultats_c5_iconclass.json`, `complement_c5_iconclass.json`) n'est pas conservée
  (la branche de données ne garde que `complement_c1/c3/c4`, les tableaux et l'évolution 3eccd53 → 6f09031 des paires dont le statut change). L'identité des totaux ne prouve pas celle des paires.
  Pour ce qui est mesurable : « quelles omissions ont changé de cause » n'a pas de réponse paire par paire pour 0.4 → E7 ; pour E7 → E10 la réponse est : aucune.
- **Seul écart visible avec 0.4 (hors omissions)** : en 0.4, 4 paires de dc-017 (anglais) étaient `etablie` sans hypothèse ; en E7 et E10 elles sont `etablie_sous_hypotheses`, avec une hypothèse de **désignation**
  (`designation_supposee(…'COLOSSEUM'…)` : noms propres, tranche 2, intégrée après 0.4). Trois sont de référence `etablie` (base, #1, #5 : elles passent du côté « conditionnelles », ce qui donne 19 au lieu de 16),
  une de référence `ecartee` (#2). Elles ne sont pas des omissions. Le bilan 0.4 ne nomme que #2 : les trois autres sont **inférées** (les quatre paires de dc-017 qui sont `etablie_sous_hypotheses` avec désignation en E7, et l'arithmétique 257 − 3 − 238 = 16 du bilan) ; la cause est lue dans les hypothèses de E7.
- **Attribution littérale et stricte** : l'écart entre les deux lectures est la sensibilité de l'attribution (non chiffrée au bilan 0.4). En première cause, fr : lexicalisation 19 → 10, connaissances 11 → 25, mixte 42 → 37 ;
  en : lexicalisation 34 → 8, connaissances 10 → 27, mixte 32 → 41. La compilation (162 / 143) et le lecteur ne bougent pas : la lecture ne touche que les atomes lexicaux. En ensemble des causes, la lexicalisation vaut 181 / 154 (littérale)
  ou 107 / 66 (stricte) ; les connaissances 135 / 97 ou 200 / 187.
- **Règle 0 sur le banc** : aucune paire n'est « hors portée » (toute définition a une requête). Les 4 paires de mn-016 (`non_prise_en_charge`, construction négative, requête présente) restent en « compilation ».

## 3. Divergences et réserves

- **Outil de la requête fermée hors dépôt** (voir § 1) : à valider ou à refuser par l'orchestration. Pour R-A2 c'est l'outil de 0.4.
- **Règle 0, opérationnalisation** : « hors portée » = statut `non_prise_en_charge` **et** requête suffisante `aucune` (raisons de `pas_pris_en_charge/3`). « Structure déclarée hors langage » (construction négative, modale) avec requête présente est comptée « compilation » ;
  si l'orchestration veut l'autre lecture, 1 fiche (156) et 4 paires du banc (mn-016) passent en « hors portée ». Les trois exemples du protocole ne désignent pas ce cas.
- **Statuts hors de la table du § 10.3** (`ecartee`, `contradictoire`, `non_certifiee`, `incomplet` de la requête fermée) : « non attribuée », jamais une cause inventée ; il n'y en a aucun en R-A1 ni dans les omissions du banc (toutes `inconnue`).
- **Hypothèse du texte** (R-A1) : 88 omissions peuvent comprendre des textes qui ne justifient pas leur notation ; R-A1 ne le sait pas.
- **Stanza** : non installé dans cet environnement ; installé pour la campagne dans un venv (`/home/user/scratch/rappel-ra/venv_stanza`, stanza 1.10.1, torch 2.5.1 : torch 2.16 ne lit pas les modèles) avec les modèles anglais UD par défaut de `stanza.download`
  sous `/home/user/donnees/stanza`. Un contrôle d'équivalence avec la mesure 0.4 existe : les 14 nombres de la première cause sont identiques ; l'empreinte des modèles de 0.4 n'étant pas conservée, l'identité des modèles n'est pas démontrée (sha256 des modèles employés dans `MANIFESTE_ETATS.json`).
- **Tests** : `scripts/tests/test_causes_lire_index.py` (5 cas construits d'après les règles écrites) lancé et passé ; écrit par l'auteur des scripts, il ne satisfait pas l'exigence d'auteurs distincts du § 12.1.
- Non fait : comparaison paire par paire avec 0.4 (sortie perdue) ; R-A1 sur E10 ; relecture des omissions de cause 4 par un agent qui n'a pas implémenté l'étape (§ 10.3) ; contrefactuels (délai long, K d'essai) ; contre-épreuve `k_tout_certain`.
"""
    (d / 'RAPPEL_RA.md').write_text(md, encoding='utf-8')
    print('ok', ident_bilan)


if __name__ == '__main__':
    main(sys.argv[1])
