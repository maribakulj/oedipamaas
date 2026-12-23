# QC-1 : proposition de seuils pour la qualification renforcée des familles (22/12)

**Décision de la propriétaire, 22/12 : jeu B retenu comme niveau opérationnel, et un niveau supérieur A gardé (borne ≥ 0,95 ;
repère : au plus 4 erreurs sur 200).** Les critères en vigueur sont au § 7.2 de `BANC_COMPARATIF_CODAGE_LIBRE.md`, qui fait
foi ; ce document garde la proposition telle qu'elle a été soumise.

Objet : fixer, **avant toute mesure sur le jeu indépendant**, les seuils des critères R1 à R9 (R7 retiré) du § 7.2 de
`BANC_COMPARATIF_CODAGE_LIBRE.md`, en une seule décision. Ce document ne mesure rien : il donne, pour chaque option, ce
qu'elle garantit, la probabilité qu'une famille la passe selon sa précision vraie, et la charge d'annotation. Les calculs
sont exacts (loi binomiale, borne unilatérale de Clopper-Pearson à 95 % ; loi de Poisson pour la sûreté).

## 1. Ce qu'il faut savoir avant de choisir

Le seuil de la version 0.2 (borne inférieure ≥ 0,95) est **beaucoup plus exigeant qu'il n'y paraît** : une famille dont la
précision vraie est 0,95 ne le passe que 2 à 3 fois sur 100. Il faut une précision vraie de 0,99 pour le passer à coup
sûr. C'est cohérent avec « un code faux dans des données d'entraînement se propage sans être revu », mais cela peut ne
qualifier aucune famille au premier tour.

Probabilité de qualifier une famille selon sa précision vraie (R1 seul) :

| règle (erreurs admises sur codes jugés) | borne garantie | vraie 0,93 | 0,95 | 0,97 | 0,98 | 0,99 |
|---|---|---|---|---|---|---|
| A. au plus 2 sur 150 (v0.2) | ≥ 0,959 | 0 % | 2 % | 17 % | 42 % | 81 % |
| A'. au plus 8 sur 300 (même borne, plus d'annotation) | ≥ 0,952 | 0 % | 3 % | 45 % | 85 % | 100 % |
| **B. au plus 9 sur 200** | **≥ 0,923** | 10 % | 45 % | **92 %** | 99 % | 100 % |
| C. au plus 8 sur 150 | ≥ 0,906 | 27 % | 66 % | 96 % | 100 % | 100 % |

Lecture de B : une famille qualifiée a, avec 95 % de confiance, une précision stricte d'au moins 0,92 ; son estimation est
d'au moins 0,955 (9 erreurs sur 200), donc au-dessus de la cible 0,95 du cahier (`PLAN_V1.md` § 3). Une famille vraiment
à 0,97 passe 92 fois sur 100 ; une famille à 0,93 est presque toujours refusée.

## 2. Les trois jeux de seuils proposés

| critère | A. strict (v0.2) | **B. recommandé** | C. souple |
|---|---|---|---|
| R1 précision stricte, par famille × langue × vue | ≤ 2 erreurs sur 150 (ou ≤ 8 sur 300) | **≤ 9 sur 200** | ≤ 8 sur 150 |
| R2 précision par genre (genre avec au moins 50 codes jugés ; sinon le genre n'est pas qualifié) | ≤ 1 erreur sur 50 (borne ≥ 0,90) | **≤ 2 sur 50 (borne ≥ 0,88)** | ≤ 5 sur 50 (borne ≥ 0,80) |
| R3 sûreté (codes faux sur entités niées ou absentes) | borne ≤ 2 pour 100 textes : 0 faux sur 200 textes ou ≤ 1 sur 300 | **idem A** | borne ≤ 3 pour 100 : ≤ 1 faux sur 200 |
| R4 traçabilité (bonne raison, 50 justes par langue) | ≥ 90 %, ≤ 5 mauvaises ou partielles sur 50 | **idem** | idem |
| R5 contrôle humain | CAH.Q10 (déjà décidée) | **idem** | idem |
| R6 volume | ≥ 20 justes pour 1 000 descriptions, **critère de priorité, non de qualification** | **idem** | idem |
| R8 exploitabilité | codes exploitables ; aucun code certifié par un alias réfuté | **idem** | idem |
| R9 reproductibilité | archive, empreintes, restauration vérifiée | **idem** | idem |

R4 à R9 ne changent pas entre les options : ils sont repris tels que proposés en 0.2. R3 demande au moins 200 textes de
sûreté par langue : avec 100 textes, même 0 faux ne donne qu'une borne de 3 pour 100, le seuil de 2 est inatteignable.

## 3. Charge d'annotation

Par famille × langue, R1 demande les codes jugés de la vue retenue, plus la contre-annotation humaine de 15 % (plancher
40, CAH du 20/12 ; le plancher est ici appliqué à chaque famille × langue, lecture à confirmer). Pour les 10 familles du rang 1 (§ 6.3 du protocole) dans deux langues :

| option | codes jugés pour R1 | contre-annotation humaine (15 %, plancher 40) |
|---|---|---|
| A (150) | 3 000 | 800 (le plancher domine) |
| A' (300) | 6 000 | 900 |
| B (200) | 4 000 | 800 |
| C (150) | 3 000 | 800 |

R3 et R4 s'ajoutent une fois par langue (200 à 300 textes de sûreté, 50 preuves). Une famille trop rare pour fournir
200 codes dans le jeu indépendant n'est pas qualifiable à ce tour ; elle reste codée, non versée.

## 4. Recommandation

**B.** Il garantit une précision d'au moins 0,92 à 95 % de confiance et une estimation supérieure à 0,95, il qualifie une
famille vraiment bonne (0,97) presque à coup sûr, et il refuse une famille médiocre (0,93). A ne qualifie de façon fiable
que des familles à 0,99, ce que le moteur n'a encore montré nulle part (meilleure vue mesurée en c5 : division 3 autour de
0,63 à 0,71, sur très peu de jugés) ; A peut être gardé comme **niveau supérieur** affiché à côté de B, sans être la
condition d'entrée. C admet des familles à 0,93, soit 7 codes faux sur 100 versés dans les données d'entraînement.

Rien n'est mesuré avant la décision ; le banc de développement continue sans elle (tirage des couples, pilote).
