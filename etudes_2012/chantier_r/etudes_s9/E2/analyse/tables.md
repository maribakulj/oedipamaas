# Tables E2 (générées par scripts/analyser.py ; aucun verdict)

## T0. Contrôle : sans l'option, comparaison à la sortie E1 (d023b4c9)

Documents : 81 (E1 : 81) ; mêmes identifiants : True. Identiques à la sérialisation près (aucune exclusion) : 0 ; identiques hors exclusions nommées (couts_ms, versions.regles) : 81.

Chemins qui diffèrent avant exclusion (nombre de documents) :

- `/couts_ms/compilation` (change) : 79
- `/couts_ms/indexation` (change) : 79
- `/couts_ms/lecture` (change) : 79
- `/couts_ms/raisonnement` (change) : 79
- `/couts_ms/verification` (change) : 76
- `/versions/regles` (change) : 81

Chemins qui diffèrent après exclusion : aucun

## T1. Exécution et codes ≥ conditionnel (statuts du contrat X1)

| | sans | avec |
|---|---|---|
| documents | 81 | 81 |
| erreurs | 0 | 0 |
| incomplets | 0 | 0 |
| codes_total | 13430 | 12908 |
| codes_ge_conditionnel | 13383 | 12861 |
| documents_avec_code | 76 | 76 |

`lecture.experience` avec l'option : {'{"appliquee": true, "nom": "passe_narratif"}': 79, 'null': 2} ; sans : {'null': 81}

## T2. X2 : codes retirés par l'option (≥ conditionnel sans, < conditionnel ou absent avec)

Retirés : 522 ; ajoutés (≥ conditionnel avec, non ≥ conditionnel sans) : 0.

| classe (jugement de développement) | retirés |
|---|---|
| exact | 5 |
| generalisation | 2 |
| hors_etalon | 514 |
| surspecification | 1 |

Dénominateurs (codes ≥ conditionnel, sans l'option) par classe : {"hors_etalon": 12625, "juges_total": 12955, "exact": 150, "generalisation": 108, "surspecification": 50, "certitude_basse": 10, "interdit": 22, "sans_jugement": 428}

IC (Wilson, codes comptés comme indépendants ; ils ne le sont pas : documents et cas groupent) :

- perte_exact_generalisation_sur_codes_exact_generalisation : 7/258 = 0.027 [IC95 Wilson 0.013 ; 0.055]
- perte_exact_seul : 5/150 = 0.033 [IC95 Wilson 0.014 ; 0.076]
- perte_generalisation_seule : 2/108 = 0.019 [IC95 Wilson 0.005 ; 0.065]
- retraits_sur_codes_ge_cond : 522/13383 = 0.039 [IC95 Wilson 0.036 ; 0.042]

## T3. Précision et rappel contre l'étalon (docs jugés, ≥ conditionnel, comptes de comparer_etalon)

| | sans | avec |
|---|---|---|
| docs | 66 | 66 |
| n | 12955 | 12433 |
| juges | 12945 | 12423 |
| non_juges | 10 | 10 |
| correct | 249 | 242 |
| exact | 147 | 142 |
| hors | 12625 | 12111 |
| bases | 314 | 314 |
| trouv | 157 | 151 |
| exact_trouv | 147 | 142 |

Précision stricte (correct/juges) : sans 249/12945 = 0.0192, avec 242/12423 = 0.0195. Rappel des bases (haute+moyenne) : sans 157/314, avec 151/314.

## T4. X-desc (jeu figé du lot D-r)

| classe | phrases | assertions | `represente` sans | `represente` avec | phrases touchées | assertions changées |
|---|---|---|---|---|---|---|
| marquee | 35 | 267 | 0 | 0 | 0 | 0 |
| contre_exemple | 11 | 70 | 54 | 54 | 0 | 0 |
| non_marquee | 10 | 52 | 52 | 35 | 4 | 17 |

Dans la portée des marqueurs (35 phrases marquées) : assertions 174 (sans) / 174 (avec) ; `represente` 0 / 0 ; `represente` et `affirme` 0 / 0.

Contre-exemples : lemmes qui gardent leur portée 24/24 (sans), 24/24 (avec) ; sources 1/1 (sans), 1/1 (avec).

## T5. X1 : textes non descriptifs du banc (sujet_declare, 64 lignes)

| config. | codes ≥ cond. sans | avec | documents avec code sans | avec | retirés | ajoutés | docs identiques | `lecture.experience` (avec) |
|---|---|---|---|---|---|---|---|---|
| C4 | 3 | 3 | 1 | 1 | 0 | 0 | 64/64 | {'{"appliquee": false, "nom": "passe_narratif"}': 64} |
| C8inconnu | 2033 | 1992 | 62 | 61 | 41 | 0 | 63/64 | {'{"appliquee": true, "nom": "passe_narratif"}': 64} |
| C8strict | 3 | 3 | 1 | 1 | 0 | 0 | 64/64 | {'{"appliquee": false, "nom": "passe_narratif"}': 64} |

## T6. Lecture : assertions dont la portée change (`represente` -> `non_ancre`), sur les 79 documents lus

`represente` : 1909 sans, 1825 avec ; assertions rendues `represente` par l'option : 0 ; documents touchés : 15/79 ; reste des assertions identique (hors portée) : {'identique': 79, None: 2}.

| nature de la forme verbale (d'après l'analyse UDPipe) | assertions changées |
|---|---|
| forme_finie_au_passe:Past | 65 |
| herite_du_gouverneur (xcomp/conj) | 2 |
| passe_compose_fr (forme finie au Pres + participe passé) | 17 |

| genre d'assertion | changées |
|---|---|
| entite | 51 |
| evenement | 16 |
| propriete | 10 |
| relation | 7 |

Contrôle interne : assertions changées dont le recalcul de `pn_assertion_au_passe/4` n'est pas vrai : 0.

X1 C8inconnu : 41 codes retirés, listés dans `analyse/x1_C8inconnu_retires.tsv`.

## T7. Occurrences de prédicat à l'origine des changements : 16 (liste : `analyse/predicats_causes.tsv`)

