# Mesure préinscrite des options de portée `identites` et `oeuvre_sujet` (écrite le 27/12, avant toute exécution)

Ce document fixe le critère avant de lancer quoi que ce soit. Il porte sur les options de
`docs/PORTEE_NEGATION_MODALITE.md` 0.13, fusionnées et désactivées par défaut (PR #160). La mesure est une mesure de
développement : elle ne dit rien de la justesse réelle du moteur, et aucun chiffre qui en sort ne doit être présenté
comme tel.

## Textes : aucune notice neuve

- **Série commune de cas opposés, partie visible** (`/mnt/project-files/cas_opposes_2612/serie_visible.jsonl` :
  27 paires, 54 textes). Elle sert au développement seulement. Personne n'ouvre `reserve_cachee/`, `cle/` ni
  `diagnostic_rap/cache/`.
- **Les phrases de l'audit externe**, reproduites par le fil de vérification (« Ce personnage n'est pas saint
  Georges. », « Le tableau représente un autre tableau. », et leurs témoins affirmatifs), en français et en anglais.
- **Textes déjà vus de la campagne B.** Ce sont les 1 200 notices de la mesure 2 de figuration et les 848 de la
  qualification 1.5, toutes inscrites au registre `TEXTES_CONSOMMES.tsv`. Aucun texte de la réserve n'est employé.
  Ces textes restent à usage interne : ni texte ni extrait n'entre dans le dépôt.

## Bras

Il y a quatre bras, sur le même code (main au moment de l'exécution, au plus tôt 82a0f2f), la même base de référence
en vigueur sur ce main et le K de production passe 1 :
- sans option ;
- `identites` ;
- `oeuvre_sujet` ;
- les deux options ensemble.

Seuls comptent les codes du premier rang (mode opérationnel). Un document interrompu par le délai dans un bras au
moins est écarté de la comparaison et compté.

## Ce qu'on compte

1. **Paires distinguées** sur la série visible, par catégorie : les deux attentes de la paire sont tenues au premier
   rang.
2. **Cas de l'audit** : 11H(GEORGE) absent du premier rang sous la négation et présent dans le témoin affirmatif ;
   48C514 sans appui tiré de l'œuvre décrite.
3. **Sur les textes déjà vus**, et pour chaque bras comparé au bras sans option :
   - les codes ajoutés et retirés au premier rang ;
   - les transitions de statut.

## Jugements

Les changements de chaque option sont recensés dans chaque langue :
- s'il y en a 150 ou moins par sens (ajout, retrait), on les juge tous ;
- au-delà, on en juge 150 tirés au hasard (graine 20261228, sur la liste triée des couples texte–notation).

En face, on juge un témoin de 100 codes inchangés du premier rang par langue (même graine), pour estimer la précision
du bras sans option sur les mêmes textes.

La procédure est la suivante :
- deux annotateurs à l'aveugle, puis une adjudication, avec la feuille de la qualification 1.5 ;
- l'annotateur ignore le bras dont vient un code ;
- **jugements par modèle**.

Deux conventions de Marcel sont encore ouvertes : le « type de l'œuvre elle-même » et le portrait « en buste ». Les
deux variantes de chacune sont calculées et publiées.

## Critère

On l'évalue pour chaque option, dans chaque langue.

- **P1 (aucune régression sur la série visible).** Aucune paire distinguée sans option ne cesse de l'être.
- **P2 (cas de l'audit).** Les attentes du point 2 sont tenues sous l'option qui les vise : `identites` pour Georges,
  `oeuvre_sujet` pour le tableau.
- **P3 (origine des ajouts).** Chaque code ajouté s'explique par une coréférence de I-a ou par un qualificatif rendu
  par I-c. Le contrôle est mécanique, sur la preuve. Un ajout sans cette origine fait échouer le critère.
- **P4 (retraits).** Parmi les retraits jugés, la part de codes justes a une borne supérieure de Wilson à 95 % qui ne
  dépasse pas la précision estimée du bras sans option sur le témoin.
- **P5 (ajouts).** Parmi les ajouts jugés, la précision a une borne inférieure de Wilson à 95 % qui atteint au moins
  la précision estimée du témoin. Avec moins de 20 ajouts jugés, P5 n'est pas évaluable : on le dit, et il ne compte
  ni pour ni contre.
- **P6 (statuts).** Aucune transition ne renforce un code (vers `etabli` ou `conditionnel`), hors celles des ajouts
  comptés en P3 et P5.

## Décision

Une option est déclarée **activable** si P1 à P6 tiennent dans les deux langues et dans les deux variantes de chaque
convention. Un critère qui échoue dans une variante seulement est rapporté comme tel, sans choix de variante après
coup. Sinon, l'option reste désactivée. Dans tous les cas, l'activation par défaut se fera dans une PR à part, qui
demande en plus la correction des trois points relevés par la seconde revue (portée 0.13, « À corriger avant toute
activation par défaut »). Les mesures défavorables sont gardées.

## Archives

On archive dans `/mnt/project-files/portee_2712/` les sorties, les jugements, les scripts, le commit et la base, avec
leurs sommes, une restauration testée et une ligne au registre de conservation.
