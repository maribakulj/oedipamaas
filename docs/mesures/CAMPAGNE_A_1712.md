# Campagne A du 17/12 : qualification fonctionnelle des individus de K

Décision de la propriétaire du 17/12 sur F-1 (registre, F-1) : qualifier le fonctionnement logique des individus, des
alias, des distinctions et des clôtures sur un K synthétique, sans attendre un référentiel d'individus réel.

**Portée.** Les taux ci-dessous dépendent de la conception du K synthétique. **Ils n'ont aucune valeur de
population** : ils décrivent des mécanismes et qualifient la logique, ils ne disent pas combien de fois ces situations
se produisent dans des œuvres réelles. Aucune exhaustivité réelle n'est inférée ; aucune clôture postulée n'est
présentée comme attestée.

## 1. Le dispositif

- **Spécification :** `SPEC_CAMPAGNE_A.md` (hors dépôt ; archive `donnees/banc-graphes`, `etudes_1712/campagne_a_1712/`).
- **Jeu KSA-2** : 77 cas ciblés écrits à la main d'après le contrat, avant toute exécution
  (`tests/plunit/donnees_campagne_a/ksa_cas.pl`) ; familles F1 à F10 générées à graines fixes (17120001 à 17120003,
  environ 27 000 instances par mode, hors dépôt). KSA-1 est la version antérieure : la couche compilée a été corrigée le
  17/12 (adjudication INV-X2, ci-dessous) et un cas a été ajouté (`f4_09`, mutant MN12) ; l'ancien jeu reste identifié par
  son empreinte.
- **Deux couches.** Couche I : K écrit directement sur l'interface du noyau (`tests/plunit/campagne_a/`). Couche C : K
  compilé par le constructeur (`oedipamaas/k/configs/synthetique_a*.pl`, usage `tests`, jamais exploitable).
- **Deux oracles indépendants** : O1, extension de l'oracle du contrat (`tests/oracle/oracle_noyau_04.py`) ; O2, oracle
  sémantique par énumération des mondes admissibles (`tests/oracle/oracle_monde_t2.py`), écrit sans lire ni le noyau ni O1.
- **Mutations** : `tests/mutations/` ; mutants hors dépôt.
- **Mesures** : archive `donnees/banc-graphes`, `mesures_1712/campagne_a/` (RESULTATS.md, tableaux, SHA256SUMS).

## 2. Résultats de qualification

- **Jugement contre les attendus :** 155 instances conformes, 0 non conforme, 19 non jugées (11 sans attendu, 7
  interrupteurs INC-6, 1 politique `rang_traduction_cumule` dont l'index manque).
- **Différentiel** noyau, interpréteur de référence, vérificateur et O1 : 55 403 instances, 0 écart. Les mutants y
  produisent de 97 à 437 écarts, ce qui montre la sensibilité du différentiel.
- **O2** : 0 violation de S-1, S-2 et AFF-2 sur son fragment. La famille F9 est hors de son fragment (6 024 instances
  comptées) : ces propriétés n'y sont vérifiées que par O1.
- **Mutations** : noyau 17/17, oracle 5/5, constructeur 5/5 tués ; mutations de K : 0 violation sur 577 335 sites.
  MN12 n'est tué que par le cas `f4_09`, ajouté à KSA-2. La propriété MK2 (« jamais plus fort ») est fausse lue à la
  lettre sur 1 742 sites, par deux mécanismes prévus par le contrat (conditionnel sans clôture, incomplétude F-26) : sa
  rédaction est à corriger, ce n'est pas un défaut du noyau.

## 3. Mesures (Wilson 95 %, familles générées)

| | mesure | résultat |
|---|---|---|
| F-2 | instances F8 à conflit alias / `distincts` | 2 429 / 3 000 (81,0 % [79,5 ; 82,3]), dont 1 654 directs isolés et 775 sur chemin |
| F-2 | limite B5 : K plus fort que K sans arêtes réfutées | 162 instances |
| F-2 | conflits dans la couche compilée | 0, **par structure** (Q-A1) |
| F-3 | perte due à INC-6 (F8) | 942 / 3 000 (31,4 % [29,8 ; 33,1]) |
| F-3 | dont pertes évitées par INC-6 « par arête » | 526 (17,5 % [16,2 ; 18,9]) ; O2 confirme que ces 526 conclusions valent dans tout monde admissible |
| F-26 | certifications incomplètes, ≥ 2 noms (F9) | 277 / 2 781 (10,0 % [8,9 ; 11,1]) ; crochet de mesure et O1 d'accord sur 27 080 instances |
| S-3 | vérités vides | 0 |
| AFF-3 | réfutations qui identifient un postulat | 0 / 892 (G-5, Q-A3) |
| G-6 | codes `etabli` à clôture postulée exploitables sous usage `normal` | 9 754 (Q-A4) |

INC-6 « par couple » n'est pas sûre (contre-exemple CF3-02) ; INC-6 « par arête » sert seulement d'instrument de
diagnostic. Sans clôture certaine, il n'y a aucune incomplétude F-26 : c'est pourquoi la mesure sur le K Iconclass réel
donnait 0.

## 4. Défauts trouvés et corrections

- **G-8 (corrigé, PR #60).** Le qualifier jugeait les clôtures de désignation par relation (`rd`) sans les émettre ; elles
  n'étaient jamais compilées et le K était refusé par le chargeur. Latent : aucune configuration livrée n'en déclare.
- **Adjudication INV-X2 (17/12, orchestrateur).** Les attendus de la couche C prévoyaient un K chargeable avec deux
  clôtures non conformes. Or SPECIFICATION_K.md fait de INV-X2 une violation primaire, et un K à violation primaire
  n'est pas chargeable (§ 6.3). La couche C est scindée : configuration principale sans ces deux clôtures, configuration
  négative `synthetique_a_inv_x2` qui les porte (code 1, K non chargeable). Décidé d'après le contrat, pas d'après la
  sortie du constructeur ; les anciens attendus restent en trace.

## 5. Questions regroupées pour arbitrage

Détail et options : § 8 de la spécification de campagne. Provisoirement, l'orchestrateur applique Q-A1 (c), Q-A2 (a)
et Q-A5 pour la conduite de la campagne seulement ; rien n'est changé dans le noyau ni dans le contrat.

- **Q-A1.** Le constructeur n'émet aucun alias ni aucune distinction non attestés, même en mode `complet`, contrairement
  à NOYAU_0_4 § 1.4 et SPECIFICATION_K § 7.2. Aligner le constructeur, amender les textes, ou attendre la campagne B.
- **Q-A2.** La propriété (b2) de NOYAU_0_4 (`attestees_seules` jamais plus fort que `complet`) est fausse en tranche 2 :
  avec un alias seulement proposé entre deux personnes, `complet` rend `non_certifiee` et `attestees_seules` rend
  `etablie` (vérifié sur le noyau). Restreindre (b2), ou changer le noyau.
- **Q-A3.** Une réfutation fondée sur des clôtures postulées ne montre pas ses postulats (0 / 892).
- **Q-A4.** `exploitable` ignore les postulats de clôture, contre la réserve de F-1. Latent.
- **Q-P1.** Les décisions sur INC-6 (F-3) et sur le critère A (F-26) attendent des fréquences réelles (campagne B).
- **Écart restant :** le générateur n'émet pas `conflit_declare`, que le § 2.2 de la spécification demande ; la mesure F-2 a utilisé
  l'étiquette de variante, qui s'accorde à 100 % avec la classification de O1.

## 6. Arbitrages de la propriétaire du 19/12 et leur exécution

- **Q-A1 (a)**, à préparer avant le K de la campagne B : le constructeur émet en `complet` les alias et distinctions non
  attestés (PR #65 ; revue des effets : `docs/mesures/EFFETS_QA1_1912.md`). La couche C porte alors 3 conflits F-2 : le zéro
  « par structure » de la § 3 est dépassé (jeu KSA-3).
- **Q-A2 (a)** : (b2) restreinte aux K sans alias non certain visible en `complet` ; un code tiré d'un K en mode
  `attestees_seules` n'est pas exploitable (information incertaine masquée) (PR #64).
- **Q-A3 (a)** : les réfutations documentaires affichent leurs postulats (`postulat(P)` dans les fondements) (PR #64).
- **Q-A4 (a)** : un code dont une preuve emploie une clôture postulée reste rendu, mais est inexploitable (PR #64).
- **Q-A5** : INC-6 « par arête » reste un instrument de diagnostic ; INC-6 « par couple » n'est pas sûre (CF3-02). Rien
  n'est proposé pour le noyau.
- **Q-P1 (a)** : les taux synthétiques décrivent des mécanismes ; aucune modification d'INC-6 ni du critère A avant les
  fréquences réelles (campagne B).
- **Examen séparé de F2-L1 et de B5** : `docs/mesures/ETUDE_B5_F2L1_1912.md`. Résultat principal : un alias réfuté peut aussi
  lever INC-6, même en conflit direct isolé, jusqu'à une conclusion `etablie` vide de mondes admissibles ; F2-P1 (i)-(ii) est
  fausse, la limite est déclarée (`docs/NOYAU_0_4.md`, § 6). Les 162 instances « K plus fort que K⁻ » de la § 3 sont exactement
  celles que marque le critère C_E (162/162, 0/478 ailleurs). La mutation MK6 a conclu « 0 violation » faute de couverture : le
  générateur F8 ne produit pas la forme `inc6_direct`.
